import pandas as pd
import sys
import os
import pyodbc
from dotenv import load_dotenv
import requests
from pathlib import Path
import csv
import re
from datetime import datetime, timedelta
from math import ceil
import shutil
from glob import glob
import traceback

load_dotenv()

# Clase para duplicar la salida (consola + archivo)
class Tee:
    def __init__(self, *streams):
        self.streams = streams

    def write(self, data):
        for s in self.streams:
            s.write(data)
            s.flush()

    def flush(self):
        for s in self.streams:
            s.flush()

def setup_global_logger(log_dir="errores_tvp", prefix="log_global"):
    os.makedirs(log_dir, exist_ok=True)
    log_file = os.path.join(log_dir, f"{prefix}_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt")
    log_stream = open(log_file, "w", encoding="utf-8")
    tee = Tee(sys.stdout, log_stream)
    sys.stdout = tee
    sys.stderr = tee
    print("="*80)
    print(f"🟢 Logging global iniciado: {datetime.now()}")
    print(f"📁 Archivo de log: {log_file}")
    print("="*80)
    return log_file

class BanxicoAPI:
    def __init__(self, token, api_url, serie, path, start_date):
    # Tu token de Banxico
        self.token = token
        self.startDate = start_date       # Fecha inicial del historial
        self.endDate = datetime.now().strftime("%Y-%m-%d")   # Fecha final del historial
        self.api_url = api_url
        self.serie = serie
        self.path = path
    
    def fetch_and_save(self):
        url = f"{self.api_url}/{self.serie}/datos/{self.startDate}/{self.endDate}"

        headers = {
            "Bmx-Token": self.token
        }

        response = requests.get(url, headers=headers)

        if response.status_code == 200:
            data = response.json()
            registros = data['bmx']['series'][0]['datos']
            
            tipo_cambio_dict = {}
            for r in registros:
                fecha_api = datetime.strptime(r['fecha'], "%d/%m/%Y").strftime("%Y-%m-%d")
                tipo_cambio_dict[fecha_api] = float(r['dato'])

            if tipo_cambio_dict:
                primer_fecha = min(tipo_cambio_dict.keys())
                ultimo_valor = tipo_cambio_dict[primer_fecha]
            else:
                print("No se encontraron datos en la API Banxico.")
                exit()

            fecha_actual = datetime.strptime(self.startDate, "%Y-%m-%d")
            fecha_hoy = datetime.strptime(self.endDate, "%Y-%m-%d")
            fecha_lista = []

            while fecha_actual <= fecha_hoy:
                fecha_str = fecha_actual.strftime("%Y-%m-%d")
                if fecha_str in tipo_cambio_dict:
                    ultimo_valor = tipo_cambio_dict[fecha_str]
                    
                fecha_lista.append((1, ultimo_valor, fecha_str))
                fecha_actual += timedelta(days=1)

            with open(self.path, mode='w', newline='', encoding='utf-8') as file:
                writer = csv.writer(file)
                writer.writerow(['peso', 'dolar', 'fecha'])
                writer.writerows(fecha_lista)

        else:
            print("❌ Error al consultar Banxico:", response.status_code, response.text)        
        
# Obtención de datos desde la API de COUPA
class CoupaAPI:
    def __init__(self, api_key: str, base_url: str = os.getenv("COUPA_API_URL"), size: int = 8500):
        self.api_key = api_key
        self.base_url = str(base_url).rstrip("/")
        self.headers = {
            "Accept": "application/json",
            "X-API-Key": self.api_key
        }
        self.size = size
        
        
    def get_table_data(self, model_id: str, table_name: str):
        url = f"{self.base_url}/model/{model_id}/table/{table_name}/record?pageSize={self.size}"
        
        try:
            response = requests.get(url, headers=self.headers)
            response.raise_for_status()
            return response.json()
        except requests.exceptions.HTTPError as errh:
            print(f"HTTP Error: {errh}")
        except requests.exceptions.ConnectionError as errc:
            print(f"Error de conexión: {errc}")
        except requests.exceptions.Timeout as errt:
            print(f"Timeout: {errt}")
        except requests.exceptions.RequestException as err:
            print(f"Error inesperado: {err}")
        return None
    
    def save_csv(self, data, filename: str, folder: str):
        
        # Se guardan los datos en un CSV dentro de la carpeta principal.
        if not data:
            print(f"No hay datos para guardar en {filename}")
            return

        # Si la API devuelve paginación, extrae 'items'
        if isinstance(data, dict) and "items" in data:
            records = data["items"]
        elif isinstance(data, list):
            records = data
        else:
            records = []

        if not records:
            print(f"⚠ No hay registros en 'items' para {filename}")
            return
        
        path = Path(folder) / filename
        keys = records[0].keys()
        
        with path.open("w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=keys)
            writer.writeheader()
            writer.writerows(records)
        

def move_processed_files(file_path, processed_folder):
    try:
        os.makedirs(processed_folder, exist_ok=True)

        base_name = os.path.splitext(os.path.basename(file_path))[0]
        folder = os.path.dirname(file_path)

        valid_exts = {".csv", ".xls", ".xlsx"}
        matching_files = glob(os.path.join(folder, f"{base_name}.*"))
        matching_files = [f for f in matching_files if os.path.splitext(f)[1].lower() in valid_exts]

        for f in matching_files:
            shutil.move(f, os.path.join(processed_folder, os.path.basename(f)))
            print(f"✅ Movido: {os.path.basename(f)}")

        if "_" in base_name:
            excel_base = base_name.split("_")[0]
            possible_excels = glob(os.path.join(folder, f"{excel_base}.xls*"))
            for excel_file in possible_excels:
                if os.path.exists(excel_file):
                    shutil.move(excel_file, os.path.join(processed_folder, os.path.basename(excel_file)))
                    print(f"📘 Excel origen movido: {os.path.basename(excel_file)}")

    except Exception as e:
        print(f"❌ Error al mover archivos relacionados con '{file_path}': {e}")


def parse_mixed_dates(value): 
    """
    Convierte valores numéricos o texto a datetime.
    Devuelve None si no se puede convertir.
    """
    if pd.isna(value) or str(value).strip() == "":
        return None

    # Limpia apóstrofes y espacios
    s = str(value).strip().lstrip("'")
    if s == "" or s.lower() in ["none", "nan", "n/a"]:
        return None
        
    s = str(value).strip()
    if s.replace(".", "", 1).isdigit():
        try:
            base_date = datetime(1899, 12, 30)  # base de Excel
            converted = base_date + timedelta(days=float(s))
            if 1900 <= converted.year <= 9999:
                return converted
            else:
                return None
        except Exception:
            return None
    
    # Si es texto tipo fecha
    formatos = [
        "%d/%m/%Y %H:%M",
        "%d/%m/%Y",
        "%Y-%m-%d %H:%M:%S",
        "%Y-%m-%d",
        "%m/%d/%Y %H:%M",
        "%m/%d/%Y",
    ]

    for fmt in formatos:
        try:
            converted = datetime.strptime(s, fmt)
            if 1900 <= converted.year <= 9999:
                return converted
        except ValueError:
            continue
        
    # Si es texto, intentar convertir
    try:
        converted = pd.to_datetime(s, errors="coerce", dayfirst=True)
        if pd.isna(converted) or not (1900 <= converted.year <= 9999):
            return None
        return converted
    except Exception:
        return None


def save_to_tvp(df: pd.DataFrame, connection_string: str, tvp_name: str, sp_name: str, chunk_size: int = 10000):
    if df.empty:
        print("DataFrame vacío, no se envió nada a SQL Server.")
        return

    try:
        # --- Obtener metadata del TVP ---
        with pyodbc.connect(connection_string) as conn:
            cursor = conn.cursor()
            cursor.execute(f"""
                SELECT c.name AS column_name,
                       t.name AS type_name,
                       c.max_length,
                       c.precision,
                       c.scale
                FROM sys.table_types tt
                JOIN sys.columns c ON tt.type_table_object_id = c.object_id
                JOIN sys.types t ON c.user_type_id = t.user_type_id
                WHERE tt.name = '{tvp_name.split('.')[-1]}'
                ORDER BY c.column_id
            """)
            tvp_metadata = cursor.fetchall()
        columns_meta = []
        for row in tvp_metadata:
            columns_meta.append({
                "name": row.column_name,
                "type": row.type_name.lower(),
                "max_length": row.max_length,
                "precision": row.precision,
                "scale": row.scale
            })
            
        # Validar columnas faltantes
        tvp_columns = [c['name'] for c in columns_meta]
        missing_cols = [c for c in tvp_columns if c not in df.columns]
        if missing_cols:
            print(f"Faltan columnas en el DataFrame: {missing_cols}")
            return

        # --- Preparar chunks ---
        total_rows = len(df)
        n_chunks = ceil(total_rows / chunk_size)

        for chunk_idx in range(n_chunks):
            start = chunk_idx * chunk_size
            end = min(start + chunk_size, total_rows)
            df_chunk = df.iloc[start:end]

            # Convertir filas según metadata
            rows = []
            for idx, row in df_chunk.iterrows():
                row_vals = []
                for col_meta in columns_meta:
                    val = row[col_meta['name']]

                    if col_meta['type'] in ['varchar', 'nvarchar', 'char', 'nchar']:
                        val = "" if pd.isna(val) or val is None else str(val)[:col_meta['max_length']]

                    elif col_meta['type'] in ['int', 'bigint', 'smallint', 'tinyint']:
                        if pd.isna(val):
                            val = 0
                        else:
                            try:
                                val = int(float(val))
                            except:
                                val = 0

                    elif col_meta['type'] in ['decimal', 'numeric', 'float', 'real', 'money', 'smallmoney']:
                        if pd.isna(val):
                            val = 0.0
                        else:
                            try:
                                val = round(float(val), col_meta['scale'] if col_meta['scale'] else 6)
                            except:
                                val = 0.0

                    elif col_meta['type'] in ['datetime', 'date', 'smalldatetime']:
                        val = parse_mixed_dates(val)
                    
                         # Si sigue siendo NaT o None → lo dejamos como None
                        if pd.isna(val) or val is None:
                            val = None
                        # Si tiene año fuera de rango SQL Server (1753–9999) → lo anulamos
                        elif isinstance(val, datetime) and (val.year < 1753 or val.year > 9999):
                            val = None

                    row_vals.append(val)
                rows.append(tuple(row_vals))

            # --- Ejecutar SP ---
            with pyodbc.connect(connection_string) as conn:
                cursor = conn.cursor()
                cursor.execute(f"EXEC {sp_name} ?", (rows,))
                conn.commit()

        print(f"✅ TVP '{tvp_name}' insertado correctamente en {n_chunks} chunks.")
        
    except Exception as e:
        print(f"❌ ERROR al insertar TVP '{tvp_name}': {e}")


def read_csv_file(file_path, tvp_name, sp_name, column_mapping):
    try:
        # Cargamos todo como string para no tener problemas de tipos
        df = pd.read_csv(file_path, dtype=str, encoding='utf-8')
        df = df.rename(columns=column_mapping)
        save_to_tvp(df, os.getenv("SQL_CONNECTION_STRING"), tvp_name, sp_name)
        move_processed_files(file_path, os.getenv("ROOT_PATH_PROCESSED"))
    except Exception as e:
        print(f"❌ ERROR al leer el archivo '{file_path}'. Razón: {e}")
        return None

# construcción de column_mapping dinámico
def build_dynamic_mapping(df, stop_col, fechaDeCarga):
    """
    Construye un column_mapping dinámico:
    1. Desde el inicio hasta stop_col.
    2. Columnas que terminan en (P).
    3. Para columnas dinámicas genera un nombre genérico en snake_case.
    
    Retorna:
        dict con el column_mapping actualizado.
    """
    cols = list(df.columns)
    if stop_col not in cols:
        stop_col = cols[-1]
        
    idx_final = cols.index(stop_col)

    # 1. Columnas fijas
    fixed_cols = cols[:idx_final + 1]

    # Mapping fijo -> snake_case
    fixed_mapping = {c: re.sub(r'\W+', '_', c.strip().lower()) for c in fixed_cols}

    # Columnas restantes como dinámicas
    dynamic_cols = [c for c in cols if c.strip().endswith("(P)")]
    dynamic_mapping = {}
    for c in dynamic_cols:
        normalized = c.lower().replace(" ", "_").replace("-", "_").replace("(", "").replace(")", "")
        normalized = re.sub(r'__+', '_', normalized)
        dynamic_mapping[c] = normalized

    # Agregar fecha_de_carga
    dynamic_mapping['fecha_de_carga'] = 'fecha_de_carga'

    # 3. Unir mapping fijo y dinámico
    final_mapping = {**fixed_mapping, **dynamic_mapping}

    return final_mapping


# conversión de Excel a CSV
def convert_excel_to_csv(excel_file_path, sheet_name, filename):
    try:
        if not os.path.exists(excel_file_path):
            print(f"No se encontró el archivo Excel: {excel_file_path}")
            return None

        raw = pd.read_excel(excel_file_path, sheet_name=sheet_name, dtype=str, header=None)
        
        mappingColumns = None
        fechaDeCarga = None
        
        if (os.getenv("PLANPRODUCTION_BOOK") and os.getenv("PLANPRODUCTION_BOOK") in filename) \
            or (os.getenv("PLANVENTAS_SHEET") and os.getenv("PLANVENTAS_SHEET") in filename):

            # Buscar en qué fila aparece el encabezado
            if os.getenv("PLANVENTAS_SHEET") in filename:
                fechaDeCarga = raw.iloc[0, 1]
                header_row = raw[raw.apply(lambda row: "Contrato" in row.values, axis=1)].index[0]
                sheet_name = 0
                
            if os.getenv("PLANPRODUCTION_BOOK") in filename:
                header_row = raw[raw.apply(lambda row: "DIAS" in row.values, axis=1)].index[0]

            # Volver a leer, ahora sí con la fila correcta como header
            df = pd.read_excel(excel_file_path, skiprows=header_row, header=0, sheet_name=sheet_name, dtype=str)
            
             # --- Eliminar filas después del último valor válido en la primera columna ---
            first_col = df.columns[0]  # nombre de la primera columna
            df[first_col] = df[first_col].astype(str).str.strip()
            df = df[(df[first_col] != "") & (df[first_col].str.lower() != "nan") & (df[first_col] != "0")].reset_index(drop=True)
            
            if os.getenv("PLANVENTAS_SHEET") in filename:
                # --- TRANSFORMACIÓN DE COLUMNAS (P) ---
                stop_col = "Retiro Acumulado Total"
                fixed_cols = list(df.columns[:df.columns.get_loc(stop_col)+1])
                p_cols = [c for c in df.columns if c.strip().endswith("(P)")]
                
                df_melted = df.melt(
                    id_vars=fixed_cols,
                    value_vars=p_cols,
                    var_name='PERIODO',
                    value_name='DEMANDA'
                )
                
                # Limpiar nombres de periodo
                df_melted['PERIODO'] = df_melted['PERIODO'].str.replace(r"\(P\)", "", regex=True).str.strip()
                
                # Agregar fechaDeCarga
                df_melted['fecha_entrega'] = fechaDeCarga
                
                df = df_melted.copy()
                
                mappingColumns = build_dynamic_mapping(df, "DEMANDA", fechaDeCarga)
        elif (os.getenv("ACUMULATEDINVENTORIES_BOOK") and os.getenv("ACUMULATEDINVENTORIES_BOOK") in filename) \
            or (os.getenv("ACUMULATEDINVENTORIES_SHEET") and os.getenv("ACUMULATEDINVENTORIES_SHEET") in filename):

            # Buscar en qué fila aparece el encabezado
            if os.getenv("ACUMULATEDINVENTORIES_SHEET") in filename:
                header_row = raw[raw.apply(lambda row: "BODEGA" in row.values, axis=1)].index[0]
                sheet_name = os.getenv("ACUMULATEDINVENTORIES_SHEET")
                
            if os.getenv("ACUMULATEDINVENTORIES_BOOK") in filename:
                header_row = raw[
                    raw.apply(lambda row: row.astype(str).str.strip().str.upper().eq("BODEGA").any(), axis=1)
                ].index[0]

            # Volver a leer, con la fila correcta como header
            df = pd.read_excel(excel_file_path, skiprows=header_row, header=0, sheet_name=sheet_name, dtype=str)
            
            first_col = df.columns[0]
            
            col = df[first_col].astype(str).str.strip()
            
            # Encontrar el primer índice donde la fila está vacía
            empty_indices = col[(col == "") | (col.str.lower() == "nan")].index
            if not empty_indices.empty:
                ultima_valida = empty_indices[0] - 1
                df = df.loc[:ultima_valida].reset_index(drop=True)
            
            if os.getenv("ACUMULATEDINVENTORIES_BOOK") in filename:
                # --- TRANSFORMACIÓN DE COLUMNAS ---
                df.columns = df.columns.str.strip().str.upper()
                
                # Encontrar índices de referencia
            start_col = "INV_INICIAL"
            end_col = "DIFERENCIAS"
            fecha_col = "FECHA DESCARGA"

            if start_col not in df.columns or end_col not in df.columns or fecha_col not in df.columns:
                raise ValueError("No se encontraron columnas requeridas (INV_INICIAL, DIFERENCIAS o FECHA DESCARGA).")

            # Obtener columnas fijas (todo lo que está antes de 'INV_INICIAL') + 'FECHA DESCARGA'
            start_idx = df.columns.get_loc(start_col)
            end_idx = df.columns.get_loc(end_col)

            fixed_cols = list(df.columns[:start_idx]) + [fecha_col]
            melt_cols = list(df.columns[start_idx:end_idx + 1])

            df_melted = df.melt(
                id_vars=fixed_cols,
                value_vars=melt_cols,
                var_name='tipo_de_inventario',
                value_name='inventario_ton'
            )

            df_melted['tipo_de_inventario'] = df_melted['tipo_de_inventario'].str.strip()
            df = df_melted.copy()

            df.rename(columns={"FECHA DESCARGA": "fecha_descarga"}, inplace=True)

            mappingColumns = build_dynamic_mapping(df, "inventario_ton", "fecha_descarga")
                
                
        elif os.getenv("CATALOGS_BOOK") in filename:
            df = pd.read_excel(excel_file_path, sheet_name=sheet_name, dtype=str)
        else:
            df = pd.read_excel(excel_file_path, sheet_name=0, dtype=str)
        
        base, ext = os.path.splitext(excel_file_path)

        if str(sheet_name).strip() != "0":
            safe_sheet_name = str(sheet_name).replace(" ", "_").replace("/", "-")
            csv_file_path = f"{base}_{safe_sheet_name}.csv"
        else:
            csv_file_path = f"{base}.csv"
            
        df.to_csv(csv_file_path, index=False, encoding='utf-8')
        
        if os.getenv("PLANVENTAS_SHEET") in filename:
            return csv_file_path, mappingColumns
        else: 
            return csv_file_path

    except Exception as e:
        print(f"❌ ERROR al convertir '{os.path.basename(excel_file_path)}'. Razón: {e}")
        return None

# Procesar carpeta
def process_folder(folder):
    
    # Ejecución de la llamada a la API de COUPA
    API_KEY = os.getenv("COUPA_API_KEY")

    coupa = CoupaAPI(API_KEY)
    root_path = folder
    model_id = os.getenv("COUPA_MODEL")

    # Diccionario con las tablas a consultar
    tablas_config = {
        "INTERFACILITY": {"table_name": os.getenv("INTERFACILITY_COLLECTION")},
        "CUSTOMER": {"table_name": os.getenv("CUSTOMERS_COLLECTION")},
        "PRODUCTION": {"table_name": os.getenv("PRODUCTION_COLLECTION")},
        "INVENTORY": {"table_name": os.getenv("INVENTORY_COLLECTION")},
    }

    for nombre, cfg in tablas_config.items():
        print(f"\nObteniendo datos de API COUPA - {nombre}...")
        data = coupa.get_table_data(model_id, cfg["table_name"])

        if data:
            coupa.save_csv(data, f"{nombre}.csv", root_path)
        else:
            print(f" No se obtuvieron datos de API COUPA - {nombre}")


        # Ejecución de la llamada a Banxico API
    banxico = BanxicoAPI(
        token=os.getenv("BANXICO_TOKEN"),
        api_url=os.getenv("BANXICO_API_URL"),
        serie=os.getenv("BANXICO_SERIE"),
        path=Path(folder) / os.getenv("BANXICO_FILE_NAME"),
        start_date=os.getenv("STARTCONVERSION")
    )
    banxico.fetch_and_save()
                    
    all_mappings = {}
    
    for filename in os.listdir(folder):
        if filename.endswith(".xlsx") or filename.endswith(".xls") or filename.endswith(".XLSX") or filename.endswith(".XLS"):
            if os.getenv("PLANPRODUCTION_BOOK") in filename:
                sheet_name = os.getenv("PLANPRODUCTION_SHEET")
                convert_excel_to_csv(os.path.join(folder, filename), sheet_name, filename)
            elif os.getenv("CATALOGS_BOOK") in filename:
                for sheet_env in ["ORIGINS_SHEET", "DESTINATIONS_SHEET", "CALENDAR_SHEET", "PRODUCTS_SHEET", "CARRIER_SHEET"]:
                    sheet_name = os.getenv(sheet_env)
                    convert_excel_to_csv(os.path.join(folder, filename), sheet_name, filename)
            elif os.getenv("PLANVENTAS_SHEET") in filename:
                sheet_name = 0
                csv_path, mapping = convert_excel_to_csv(os.path.join(folder, filename), sheet_name, filename)
                if mapping:
                    all_mappings[csv_path] = mapping
            else:
                sheet_name =0
                convert_excel_to_csv(os.path.join(folder, filename), sheet_name, filename)

    for filename in os.listdir(folder):
        if filename.endswith(".csv"):
            
            # ********************    Catálogos  ********************
            
            if  f"_{os.getenv("PRODUCTS_SHEET")}" in filename:
                print(f"Procesando {filename}...")

                column_mapping = {
                    "Nombre": "nombre",
                    "ID Producto": "id_producto",
                    "Grupo Producto": "grupo_producto",
                    "Peso Unitario (Ton)": "peso_unitario_ton",
                    "Volumen Unitario (m3)": "volumen_unitario_m3",
                    "Cantidad por Tonelada (Pza/Ton)": "cantidad_por_tonelada_pza_ton",
                    "Material SAP": "material_SAP",
                    "Material Plan Ventas": "material_plan_ventas"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPRODUCTSCATALOG"), os.getenv("SPADDPRODUCTSCATALOG"), column_mapping)
            
            if  f"_{os.getenv("CALENDAR_SHEET")}" in filename:
                print(f"Procesando {filename}...")

                column_mapping = {
                    "Fecha": "fecha",
                    "ID Periodo Anio-Mes_R": "id_periodo_anio_mes_r",
                    "Periodo Anio-Mes_R": "periodo_anio_mes_r",
                    "ID Periodo Anio-Semana_R": "id_periodo_anio_semana_r",
                    "Periodo Anio-Semana_R": "periodo_anio_semana_r",
                    "#de Dias por Mes_R": "dias_por_mes_r",
                    "#de Dias por Semana_R": "dias_por_semana_r",
                    "ID Periodo Anio-Mes": "id_periodo_anio_mes",
                    "Periodo Anio-Mes": "periodo_anio_mes",
                    "ID Periodo Anio-Semana": "id_periodo_anio_semana",
                    "Periodo Anio-Semana": "periodo_anio_semana",
                    "#de Dias por Mes": "dias_por_mes",
                    "#de Dias por Semana": "dias_por_semana",
                    "Zafra": "zafra",
                    "ID Zafra": "id_zafra"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPCALENDARCATALOG"), os.getenv("SPADDCALENDARCATALOG"), column_mapping)
            
            if  f"_{os.getenv("ORIGINS_SHEET")}" in filename:
                print(f"Procesando {filename}...")

                column_mapping = {
                    "Nombre": "nombre",
                    "Latitud": "latitud",
                    "Longitud": "longitud",
                    "Grupo Destino": "grupo_destino",
                    "Estado": "estado",
                    "Zona": "zona",
                    "Nombre Corto": "nombre_corto",
                    "Nombre Planta": "nombre_planta",
                    "Nombre PDP": "nombre_PDP",
                    "Nombre SAP": "nombre_sap"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPORIGINSCATALOG"), os.getenv("SPADDORIGINSCATALOG"), column_mapping)
            
            if  f"_{os.getenv("DESTINATIONS_SHEET")}" in filename:
                print(f"Procesando {filename}...")

                column_mapping = {
                    "Nombre": "nombre",
                    "Latitud": "latitud",
                    "Longitud": "longitud",
                    "Grupo Destino": "grupo_destino",
                    "Estado": "estado",
                    "Zona": "zona",
                    "Nombre Corto": "nombre_corto",
                    "Nombre Planta": "nombre_planta",
                    "ID Grupo Destino": "id_grupo_destino",
                    "Mercado": "mercado",
                    "Nombre PDP": "nombre_PDP",
                    "Nombre SAP": "nombre_sap",
                    "Nombre VENTAS": "nombre_ventas"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPDESTINATIONSCATALOG"), os.getenv("SPADDDESTINATIONSCATALOG"), column_mapping)
            
            if os.getenv("CARRIER_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "Nombre": "nombre",
                    "Modo": "modo",
                    "ID Transporte PDP": "id_transporte_PDP",
                    "ID Tranporte SAP": "id_tranporte_SAP",
                    "status_active": "status_active"
                }
            
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPCARRIERCATALOG"), os.getenv("SPADDCARRIERCATALOG"), column_mapping)
                
            # # ********************    Plan de ventas  ********************
            
            if  os.getenv("PLANVENTAS_SHEET") in filename:
                print(f"Procesando {filename}...")

                csv_path = os.path.join(folder, filename)
                mapping = all_mappings.get(csv_path)
                  
                if mapping:
                    try:
                        print(f"\nAplicando mapping a: {os.path.basename(csv_path)}")

                        df = pd.read_csv(csv_path, dtype=str)

                        df.rename(columns=mapping, inplace=True)

                        df.to_csv(csv_path, index=False, encoding="utf-8")

                        print(f"Mapping aplicado y CSV actualizado: {os.path.basename(csv_path)}")
                    except Exception as e:
                        print(f"❌ Error aplicando mapping a {csv_path}: {e}")
                    
                column_mapping = mapping;
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPLANVENTAS"), os.getenv("SPADDPLANVENTAS"), column_mapping)
                
            
            if os.getenv("ZENTREGAS_SHEET") in filename:
                print(f"Procesando {filename}...")
                
                column_mapping = {
                    "Fe.contab.": "fe_contab",
                    "Referencia": "referencia",
                    "Ruta": "ruta",
                    "Ruta Descripción": "ruta_descripcion",
                    "Entrega": "entrega",
                    "Transporte": "transporte",
                    "Material": "material",
                    "TALON": "talon",
                    "GENERAL": "general",
                    "LICENC": "licenc",
                    "MARCA": "marca",
                    "OPERADOR": "operador",
                    "PLACAS": "placas",
                    "SELLOS": "sellos",
                    "ZAFRA": "zafra",
                    "SIGNATURE": "signatur",
                    "Centro": "centro",
                    "Almacen Número": "almacen_numero",
                    "Almacén Desc": "almacen_desc",
                    "CANTIDADALMACEN": "cantidadalmacen",
                    "Cliente": "cliente",
                    "Cliente Dirección": "cliente_direccion",
                    "DESTINO": "destino",
                    "ENTREGANOMBRE1": "entreganombre1",
                    "ENTREGANOMBRE2": "entreganombre2",
                    "ENTREGACALLE": "entregacalle",
                    "ENTREGACP": "entregacp",
                    "ENTREGAPOBLACION": "entregapoblacion",
                    "Destinatario": "destinatario",
                    "Lote": "lote",
                    "IDTRANSPORTISTA": "idtransportista",
                    "TRANSPORTISTA": "transportista",
                    "FACTURAINTERCOMPANIA": "facturaintercompania",
                    "PENDFACTINTERCOMP": "pendfactintercomp",
                    "ORGVENTAS": "orgventas",
                    "PLANENTREGAS": "planentregas",
                    "PEDIDO": "pedido",
                    "CLASE": "clase",
                    "IMPORTEML": "importeml",
                    "Canal": "canal",
                    "Motivo": "motivo",
                    "Desc.Motivo": "desc_motivo",
                    "Importe": "importe",
                    "Unid.": "unid",
                    "Mon.": "mon",
                    "por": "por",
                    "UM": "um"
                }
            
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPZENTREGACLIENTES"), os.getenv("SPADDZENTREGASCLIENTES"), column_mapping)
                
            if os.getenv("PDPENTREGAS_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "_id": "clave",
                    "status": "estatus",
                    "destinationConfirm": "destinationConfirm",
                    "statusFactura": "statusFactura",
                    "statusConfirm": "statusConfirm",
                    "statusConfirmAlmacen": "statusConfirmAlmacen",
                    "entrega": "entrega",
                    "toneladas": "toneladas",
                    "claseentrega": "claseentrega",
                    "solicitante": "solicitante",
                    "solicitante_desc": "solicitante_desc",
                    "destino": "destino",
                    "nodestino": "nodestino",
                    "destinatario": "destinatario",
                    "destinatario_desc": "destinatario_desc",
                    "numtransportista": "numtransportista",
                    "transportista": "transportista",
                    "centro": "centro",
                    "centrodestino": "centrodestino",
                    "almacen": "almacen",
                    "almacendestino": "almacendestino",
                    "almacendestino_desc": "almacendestino_desc",
                    "almacen_origen": "almacen_origen",
                    "pto_recp_exp": "pto_recp_exp",
                    "orgventas": "orgventas",
                    "presentacion": "presentacion",
                    "lote": "lote",
                    "material": "material",
                    "pedidotercero": "pedidotercero",
                    "ruta": "ruta",
                    "sellos": "sellos",
                    "operador": "operador",
                    "placas": "placas",
                    "talon": "talon",
                    "generales": "generales",
                    "fechaprogramada": "fechaprogramada",
                    "fechaplanificada": "fechaplanificada",
                    "fechacreacion": "fechacreacion",
                    "fechaactualizacion": "fechaactualizacion",
                    "fechadecarga": "fechadecarga",
                    "transportistatmporiginal": "transportistatmporiginal",
                    "transportistatmp": "transportistatmp",
                    "confirm": "confirm",
                    "tipocliente": "tipocliente",
                    "userUpdated": "userUpdated",
                    "destino_corto": "destino_corto",
                    "almacen_corto": "almacen_corto",
                    "almacendestino_corto": "almacendestino_corto",
                    "dtfechaprogramada": "dtfechaprogramada",
                    "dtfechaplanificada": "dtfechaplanificada",
                    "dtfechacreacion": "dtfechacreacion",
                    "dtfechaactualizacion": "dtfechaactualizacion",
                    "dtfechadecarga": "dtfechadecarga",
                    "dtfechaconfirm": "dtfechaconfirm",
                    "ORDEN_COMPRA": "orden_compra",
                    "dateCreated": "dateCreated",
                    "dateUpdated": "dateUpdated",
                    "__v": "valor",
                    "linea": "linea",
                    "hasFilesPiasa": "hasFilesPiasa",
                    "fechaconfirm": "fechaconfirm",
                    "dtfechaorigenentrada": "dtfechaorigenentrada",
                    "dtfechaorigensalida": "dtfechaorigensalida",
                    "fechaorigenentrada": "fechaorigenentrada",
                    "fechaorigensalida": "fechaorigensalida",
                    "calidad_canalesno": "calidad_canalesno",
                    "calidad_canalessi": "calidad_canalessi",
                    "calidad_cubiertano": "calidad_cubiertano",
                    "calidad_cubiertasi": "calidad_cubiertasi",
                    "calidad_dtfechachecklistprecargacalidad": "calidad_dtfechachecklistprecargacalidad",
                    "calidad_fechachecklistprecargacalidad": "calidad_fechachecklistprecargacalidad",
                    "calidad_filtracionno": "calidad_filtracionno",
                    "calidad_filtracionsi": "calidad_filtracionsi",
                    "calidad_fugasno": "calidad_fugasno",
                    "calidad_fugassi": "calidad_fugassi",
                    "calidad_fumigacionno": "calidad_fumigacionno",
                    "calidad_fumigacionsi": "calidad_fumigacionsi",
                    "calidad_limpiezano": "calidad_limpiezano",
                    "calidad_limpiezasi": "calidad_limpiezasi",
                    "calidad_mohono": "calidad_mohono",
                    "calidad_mohosi": "calidad_mohosi",
                    "calidad_numero_de_revisiones": "calidad_numero_de_revisiones",
                    "calidad_objetossi": "calidad_objetossi",
                    "calidad_olorno": "calidad_olorno",
                    "calidad_olorsi": "calidad_olorsi",
                    "calidad_plagano": "calidad_plagano",
                    "calidad_plagasi": "calidad_plagasi",
                    "calidad_puertasno": "calidad_puertasno",
                    "calidad_puertassi": "calidad_puertassi",
                    "calidad_statuschecklistprecarga": "calidad_statuschecklistprecarga",
                    "calidad_tipotransporte": "calidad_tipotransporte",
                    "calidad_certificadofumigacion": "calidad_certificadofumigacion",
                    "calidad_objectosno": "calidad_objectosno",
                    "calidad_observaciones": "calidad_observaciones",
                    "bascula_dtfechaentrada": "bascula_dtfechaentrada",
                    "bascula_dtfechasalida": "bascula_dtfechasalida",
                    "bascula_fechaentrada": "bascula_fechaentrada",
                    "bascula_fechasalida": "bascula_fechasalida",
                    "bascula_pesoentrada": "bascula_pesoentrada",
                    "bascula_pesoneto": "bascula_pesoneto",
                    "bascula_pesosalida": "bascula_pesosalida",
                    "bascula_ticket": "bascula_ticket",
                    "almacenDeEntrada": "almacenDeEntrada",
                    "calidad_revisor": "calidad_revisor",
                    "almacenDeSalida": "almacenDeSalida",
                    "configReglas": "configReglas",
                    "logSendInventoryEntryToSAP": "logSendInventoryEntryToSAP",
                    "logSendInventoryExitToSAP": "logSendInventoryExitToSAP",
                    "checklistPoscarga": "checklistPoscarga",
                    "foliosPWH": "foliosPWH",
                    "certificatesDates": "certificatesDates",
                    "correostatus": "correostatus",
                    "canalDeDistribucion": "canalDeDistribucion",
                    "sector": "sector",
                    "dtfechadestinoentrada": "dtfechadestinoentrada",
                    "dtfechadestinosalida": "dtfechadestinosalida",
                    "fechadestinoentrada": "fechadestinoentrada",
                    "fechadestinosalida": "fechadestinosalida",
                    "entryInventory": "entryInventory",
                    "hasEvidenceParcial": "hasEvidenceParcial",
                    "certificateStatus": "certificateStatus",
                    "dtfechaEnvioCalidad": "dtfechaEnvioCalidad",
                    "fechaEnvioCalidad": "fechaEnvioCalidad",
                    "statusLiberacion": "statusLiberacion",
                    "statusSendInventoryEntryToSAP": "statusSendInventoryEntryToSAP",
                    "dtfechaLiberacion": "dtfechaLiberacion",
                    "fechaLiberacion": "fechaLiberacion",
                    "fechaSubidaCT": "fechaSubidaCT",
                    "numeconomico": "numeconomico",
                    "usersResetLog": "usersResetLog",
                    "sacos": "sacos",
                    "dtfechaEnvioMESAPWH": "dtfechaEnvioMESAPWH",
                    "dtfechaPlanificadaMESAPWH": "dtfechaPlanificadaMESAPWH",
                    "fechaDespachoMESAPWH": "fechaDespachoMESAPWH",
                    "fechaEnvioMESAPWH": "fechaEnvioMESAPWH",
                    "fechaFinCargaMESAPWH": "fechaFinCargaMESAPWH",
                    "fechaInicioCargaMESAPWH": "fechaInicioCargaMESAPWH",
                    "fechaInicioTransporteMESAPWH": "fechaInicioTransporteMESAPWH",
                    "fechaPlanificadaMESAPWH": "fechaPlanificadaMESAPWH",
                    "fechaRegistroMESAPWH": "fechaRegistroMESAPWH",
                    "listaBodegasBancos": "listaBodegasBancos",
                    "checklistposcarga_valido": "checklistposcarga_valido",
                    "dtfechaChecklistPoscarga": "dtfechaChecklistPoscarga",
                    "fechachecklistpostcarga": "fechachecklistpostcarga",
                    "sellosPWH": "sellosPWH",
                    "dtfechaDespachoOPWH": "dtfechaDespachoOPWH",
                    "dtfechaEnvioSAOPWH": "dtfechaEnvioSAOPWH",
                    "dtfechaInicioCargaOPWH": "dtfechaInicioCargaOPWH",
                    "dtfechaInicioTransporteOPWH": "dtfechaInicioTransporteOPWH",
                    "dtfechaPlanificadaOPWH": "dtfechaPlanificadaOPWH",
                    "dtfechaRegistroOPWH": "dtfechaRegistroOPWH",
                    "fechaDespachoOPWH": "fechaDespachoOPWH",
                    "fechaEnvioSAOPWH": "fechaEnvioSAOPWH",
                    "fechaInicioCargaOPWH": "fechaInicioCargaOPWH",
                    "fechaInicioTransporteOPWH": "fechaInicioTransporteOPWH",
                    "fechaPlanificadaOPWH": "fechaPlanificadaOPWH",
                    "fechaRegistroOPWH": "fechaRegistroOPWH",
                    "dtfechaValidacionCalidad": "dtfechaValidacionCalidad",
                    "fechaValidacionCalidad": "fechaValidacionCalidad",
                    "statusSendInventoryExitToSAP": "statusSendInventoryExitToSAP",
                    "calidad_escalerano": "calidad_escalerano",
                    "calidad_escalerasi": "calidad_escalerasi",
                    "calidad_materialajenono": "calidad_materialajenono",
                    "calidad_materialajenosi": "calidad_materialajenosi",
                    "calidad_rejillaproteccionno": "calidad_rejillaproteccionno",
                    "calidad_rejillaproteccionsi": "calidad_rejillaproteccionsi",
                    "calidad_tanqueno": "calidad_tanqueno",
                    "calidad_tanquesi": "calidad_tanquesi",
                    "calidad_taparegistrono": "calidad_taparegistrono",
                    "calidad_taparegistrosi": "calidad_taparegistrosi",
                    "calidad_tractorlibreno": "calidad_tractorlibreno",
                    "calidad_tractorlibresi": "calidad_tractorlibresi",
                    "calidad_valvuladescargano": "calidad_valvuladescargano",
                    "calidad_valvuladescargasi": "calidad_valvuladescargasi",
                    "docsFromPWH": "docsFromPWH",
                    "dtfechaPoscargaOPWH": "dtfechaPoscargaOPWH",
                    "fechaPoscargaOPWH": "fechaPoscargaOPWH",
                    "listaBodegasBancosEntrada": "listaBodegasBancosEntrada",
                    "packingType": "packingType",
                    "checklistDescarga": "checklistDescarga",
                    "entradaparcial": "entradaparcial",
                    "toneladasparciales": "toneladasparciales",
                    "reasignacion": "reasignacion",
                    "ManualRelease": "ManualRelease",
                    "_idMR": "idMR",
                    "dateMR": "dateMR",
                    "nameMR": "nameMR",
                    "roleMR": "roleMR",
                    "calidad_alergenosno": "calidad_alergenosno",
                    "calidad_alergenossi": "calidad_alergenossi",
                    "calidad_objetosno": "calidad_objetosno",
                    "idBanco": "idBanco",
                    "idBodega": "idBodega",
                    "nombreBanco": "nombreBanco",
                    "nombreBodega": "nombreBodega"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPDPENTREGAS"), os.getenv("SPADDPDPENTREGAS"), column_mapping)
            
            if os.getenv("PDPTRASLADOS_SHEET") in filename:
                print(f"Procesando {filename}...")  
            
                column_mapping = { 
                    "_id": "clave",
                    "status": "estatus",
                    "destinationConfirm": "destinationConfirm",
                    "statusFactura": "statusFactura",
                    "statusConfirm": "statusConfirm",
                    "statusConfirmAlmacen": "statusConfirmAlmacen",
                    "entrega": "entrega",
                    "toneladas": "toneladas",
                    "claseentrega": "claseentrega",
                    "solicitante": "solicitante",
                    "solicitante_desc": "solicitante_desc",
                    "destino": "destino",
                    "nodestino": "nodestino",
                    "destinatario": "destinatario",
                    "destinatario_desc": "destinatario_desc",
                    "numtransportista": "numtransportista",
                    "transportista": "transportista",
                    "centro": "centro",
                    "centrodestino": "centrodestino",
                    "almacen": "almacen",
                    "almacendestino": "almacendestino",
                    "almacendestino_desc": "almacendestino_desc",
                    "almacen_origen": "almacen_origen",
                    "pto_recp_exp": "pto_recp_exp",
                    "orgventas": "orgventas",
                    "presentacion": "presentacion",
                    "lote": "lote",
                    "material": "material",
                    "pedidotercero": "pedidotercero",
                    "ruta": "ruta",
                    "sellos": "sellos",
                    "operador": "operador",
                    "placas": "placas",
                    "talon": "talon",
                    "generales": "generales",
                    "fechaprogramada": "fechaprogramada",
                    "fechaplanificada": "fechaplanificada",
                    "fechacreacion": "fechacreacion",
                    "fechaactualizacion": "fechaactualizacion",
                    "fechadecarga": "fechadecarga",
                    "transportistatmporiginal": "transportistatmporiginal",
                    "transportistatmp": "transportistatmp",
                    "confirm": "confirm",
                    "fechaconfirm": "fechaconfirm",
                    "tipocliente": "tipocliente",
                    "userUpdated": "userUpdated",
                    "destino_corto": "destino_corto",
                    "almacen_corto": "almacen_corto",
                    "almacendestino_corto": "almacendestino_corto",
                    "dtfechaprogramada": "dtfechaprogramada",
                    "dtfechaplanificada": "dtfechaplanificada",
                    "dtfechacreacion": "dtfechacreacion",
                    "dtfechaactualizacion": "dtfechaactualizacion",
                    "dtfechadecarga": "dtfechadecarga",
                    "dtfechaconfirm": "dtfechaconfirm",
                    "ORDEN_COMPRA": "ORDEN_COMPRA",
                    "dateCreated": "dateCreated",
                    "dateUpdated": "dateUpdated",
                    "__v": "valor1",
                    "hasFilesPiasa": "hasFilesPiasa",
                    "dtfechaorigenentrada": "dtfechaorigenentrada",
                    "dtfechaorigensalida": "dtfechaorigensalida",
                    "fechaorigenentrada": "fechaorigenentrada",
                    "fechaorigensalida": "fechaorigensalida",
                    "calidad_canalesno": "calidad_canalesno",
                    "calidad_canalessi": "calidad_canalessi",
                    "calidad_certificadofumigacion": "calidad_certificadofumigacion",
                    "calidad_cubiertano": "calidad_cubiertano",
                    "calidad_cubiertasi": "calidad_cubiertasi",
                    "calidad_dtfechachecklistprecargacalidad": "calidad_dtfechachecklistprecargacalidad",
                    "calidad_fechachecklistprecargacalidad": "calidad_fechachecklistprecargacalidad",
                    "calidad_filtracionno": "calidad_filtracionno",
                    "calidad_filtracionsi": "calidad_filtracionsi",
                    "calidad_fugasno": "calidad_fugasno",
                    "calidad_fugassi": "calidad_fugassi",
                    "calidad_fumigacionno": "calidad_fumigacionno",
                    "calidad_fumigacionsi": "calidad_fumigacionsi",
                    "calidad_limpiezano": "calidad_limpiezano",
                    "calidad_limpiezasi": "calidad_limpiezasi",
                    "calidad_mohono": "calidad_mohono",
                    "calidad_mohosi": "calidad_mohosi",
                    "calidad_numero_de_revisiones": "calidad_numero_de_revisiones",
                    "calidad_objectosno": "calidad_objectosno",
                    "calidad_objetossi": "calidad_objetossi",
                    "calidad_observaciones": "calidad_observaciones",
                    "calidad_olorno": "calidad_olorno",
                    "calidad_olorsi": "calidad_olorsi",
                    "calidad_plagano": "calidad_plagano",
                    "calidad_plagasi": "calidad_plagasi",
                    "calidad_puertasno": "calidad_puertasno",
                    "calidad_puertassi": "calidad_puertassi",
                    "calidad_statuschecklistprecarga": "calidad_statuschecklistprecarga",
                    "calidad_tipotransporte": "calidad_tipotransporte",
                    "bascula_dtfechaentrada": "bascula_dtfechaentrada",
                    "bascula_dtfechasalida": "bascula_dtfechasalida",
                    "bascula_fechaentrada": "bascula_fechaentrada",
                    "bascula_fechasalida": "bascula_fechasalida",
                    "bascula_pesoentrada": "bascula_pesoentrada",
                    "bascula_pesoneto": "bascula_pesoneto",
                    "bascula_pesosalida": "bascula_pesosalida",
                    "bascula_ticket": "bascula_ticket",
                    "linea": "linea",
                    "canalDeDistribucion": "canalDeDistribucion",
                    "certificatesDates": "certificatesDates",
                    "checklistPoscarga": "checklistPoscarga",
                    "configReglas": "configReglas",
                    "foliosPWH": "foliosPWH",
                    "logSendInventoryEntryToSAP": "logSendInventoryEntryToSAP",
                    "logSendInventoryExitToSAP": "logSendInventoryExitToSAP",
                    "sector": "sector",
                    "fechaSubidaCT": "fechaSubidaCT",
                    "usersResetLog": "usersResetLog",
                    "correostatus": "correostatus",
                    "listaBodegasBancos": "listaBodegasBancos",
                    "sellosPWH": "sellosPWH",
                    "almacenDeEntrada": "almacenDeEntrada",
                    "calidad_alergenosno": "calidad_alergenosno",
                    "calidad_alergenossi": "calidad_alergenossi",
                    "calidad_objetosno": "calidad_objetosno",
                    "sacos": "sacos",
                    "checklistposcarga_valido": "checklistposcarga_valido",
                    "dtfechaChecklistPoscarga": "dtfechaChecklistPoscarga",
                    "fechachecklistpostcarga": "fechachecklistpostcarga",
                    "certificateStatus": "certificateStatus",
                    "dtfechaEnvioCalidad": "dtfechaEnvioCalidad",
                    "fechaEnvioCalidad": "fechaEnvioCalidad",
                    "statusLiberacion": "statusLiberacion",
                    "dtfechaValidacionCalidad": "dtfechaValidacionCalidad",
                    "fechaValidacionCalidad": "fechaValidacionCalidad",
                    "dtfechaDespachoOPWH": "dtfechaDespachoOPWH",
                    "dtfechaEnvioSAOPWH": "dtfechaEnvioSAOPWH",
                    "dtfechaInicioCargaOPWH": "dtfechaInicioCargaOPWH",
                    "dtfechaInicioTransporteOPWH": "dtfechaInicioTransporteOPWH",
                    "dtfechaPlanificadaOPWH": "dtfechaPlanificadaOPWH",
                    "dtfechaPoscargaOPWH": "dtfechaPoscargaOPWH",
                    "dtfechaRegistroOPWH": "dtfechaRegistroOPWH",
                    "fechaDespachoOPWH": "fechaDespachoOPWH",
                    "fechaEnvioSAOPWH": "fechaEnvioSAOPWH",
                    "fechaInicioCargaOPWH": "fechaInicioCargaOPWH",
                    "fechaInicioTransporteOPWH": "fechaInicioTransporteOPWH",
                    "fechaPlanificadaOPWH": "fechaPlanificadaOPWH",
                    "fechaPoscargaOPWH": "fechaPoscargaOPWH",
                    "fechaRegistroOPWH": "fechaRegistroOPWH",
                    "statusSendInventoryExitToSAP": "statusSendInventoryExitToSAP",
                    "dtfechaLiberacion": "dtfechaLiberacion",
                    "fechaLiberacion": "fechaLiberacion",
                    "almacenDeSalida": "almacenDeSalida",
                    "listaBodegasBancosEntrada": "listaBodegasBancosEntrada",
                    "calidad_revisor": "calidad_revisor",
                    "dtfechadestinoentrada": "dtfechadestinoentrada",
                    "dtfechadestinosalida": "dtfechadestinosalida",
                    "fechadestinoentrada": "fechadestinoentrada",
                    "fechadestinosalida": "fechadestinosalida",
                    "entryInventory": "entryInventory",
                    "dtfechaEnvioMESAPWH": "dtfechaEnvioMESAPWH",
                    "dtfechaPlanificadaMESAPWH": "dtfechaPlanificadaMESAPWH",
                    "fechaDespachoMESAPWH": "fechaDespachoMESAPWH",
                    "fechaEnvioMESAPWH": "fechaEnvioMESAPWH",
                    "fechaFinCargaMESAPWH": "fechaFinCargaMESAPWH",
                    "fechaInicioCargaMESAPWH": "fechaInicioCargaMESAPWH",
                    "fechaInicioTransporteMESAPWH": "fechaInicioTransporteMESAPWH",
                    "fechaPlanificadaMESAPWH": "fechaPlanificadaMESAPWH",
                    "fechaRegistroMESAPWH": "fechaRegistroMESAPWH",
                    "statusSendInventoryEntryToSAP": "statusSendInventoryEntryToSAP",
                    "docsFromPWH": "docsFromPWH",
                    "numeconomico": "numeconomico",
                    "hasEvidenceParcial": "hasEvidenceParcial",
                    "packingType": "packingType",
                    "entradaparcial": "entradaparcial",
                    "toneladasparciales": "toneladasparciales",
                    "ManualRelease": "ManualRelease",
                    "_idMR": "_idMR",
                    "dateMR": "dateMR",
                    "nameMR": "nameMR",
                    "roleMR": "roleMR",
                    "reasignacion": "reasignacion",
                    "checklistDescarga": "checklistDescarga"
                }
            
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPDPTRASLADOS"), os.getenv("SPADDPDPTRASLADOS"), column_mapping)
                
                
            # # ********************    PLAN DE PRODUCCIÓN  ********************
            
            if os.getenv("PRODUCCION_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "ID": "idCoupa",
                    "Site Name": "site_name",
                    "Product Name": "product_name",
                    "Organization Name": "organization_name",
                    "Start Period Name": "start_period_name",
                    "Start Period No": "start_period_no",
                    "Gross Production Quantity": "gross_production_quantity",
                    "Total Available Production Weight": "total_available_production_weight",
                    "Total Available Production Cubic": "total_available_production_cubic",
                    "Production Policy Cost": "production_policy_cost",
                    "CO2 Cost": "co2_cost",
                    "CO2": "co2",
                    "Total Production Cost": "total_production_cost",
                    "Scenario": "scenario",
                    "Scenario ID": "scenario_id",
                    "Sub-Scenario ID": "sub_scenario_id",
                    "End Period Name": "end_period_name",
                    "End Period No": "end_period_no",
                    "Net Production Quantity": "net_production_quantity",
                    "Byproduct Production Quantity": "byproduct_production_quantity",
                    "Total Available Production Quantity": "total_available_production_quantity",
                    "Bill Of Materials Cost": "bill_of_materials_cost",
                    "Production Process Cost": "production_process_cos"
                }
            
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPLANPRODUCTION"), os.getenv("ADDPLANPRODUCTION"), column_mapping)
           
            if f"_{os.getenv("PLANPRODUCTION_SHEET")}" in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "DIAS": "dias_zafra",
                    "SEM": "id_semana_produccion",
                    "DEL ": "fecha_inicio",
                    "AL": "fecha_fin",
                    "DIA": "cania_molida_diaria",
                    "SEM.1": "cania_molida_semanal",
                    "FECHA ": "cania_molida_semanal_acumulada",
                    "SEM.2": "Produccción_semanal",
                    "FECHA": "Produccción_semanal_acumulada",
                    "SEM.3": "rendimiento_semanal",
                    "FECHA.1": "rendimiento_semanal_acumulado",
                    "SITIO": "sitio",
                    "PLAN NEGOCIO": "plan_negocio",
                    "ZAFRA": "zafra"
                }
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPPLANPRODUCCION"), os.getenv("SPADDPLANPRODUCCION"), column_mapping)
                
            if os.getenv("REALPRODUCTION_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                "Almacén": "almacen",
                "Fe.contabilización": "fe_contab",
                "Documento material": "documento_material",
                "Texto de clase de movimiento": "texto_clase_movimiento",
                "Clase de movimiento": "clase_movimiento",
                "Texto breve de material": "texto_material",
                "Nombre 1": "nombre1",
                "Material": "material",
                "Centro": "centro",
                "Cliente": "cliente",
                "Cantidad": "cantidad",
                "Unidad medida base": "unidad_medida_base",
                "Ctd.en UM entrada": "cantidad_um_entrada",
                "Proveedor": "proveedor",
                "Un.medida de entrada": "unidad_medida_entrada",
                "Impte.mon.local": "importe_mon_local",
                "Moneda": "moneda",
                "Fecha de documento": "fecha_documento",
                "Referencia": "referencia",
                "Nombre del usuario": "usuario",
                "Lote": "lote",
                "Texto cab.documento": "texto_cab_documento",
                "Valor de venta": "valor_venta",
                "Pedido cliente": "pedido_cliente",
                "Reparto pedido clte.": "reparto_pedido_cliente",
                "Posición": "posicion",
                "Orden": "orden",
                "Centro de coste": "centro_coste",
                "Pedido": "pedido"
                }

                read_csv_file(os.path.join(folder, filename), os.getenv("TPVREALPRODUCTION"), os.getenv("SPADDREALPRODUCTION"), column_mapping)
            
            
            # **********    PLAN DE ALMACENAJE  **********
            
            if os.getenv("INVENTORY_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    
                    "ID" : "idCoupa",
                    "Site Name" : "site_name",
                    "Product Name" : "product_name",
                    "Organization Name" : "organization_name",
                    "Period Name" : "period_name",
                    "Pre Build Inventory" : "pre_build_inventory",
                    "Cycle Stock" : "cycle_stock",
                    "Turn Estimated Inventory" : "turn_estimated_inventory",
                    "Total Inventory" : "total_inventory",
                    "Total Inv Holding Cost" : "total_inv_holding_cost",
                    "Total Ending Inventory" : "total_ending_inventory",
                    "Total Ending Inv Holding Cost" : "total_ending_inv_holding_cost",
                    "Scenario" : "scenario",
                    "Scenario ID" : "scenario_ID",
                    "Sub-Scenario ID" : "sub_Scenario_ID",
                    "Work In Progress Inventory" : "work_in_progress_inventory",
                    "Period No" : "period_no",
                    "Safety Inventory" : "safety_inventory",
                    "Transportation Safety Stock" : "transportation_safety_stock",
                    "Transportation Safety Stock Cost" : "transportation_safety_stock_cost",
                    "Scheduled Receipt" : "scheduled_receipt",
                    "Excess Inventory" : "excess_inventory"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPINVENTORY"), os.getenv("SPADDINVENTORY"), column_mapping)
            
            if os.getenv("ACUMULATEDINVENTORIES_BOOK") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "BODEGA": "bodega",
                    "ALMACEN": "almacen",
                    "MATERIAL": "material",
                    "PRESENTACION": "presentacion",
                    "LOTE": "lote",
                    "fecha_descarga": "fecha_descarga",
                    "tipo_de_inventario": "tipo_de_inventario",
                    "inventario_ton": "inventario_ton"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TPVACUMULATEDINVENTORIES"), os.getenv("SPADDACUMULATEDINVENTORIES"), column_mapping)
                

            # # ********************    PLAN DE DISTRIBUCIÓN  ********************
            
            if os.getenv("CUSTOMER_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "ID" : "idCoupa",
                    "Source Name" : "source_name",
                    "Customer Name" : "customer_name",
                    "Product Name" : "product_name",
                    "Organization Name" : "organization_name",
                    "Mode" : "mode",
                    "Departing Period Name" : "departing_period_name",
                    "Departing Period Number" : "departing_period_number",
                    "Total Demand" : "total_demand",
                    "Total Demand Served" : "total_demand_served",
                    "Flow Units" : "flow_units",
                    "Flow Weight" : "flow_weight",
                    "Flow Cubic" : "flow_cubic",
                    "Flow Revenue" : "flow_revenue",
                    "Outbound Warehousing Policy Cost" : "outbound_warehousing_policy_cost",
                    "Transportation Policy Cost" : "transportation_policy_cost",
                    "Sourcing Policy Cost" : "sourcing_policy_cost",
                    "Duty Cost" : "duty_cost",
                    "Intransit Inventory Holding Cost" : "intransit_inventory_holding_cost",
                    "Service Hours" : "service_hours",
                    "Service Distance" : "service_distance",
                    "CO2" : "co2",
                    "Scenario" : "scenario",
                    "Scenario ID" : "scenario_id",
                    "Sub-Scenario ID" : "sub_scenario_id",
                    "In Transit Inventory" : "in_transit_inventory",
                    "CO2 Cost" : "co2_cost",
                    "Total Cost" : "total_cost",
                    "Lead Time Cost" : "lead_time_cost",
                    "Arriving Period Name" : "arriving_period_name",
                    "Arriving Period Number" : "arriving_period_number",
                    "Sourcing Process Cost" : "sourcing_process_cost",
                    "Transportation Process Cost" : "transportation_process_cost",
                    "Outbound Inventory Process Cost" : "outbound_inventory_process_cost",
                    "Total Outbound Warehousing Cost" : "total_outbound_warehousing_cost",
                    "Total Sourcing Cost" : "total_sourcing_cost",
                    "Total Transportation Cost" : "total_transportation_cost",
                    "Shipment Size" : "shipment_size",
                    "Shipment Size Basis" : "shipment_size_basis",
                    "Temperature Class" : "temperature_class",
                    "Hazardous Goods" : "hazardous_goods",
                    "Mode Type" : "mode_type",
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPCUSTOMERFLOW"), os.getenv("SPADDCUSTOMERFLOW"), column_mapping)
                
            if os.getenv("INTERFACILITY_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "ID": "idCoupa",
                    "Source Name": "source_name",
                    "Destination Name": "destination_name",
                    "Product Name": "product_name",
                    "Mode": "mode",
                    "Organization Name": "organization_name",
                    "Departing Period Name": "departing_period_name",
                    "Departing Period Number": "departing_period_number",
                    "Flow Units": "flow_units",
                    "Flow Weight": "flow_weight",
                    "Flow Cubic": "flow_cubic",
                    "Inbound Warehousing Policy Cost": "inbound_warehousing_policy_cost",
                    "Outbound Warehousing Policy Cost": "outbound_warehousing_policy_cost",
                    "Transportation Policy Cost": "transportation_policy_cost",
                    "Sourcing Policy Cost": "sourcing_policy_cost",
                    "Duty Cost": "duty_cost",
                    "Intransit Inventory Holding Cost": "intransit_inventory_holding_cost",
                    "Service Hours": "service_hours",
                    "Service Distance": "service_distance",
                    "CO2": "CO2",
                    "Cycle Stock": "cycle_stock",
                    "Replenishment Frequency": "replenishment_frequency",
                    "In Transit Inventory": "in_transit_inventory",
                    "CO2 Cost": "CO2_cost",
                    "Total Cost": "total_cost",
                    "Lead Time Cost": "lead_time_cost",
                    "Arriving Period Name": "arriving_period_name",
                    "Arriving Period Number": "arriving_period_number",
                    "Scenario": "scenario",
                    "Scenario ID": "scenario_id",
                    "Sub-Scenario ID": "sub_scenario_id",
                    "Sourcing Process Cost": "sourcing_process_cost",
                    "Transportation Process Cost": "transportation_process_cost",
                    "Inbound Warehousing Process Cost": "inbound_warehousing_process_cost",
                    "Outbound Warehousing Process Cost": "outbound_warehousing_process_cost",
                    "Total Sourcing Cost": "total_sourcing_cost",
                    "Total Inbound Warehousing Cost": "total_inbound_warehousing_cost",
                    "Total Outbound Warehousing Cost": "total_outbound_warehousing_cost",
                    "Total Transportation Cost": "total_transportation_cost",
                    "Shipment Size": "shipment_size",
                    "Shipment Size Basis": "shipment_size_basis",
                    "Temperature Class": "temperature_class",
                    "Hazardous Goods": "hazardous_goods",
                    "Mode Type": "mode_type"
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TVPWAREHOUSEFLOW"), os.getenv("SPADDWAREHOUSEFLOW"), column_mapping)
                
            
            # # ********************    GDI  ********************

            if os.getenv("INVOICEDEXPENSES_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "St": "st",
                    "Hoja de entrada": "id_hoja_de_entrada",
                    "Usuario que genera gasto": "usuario_gasto",
                    "Fecha de hoja de entrada": "fecha_hoja_de_entrada",
                    "Texto breve": "texto_breve",
                    "Monto": "monto",
                    "Cantidad entrada": "cantidad",
                    "UdM Entrada": "um_cantidad",
                    "$/ ton": "costo_por_peso",
                    "Cantidad solicitada": "cantidad_solicitada",
                    "Unidad de medida": "um_medida",
                    "Valor total": "valor_total",
                    "Toneladas por transporte": "peso",
                    "Unidad de peso": "um_peso",
                    "Moneda": "moneda",
                    "Usuario que genera pedido": "usuario_pedido",
                    "Cl.documento compras": "cl_documento_compras",
                    "Pedido": "pedido",
                    "Posición": "posicion",
                    "Fecha de pedido": "fecha_pedido",
                    "Grupo de compras": "grupo_de_compras",
                    "Proveedor": "id_proveedor",
                    "Descripción Proveedor": "descripcion_proveedor",
                    "Indicador de borrado": "indicador_de_borrado",
                    "Centro": "centro",
                    "Centro gestor": "centro_gestor",
                    "Centro de costos": "centro_de_costos",
                    "Almacén": "almacen",
                    "Denominación Almacén": "denominacion_almacen",
                    "PosPre": "pospre",
                    "Cuenta mayor": "cuenta_mayor",
                    "Descripción cuenta": "descripcion_cuenta_mayor",
                    "Entrega": "referencia",
                    "Nº de transporte": "n_de_transporte",
                }
                
                read_csv_file(os.path.join(folder, filename), os.getenv("TPVINVOICEDEXPENSES"), os.getenv("SPADDINVOICEDEXPENSES"), column_mapping)

            if os.getenv("CURRENCYCONVERSION_SHEET") in filename:
                print(f"Procesando {filename}...")  
                
                column_mapping = {
                    "peso": "peso",
                    "dolar": "dolar",
                    "fecha": "fecha"
                }

                read_csv_file(os.path.join(folder, filename), os.getenv("TPVCURRENCYCONVERSION"), os.getenv("SPADDCURRENCYCONVERSION"), column_mapping)
            
    
# Ejecución de la funcion principal
if __name__ == "__main__":
    log_file = setup_global_logger("errores_tvp", prefix="ejecucion")
    status = "Exitoso"

    try:
        process_folder(os.getenv("ROOT_PATH"))

    except Exception as e:
        status = "Fallido"
        print("="*60)
        print(f"❌ ERROR: {e}")
        traceback.print_exc()
        print("="*60)
        print(f"STATUS: {status}")
        print(f"LOG_FILE: {os.path.basename(log_file)}")

    else:
        print(f"STATUS: {status}")

    finally:
        print("="*60)
        print(f"Fin de ejecución - {datetime.now()}")
        print(f"Archivo de log: {os.path.basename(log_file)}")
        print("="*60)