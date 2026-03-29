/*
======================================================================================================================
Script general de creación de vistas para indicadores

================================================================================
Vistas finales para consumir:

	vw_distributionPlanIndicator
	vw_invoicedExpensesIndicator
	vw_productionPlanIndicator
	vw_salesPlanIndicator
	vw_InventoryPlanIndicator

================================================================================

Elaborado por: JOSE CARLOS JOAQUIN VAZQUEZ - TESIS IT & AUTOMATION
Fecha: 31/10/2025

Modificado por: 
Fecha: 
Motivo: 
================================================================================
*/

--	**********	Vistas para el indicador plan de Ventas	**********

/* ============================================================
   Vista vw_movementsReferences:
   Unifica, transforma y enriquece los movimientos de clientes
   y movimientos de bodega (warehouse) para generar una vista
   consolidada de referencias logísticas (entregas y traslados).
   ------------------------------------------------------------
   INCLUYE:
   - Datos base de customersMovementsU y warehouseMovementsU
   - Unión con catálogos SAP, calendario, destinos, orígenes,
     productos y transportistas
   - Cálculos de campos derivados (estatusSAP, origen lógico,
     grupo de clase, año de lote, tipo de movimiento, etc.)
   ============================================================ */
CREATE OR ALTER VIEW dbo.vw_movementsReferences
AS
WITH ProcessCustomersMovementsU AS (
    SELECT
        id_customersMovementsU, 
        0 as id_warehouseMovementsU,
        ISNULL(entrega,0) AS entrega, 
        ISNULL(toneladas,0) AS toneladas, 
        ISNULL(claseentrega,'') AS claseentrega, 
        ISNULL(transportista,'') AS transportista, 
        ISNULL(lote,'') AS lote, 
        ISNULL(material,0) AS material, 
        ISNULL(destino_corto,'') AS destino_corto, 
        ISNULL(almacen_corto,'') AS almacen_corto, 
        ISNULL(almacendestino_corto,'') AS almacendestino_corto, 
        ISNULL(calidad_tipotransporte,'') AS calidad_tipotransporte, 
        ISNULL(CONCAT(destino_corto,'_',almacendestino_corto),'') AS destino_homologado, 
        RIGHT(ISNULL(lote,''),5) AS anio_lote, 
        CASE WHEN claseentrega = 'ZPEZ' THEN 'ZPEZ' ELSE 'OTRAS' END AS grupo_clase, 
        fechadecarga, 
        fechaprogramada, 
        'CLIENTES' AS tipoMovimiento
    FROM customersMovementsU
    WHERE material BETWEEN 56110016 AND 56110127 -- Filtra materiales válidos
),
ProcessWarehouseMovementsU AS (
    SELECT 
        0 as id_customersMovementsU,
        id_warehouseMovementsU,
        ISNULL(entrega,0) AS entrega, 
        ISNULL(toneladas,0) AS toneladas, 
        ISNULL(claseentrega,'') AS claseentrega, 
        ISNULL(transportista,'') AS transportista, 
        ISNULL(lote,'') AS lote, 
        ISNULL(material,0) AS material, 
        ISNULL(destino_corto,'') AS destino_corto, 
        ISNULL(almacen_corto,'') AS almacen_corto, 
        ISNULL(almacendestino_corto,'') AS almacendestino_corto, 
        ISNULL(calidad_tipotransporte,'') AS calidad_tipotransporte, 
        ISNULL(CONCAT(destino_corto,'_',almacendestino_corto),'') AS destino_homologado, 
        RIGHT(ISNULL(lote,''),5) AS anio_lote, 
        CASE WHEN claseentrega = 'ZPEZ' THEN 'ZPEZ' ELSE 'OTRAS' END AS grupo_clase, 
        fechadecarga, 
        fechaprogramada, 
        'BODEGAS' AS tipoMovimiento
    FROM warehouseMovementsU
    WHERE material BETWEEN 56110016 AND 56110127 -- Filtra materiales válidos
    ),
-- Filtro de productos válidos
ProductsFiltered AS (
    SELECT *
    FROM productsCatalogU
    WHERE material_plan_ventas NOT IN ('AZUCAR BLANCO POPULAR 1450 KG')
),
--Unión de movimientos de clientes y bodega
ConcentratedMovementsPDP AS (
    select * from ProcessCustomersMovementsU
    UNION ALL
    SELECT * FROM ProcessWarehouseMovementsU
)

--Selección final de  movimientos PDP: combinación con catálogos y movimientos sap
    SELECT
        T1.entrega AS referencia,
        COALESCE(T1.fechadecarga, T1.fechaprogramada) AS fecha,
        T1.destino_corto AS cliente,
        ISNULL(T7.modo,'TRAILER') AS modo,
        T1.transportista,
        T1.claseentrega,
        T1.grupo_clase,
        T1.lote,
        T1.anio_lote,
        T2.canal,
        T2.motivo,
        T2.X,
        T2.tarifa,
        T1.toneladas,
        ISNULL(T2.id_sapMovements, 0) AS id_sapMovements,
        CASE WHEN T1.tipoMovimiento = 'CLIENTES' THEN ISNULL(T1.id_customersMovementsU, 0) ELSE 0 END AS id_customersMovementsU,
        CASE WHEN T1.tipoMovimiento = 'BODEGAS' THEN ISNULL(T1.id_warehouseMovementsU, 0) ELSE 0 END AS id_warehouseMovementsU,
        ISNULL(T3.id_calendarCatalogU, 0) AS id_calendarCatalogU,
        ISNULL(T4.id_destinationsCatalogU, 0) AS id_destinationsCatalogU,
        ISNULL(T5.id_originsCatalogU, 0) AS id_originsCatalogU,
        ISNULL(T6.id_productsCatalogU, 0) AS id_productsCatalogU,
        T1.tipoMovimiento,
        CASE WHEN T2.referencia > 0 THEN 1 ELSE 0 END AS estatusSAP,
		-- Determinación del origen logístico
        COALESCE(
            T5.nombre_corto,
            CASE 
                WHEN T2.almacen_desc = 'AZUCAR CRUDO' AND T1.lote LIKE 'ALM%' THEN 'I. ALM'
                WHEN T2.almacen_desc = 'MIEL' AND T1.lote LIKE 'ALM%' THEN 'I. ALM'
                WHEN T2.almacen_desc = 'MIEL' AND T1.lote LIKE 'PSC%' THEN 'I. PSL'
                WHEN T2.almacen_desc = 'MIEL' AND T1.lote LIKE 'ITV%' THEN 'I. TV'
                WHEN T2.almacen_desc = 'AZÚCAR 50 KG' AND T2.centro = 'INGENIO TRES VALLES' THEN 'I. TV'
                WHEN T2.almacen_desc = 'AZÚCAR 50 KG' AND T2.centro = 'INGENIO ADOLFO LÓPEZ MATEOS' THEN 'I. ALM'
                WHEN T2.almacen_desc = 'AZÚCAR 50 KG' AND T2.centro = 'INGENIO PLAN DE SAN LUIS' THEN 'I. PSL'
                WHEN T2.almacen_desc = 'AZÚCAR SÚP.SACO' AND T2.centro = 'INGENIO TRES VALLES' THEN 'I. TV'
                WHEN T2.almacen_desc = 'AZÚCAR SÚP.SACO' AND T2.centro = 'INGENIO ADOLFO LÓPEZ MATEOS' THEN 'I. ALM'
                WHEN T2.almacen_desc = 'AZÚCAR SÚP.SACO' AND T2.centro = 'INGENIO PLAN DE SAN LUIS' THEN 'I. PSL'
                WHEN T2.almacen_desc = 'BODEGA AZÚCAR' AND T2.centro = 'INGENIO TRES VALLES' THEN 'I. TV'
                WHEN T2.almacen_desc = 'BODEGA AZÚCAR' AND T2.centro = 'INGENIO ADOLFO LÓPEZ MATEOS' THEN 'I. ALM'
                WHEN T2.almacen_desc = 'BODEGA AZÚCAR' AND T2.centro = 'INGENIO PLAN DE SAN LUIS' THEN 'I. PSL'
                ELSE 'REVISAR'
            END
        ) AS origen
    FROM ConcentratedMovementsPDP T1
    LEFT JOIN sapMovements T2 ON T1.entrega = T2.referencia
    LEFT JOIN calendarCatalogU T3 ON T3.fecha = COALESCE(T1.fechadecarga, T1.fechaprogramada)
    LEFT JOIN destinationsCatalogU T4 ON T1.destino_corto = T4.nombre_PDP
    LEFT JOIN originsCatalogU T5 ON UPPER(LTRIM(RTRIM(T1.almacen_corto))) = UPPER(LTRIM(RTRIM(T5.nombre_PDP)))
    LEFT JOIN ProductsFiltered T6 ON T1.material = T6.material_SAP
    LEFT JOIN (
        SELECT nombre, MAX(modo) AS modo
        FROM carrierCatalogU
        GROUP BY nombre
        ) T7 ON UPPER(LTRIM(RTRIM(T1.transportista))) = UPPER(LTRIM(RTRIM(T7.nombre)))
;
GO

/* 
 VISTAvw_salesPlanIndicator
   Combina la información del plan de ventas (salesPlanU) con los movimientos reales (vw_movementsReferences) 
   para generar indicadores comparativos entre lo planeado y lo ejecutado (toneladas reales vs demanda planificada).
   Realiza:
	   1. Normalización de destinos duplicados.
	   2. Procesamiento del plan de ventas.
	   3. Consolidación de movimientos reales.
	   4. Unión final para comparar plan vs ejecución.
*/

CREATE OR ALTER VIEW dbo.vw_salesPlanIndicator
AS
WITH DestinosRN AS (
	-- Se obtiene una lista de destinos del catálogo.
    -- ROW_NUMBER() se usa para detectar registros duplicados (mismo nombre) y asignarles un número de fila.
    SELECT 
        id_destinationsCatalogU, 
        nombre, 
        nombre_ventas,
        ROW_NUMBER() OVER (PARTITION BY nombre ORDER BY id_destinationsCatalogU ASC) AS RN
    FROM dbo.destinationsCatalogU
),
	-- Selecciona solo una ocurrencia por nombre de destino.
	-- Permite estandarizar los nombres de ventas.
DestinosFinal AS (
    SELECT T1.id_destinationsCatalogU, T1.nombre, T2.nombre_ventas
    FROM DestinosRN T1
    INNER JOIN DestinosRN T2 
        ON T1.nombre = T2.nombre 
       AND T1.RN = 1
),
/*
	- Integra el plan de ventas (salesPlanU) con:
        • Catálogo de productos
        • Catálogo de destinos (normalizado)
        • Catálogo de calendario
    - Calcula un campo identificador de nombre (año_mes_zafra)
    - Filtra productos específicos (no deseados)
    - Reemplaza valores nulos de demanda con cero.
*/
ProcessSalesPlanU AS (
    SELECT 
        T1.mercado,
        T1.tag_mp,
        T1.motivo_de_pedido,
        T1.referencia,
        T1.condiciones_de_crédito,
        T1.cliente,
        T3.nombre AS concatenate_dest_sap,
        T1.transporte,
        T1.marca,
        T1.envase,
        T1.calidad,
        T1.material_sap,
        T1.periodo,
        ISNULL(T1.demanda,0) AS demanda,
        CAST(YEAR(T1.fecha_entrega) AS VARCHAR(4)) + '_' +
            UPPER(LEFT(FORMAT(T1.fecha_entrega, 'MMM', 'es-ES'), 1)) +
            LOWER(SUBSTRING(FORMAT(T1.fecha_entrega, 'MMM', 'es-ES'), 2, 2)) + '_' +
            TRY_CONVERT(VARCHAR(4),T4.zafra) AS identificador_de_nombre,
        T2.id_productsCatalogU,
        T3.id_destinationsCatalogU,
        T4.id_calendarCatalogU
    FROM dbo.salesPlanU T1
    LEFT JOIN dbo.productsCatalogU T2 
        ON T2.id_productsCatalogU = T1.id_productsCatalogU
       AND T2.material_plan_ventas NOT IN ('AZUCAR BLANCO POPULAR 1450 KG')
    LEFT JOIN DestinosFinal T3
        ON T3.nombre_ventas = T1.concatenate_dest_sap
    LEFT JOIN dbo.calendarCatalogU T4 
        ON T4.fecha = T1.periodo
),
/*
	- Agrupa la información de movimientos (vw_movementsReferences) por destino, producto y periodo.
    - Calcula las toneladas reales por combinación única.
    - Se agregan datos descriptivos de destino y producto.
*/
Movements AS (
    SELECT 
        T1.id_calendarCatalogU,
        T1.id_destinationsCatalogU,
        T1.id_productsCatalogU,
        T2.id_periodo_anio_mes,
        MAX(T2.periodo_anio_mes) AS periodo_anio_mes,
        MAX(T3.grupo_destino) AS grupo_destino,
        T3.nombre_corto,
        MAX(T3.nombre_planta) AS nombre_planta,
        MAX(T4.nombre) AS nombre_producto,
        T4.id_producto,
        MAX(T4.grupo_producto) AS grupo_producto,
        SUM(T1.toneladas) AS toneladas
    FROM vw_movementsReferences T1
    LEFT JOIN dbo.calendarCatalogU T2 
        ON T2.id_calendarCatalogU = T1.id_calendarCatalogU
    LEFT JOIN dbo.destinationsCatalogU T3 
        ON T3.id_destinationsCatalogU = T1.id_destinationsCatalogU
    LEFT JOIN dbo.productsCatalogU T4 
        ON T4.id_productsCatalogU = T1.id_productsCatalogU
    GROUP BY T1.id_calendarCatalogU, T1.id_destinationsCatalogU, T1.id_productsCatalogU, 
             T2.id_periodo_anio_mes, T3.nombre_corto, T4.id_producto
),
	-- Integra la información procesada del plan con catálogos
	--para obtener datos de calendario, destino y producto.
SalesPlan AS (
    SELECT 
        T1.identificador_de_nombre,
        T2.id_periodo_anio_mes,
        T2.periodo_anio_mes,
        T3.grupo_destino,
        T3.nombre_corto,
        T3.nombre_planta,
        T4.nombre AS nombre_producto,
        T4.id_producto,
        T4.grupo_producto,
        T1.id_calendarCatalogU,
        T1.id_destinationsCatalogU,
        T1.id_productsCatalogU,
        T1.demanda
    FROM ProcessSalesPlanU T1
    LEFT JOIN dbo.calendarCatalogU T2 
        ON T2.id_calendarCatalogU = T1.id_calendarCatalogU
    LEFT JOIN dbo.destinationsCatalogU T3 
        ON T3.id_destinationsCatalogU = T1.id_destinationsCatalogU
    LEFT JOIN dbo.productsCatalogU T4 
        ON T4.id_productsCatalogU = T1.id_productsCatalogU
)
/*
	- Se realiza un INNER JOIN entre movimientos reales y plan.
	- El cruce se hace por:
		• nombre_producto
		• nombre_corto (destino)
		• periodo_anio_mes
	- Devuelve campos duplicados para comparar:
		• Prefijo Mov_ → información real
		• Prefijo Plan_ → información planeada
*/
SELECT
    T1.id_calendarCatalogU     AS Mov_id_calendar,
    T1.id_destinationsCatalogU AS Mov_id_destino,
    T1.id_productsCatalogU     AS Mov_id_producto,
    T1.id_periodo_anio_mes     AS Mov_id_periodo,
    T1.periodo_anio_mes        AS Mov_periodo,
    T1.grupo_destino           AS Mov_grupo_destino,
    T1.nombre_corto            AS Mov_nombre_corto,
    T1.nombre_planta           AS Mov_nombre_planta,
    T1.nombre_producto         AS Mov_nombre_producto,
    T1.id_producto             AS Mov_id_producto_ref,
    T1.grupo_producto          AS Mov_grupo_producto,
    T1.toneladas               AS Mov_toneladas,
    T2.id_calendarCatalogU     AS Plan_id_calendar,
    T2.id_destinationsCatalogU AS Plan_id_destinations,
    T2.id_productsCatalogU     AS Plan_id_products,
    T2.identificador_de_nombre AS Plan_identificador,
    T2.id_periodo_anio_mes     AS Plan_id_periodo,
    T2.periodo_anio_mes        AS Plan_periodo,
    T2.grupo_destino           AS Plan_grupo_destino,
    T2.nombre_corto            AS Plan_nombre_corto,
    T2.nombre_planta           AS Plan_nombre_planta,
    T2.nombre_producto         AS Plan_nombre_producto,
    T2.id_producto             AS Plan_id_producto_ref,
    T2.grupo_producto          AS Plan_grupo_producto,
    T2.demanda                 AS Plan_demanda
FROM Movements T1
INNER JOIN SalesPlan T2
ON T1.nombre_producto = T2.nombre_producto
AND T1.nombre_corto = T2.nombre_corto
AND T1.periodo_anio_mes = T2.periodo_anio_mes
;
GO

--	**********	Vistas para el indicador plan de producción	**********
/*Vista dbo.vw_processProductionPlanU
	-   Consolida y clasifica la producción real registrada en SAP (tabla realProductionU) para generar un resumen de producción por sitio, tipo de movimiento y periodo. 
	-   Se enfoca en dos tipos de procesos:
	-     1. Producción en ingenios (centros de producción principales)
	-     2. Reenvase en bodegas (bodega de paraje)
	-   Estandariza la información de producción real para su comparación con el plan de producción y plan de negocio.
*/
CREATE OR ALTER VIEW dbo.vw_processProductionPlanU
AS
	--   Extrae y normaliza los registros base de producción real.
	--   Filtra por materiales válidos y fechas contables válidas.
	WITH RealProductionBase AS (
		select 
			T1.almacen,
			T1.fe_contab,
			T1.clase_movimiento,
			T1.material,
			T1.centro,
			T1.cantidad,
			T1.unidad_medida_base,
			T1.referencia,
			T1.usuario,
			T1.lote,
			LEFT(T1.orden,2) AS orden,
			T1.pedido,
			T2.nombre AS producto
		from dbo.realProductionU T1
		LEFT JOIN productsCatalogU T2 ON T2.material_SAP = T1.material
		WHERE (T1.fe_contab IS NOT NULL or T1.fe_contab <> '0001-01-01 00:00:00.0000000')
		AND (T1.material BETWEEN 56110016 AND 56110127)
	),
	--   Agrupa la producción real proveniente de los ingenios (sitios productivos).
    --   Filtra por movimientos 101/102 (entrada/salida de producción).
    --   Calcula el total en toneladas por material, sitio y periodo.
	ProduccionDeIngenios AS (
		SELECT 
			MAX(T1.almacen) AS almacen,
			MAX(T1.fe_contab) AS fe_contab,
			MAX(T1.clase_movimiento) AS clase_movimiento,
			MAX(T1.material) AS material,
			MAX(T1.centro) AS centro,
			MAX(T1.cantidad) AS cantidad,
			MAX(T1.unidad_medida_base) AS unidad_medida_base,
			MAX(T1.referencia) AS referencia,
			MAX(T1.usuario) AS usuario,
			MAX(T1.lote) AS lote,
			MAX(T1.orden) AS orden,
			MAX(T1.pedido) AS pedido,
			MAX(T1.producto) AS producto,
			MAX(RIGHT(T1.lote,5)) AS anio_lote,
			CASE 
				WHEN (T1.centro = 1100 AND T1.almacen <> 3040) THEN 'I. ALM'
				WHEN (T1.centro = 1200 AND T1.almacen <> 3040) THEN 'I. TV'
				WHEN (T1.centro = 1300 AND T1.almacen <> 3040) THEN 'I. PSL'
				ELSE ''
			END AS sitio,
			CONCAT(YEAR(T1.fe_contab),'_',UPPER(LEFT(DATENAME(MONTH,T1.fe_contab),3))) AS periodo,
			SUM(T1.cantidad) as toneladas
		FROM RealProductionBase T1
		WHERE T1.orden IS NOT NULL
		AND T1.orden <> ''
		AND T1.orden NOT IN (70)
		AND T1.clase_movimiento IN ('101', '102')
		AND T1.almacen <= 3006
		GROUP BY T1.fe_contab, 
				CASE 
				WHEN (T1.centro = 1100 AND T1.almacen <> 3040) THEN 'I. ALM'
				WHEN (T1.centro = 1200 AND T1.almacen <> 3040) THEN 'I. TV'
				WHEN (T1.centro = 1300 AND T1.almacen <> 3040) THEN 'I. PSL'
				ELSE ''
			END,
			T1.material,
			CONCAT(YEAR(T1.fe_contab),'_',DATENAME(MONTH,T1.fe_contab)),
			RIGHT(T1.lote, 5)
	),
	--   Agrupa los registros de reenvase o transferencias internas en bodegas.
    --   Considera movimientos 309, 310 y Y40 en el almacén 3040.
	ReenvaseEnBodegas AS (
		SELECT 
			MAX(T1.almacen) AS almacen,
			MAX(T1.fe_contab) AS fe_contab,
			MAX(T1.clase_movimiento) AS clase_movimiento,
			MAX(T1.material) AS material,
			MAX(T1.centro) AS centro,
			MAX(T1.cantidad) AS cantidad,
			MAX(T1.unidad_medida_base) AS unidad_medida_base,
			MAX(T1.referencia) AS referencia,
			MAX(T1.usuario) AS usuario,
			MAX(T1.lote) AS lote,
			MAX(T1.orden) AS orden,
			MAX(T1.pedido) AS pedido,
			MAX(T1.producto) AS producto,
			MAX(RIGHT(T1.lote,5)) AS anio_lote,
			'B. PARAJE' AS sitio,
			CONCAT(YEAR(T1.fe_contab),'_',UPPER(LEFT(DATENAME(MONTH,T1.fe_contab),3))) AS periodo,
			SUM(T1.cantidad) as toneladas
		FROM RealProductionBase T1
		WHERE T1.orden= ''
		AND T1.clase_movimiento IN ('309','310','Y40')
		AND T1.almacen = 3040
		AND T1.centro <> 1200
		GROUP BY T1.pedido, T1.fe_contab, T1.material--, 'B. PARAJE'
	)
	-- Unión final de los dos procesos de producción (Ingenios + Reenvase).
	-- Solo se consideran registros con toneladas positivas.
	SELECT * FROM ProduccionDeIngenios 
	where toneladas > 0

	UNION ALL

	SELECT * FROM ReenvaseEnBodegas 
	where toneladas > 0

GO
/*
	Vista dbo.vw_productionPlanIndicator
	-  Combina tres fuentes de información de producción:
	-    1. Plan de Producción (planProduction)
	-    2. Plan de Negocio (bussinessPlanU)
	-    3. Producción Real (vw_processProductionPlanU) con el fin de comparar y generar indicadores por periodo, sitio y producto.
	-  Facilita el análisis comparativo entre escenarios planeados y reales mediante la integración de datos en un formato común.
*/
CREATE OR ALTER VIEW dbo.vw_productionPlanIndicator
AS
-- Determina el escenario inicial y actual (según IDs específicos).
WITH CurrentsScenarios AS (
    SELECT MIN(scenario_id) AS scenario_inicial,
            MAX(scenario_id) AS scenario_actual
        FROM planProduction
        WHERE scenario_id IN (19,26,33,36,39)
),
-- Transforma los escenarios obtenidos en filas (mediante UNPIVOT).
ScenariosUtilizados AS (
    select tipo_scenario, scenario_id 
    from CurrentsScenarios
    UNPIVOT (
        scenario_id for tipo_scenario in (scenario_inicial, scenario_actual)
    ) AS upvt
),
-- Obtiene la descripción de cada escenario desde planProduction.
Scenarios AS (
    SELECT T1.scenario_id, max(ISNULL(T2.scenario,'')) as scenario
    FROM ScenariosUtilizados T1
    LEFT JOIN planProduction T2 
        ON T2.scenario_id = T1.scenario_id
    group by T1.scenario_id
),
-- Filtra y normaliza el plan de producción actual e inicial.
ProcessPlanProduccion AS (
    SELECT 
        T1.*, 
        CONCAT(T1.start_period_name,'_',T1.site_name,'_',T1.product_name,'_',T1.scenario_id) AS key_coupa
    FROM planProduction T1
    WHERE T1.scenario_id IN ((SELECT scenario_inicial FROM CurrentsScenarios),(SELECT scenario_actual FROM CurrentsScenarios))
),
--   Calcula la producción diaria esperada a partir del total mensual dividiendo entre los días del mes.
PlanProduccion AS (
    SELECT 
        T1.start_period_name AS periodo,
        T2.periodo_anio_semana AS semana,
        T2.fecha AS dia,
        T1.site_name AS sitio,
        T1.product_name AS producto,
        ROUND(T1.total_available_production_weight / DAY(EOMONTH(T2.fecha)), 2) AS produccion,
        T1.scenario_id,
        T1.scenario
    FROM ProcessPlanProduccion T1
    LEFT JOIN calendarCatalogU T2 ON T1.start_period_name = T2.periodo_anio_mes
),
--   Prepara los datos del plan de negocio, calculando producción diaria a partir de la producción semanal y días de zafra.
ProcessBusinessPlan AS (
    SELECT 
        T1.id_bussinessPlanU,
        T1.dias_zafra, 
        T1.id_semana_produccion, 
        T1.fecha_inicio, 
        T1.fecha_fin,
        T1.cania_molida_diaria,
        T1.cania_molida_semanal,
        T1.cania_molida_semanal_acumulada,
        T1.Produccción_semanal, 
        T1.sitio, 
        T1.plan_negocio, 
        T1.producto,
        TRY_CONVERT(DECIMAL(18,10),T1.Produccción_semanal) / TRY_CONVERT(DECIMAL(18,10), LTRIM(RTRIM(T1.dias_zafra))) AS produccion_diaria,
        T2.periodo_anio_mes,
        T2.periodo_anio_semana,
        t2.fecha
    FROM bussinessPlanU T1
    LEFT JOIN calendarCatalogU T2 ON T2.fecha = T1.fecha_inicio
    ),
--   Duplica los escenarios para cada registro del plan de negocio (mediante CROSS JOIN con los escenarios).
BusinessPlan AS (
    SELECT
        T1.periodo_anio_mes AS periodo,
        T1.periodo_anio_semana AS semana,
        T1.fecha AS dia,
        T1.sitio,
        T1.producto,
        T1.produccion_diaria AS produccion,
        T2.scenario_id,
        T2.scenario
    FROM ProcessBusinessPlan T1
    CROSS JOIN Scenarios T2
    ),
--   Relaciona la producción real con el calendario para obtener semana y día.
ProcessRealPlan AS (
    SELECT 
        T1.periodo,
        T2.periodo_anio_semana,
        T2.fecha,
        T1.sitio,
        T1.producto,
        T1.toneladas
    FROM vw_processProductionPlanU T1
    LEFT JOIN calendarCatalogU T2 ON T2.fecha = T1.fe_contab
),
--   Replica los escenarios en la producción real.
RealPlan AS (
SELECT
    T1.periodo,
    T1.periodo_anio_semana AS semana,
    T1.fecha AS dia,
    T1.sitio,
    T1.producto,
    T1.toneladas AS produccion,
    T2.scenario_id,
    T2.scenario
FROM ProcessRealPlan T1
CROSS JOIN Scenarios t2
)
--   Combina plan de producción, plan de negocio y producción real en un solo conjunto para análisis comparativo.
SELECT * FROM PlanProduccion
UNION ALL
SELECT * FROM BusinessPlan
UNION ALL
SELECT * FROM RealPlan
;
GO

--	**********	Vistas para el indicador plan de almacenaje (inventarios)	**********
/*
	- Vista dbo.vw_InventoryPlanIndicator
        Esta vista consolida y estandariza la información de inventarios reales, inventarios preparados y planeados a partir de distintas fuentes:
        - Inventarios acumulados (accumulatedInventories)
        - Planes de almacenamiento (storagePlan)
        - Catálogos de calendario y productos
    - Relaciona datos reales con escenarios de planeación para análisis de desempeño logístico y operativo.
*/
CREATE OR ALTER VIEW dbo.vw_InventoryPlanIndicator
AS
WITH
/*
    - Limpia y clasifica los inventarios acumulados por tipo de bodega o sitio.
    - Asigna un nombre estándar al sitio (campo 'sitio') basado en patrones del nombre de la bodega.
    - Extrae el año del lote (últimos 5 caracteres).
    - Filtra registros excluyendo inventarios del tipo 'DIFERENCIAS'.
*/
CleanAcumulatedInventories AS (
	SELECT *,
	CASE WHEN bodega LIKE '%ALM Centro%' OR bodega LIKE '%ALM 50%' OR bodega LIKE '%ALM%' OR bodega LIKE '%Ingenio Adolfo%' THEN 'I. ALM'
		WHEN bodega LIKE '%ARGO Peñuela%' THEN 'B. PEÑUELA'
		WHEN bodega LIKE '%Atoyaquillo%' THEN 'B. ATOYAQUILLO'
		WHEN bodega LIKE '%Birasa%' THEN 'B. BIRASA'
		WHEN bodega LIKE '%Dulces Nombres%' THEN 'B. DULCES'
		WHEN bodega LIKE '%IPSL%' OR bodega LIKE '%Ingenio Plan%' THEN 'I. PSL'
		WHEN bodega LIKE '%ITV (PIASA)%' OR bodega LIKE'%ITV%' OR bodega LIKE'%Ingenio Tres%' THEN 'I. TV'
		WHEN bodega LIKE '%Los Mochis%' THEN 'B. MOCHIS'
		WHEN bodega LIKE '%MAGSA%' THEN 'B. ACATLAN'
		WHEN bodega LIKE '%Mexicali vías%' THEN 'B. VIAS'
		WHEN bodega LIKE '%Mexicali%' THEN 'B. MEXICALI'
		WHEN bodega LIKE '%Mochis DISSA%' OR bodega LIKE '%DISSA%' THEN 'B. MOCHIS DISSA'
		WHEN bodega LIKE '%PARAJE%' THEN 'B. PARAJE'
		WHEN bodega LIKE '%Silos Tysa%' THEN 'B. SILOS'
		WHEN bodega LIKE '%Xico%' THEN 'B. XICO'
		WHEN bodega LIKE '%BECA Monterrey%' THEN 'B. BECA'
		WHEN bodega LIKE '%CiCe Monterrey%' THEN 'B. CICE'
		ELSE ''
	END AS sitio,
	RIGHT(lote,5) AS anio_lote
    FROM accumulatedInventories
	WHERE tipo_de_inventario NOT IN ('DIFERENCIAS')
	),
	-- Filtra los datos de los planes de almacenamiento (storagePlan) para incluir únicamente escenarios con IDs entre 19 y 39.
	-- Conserva la información necesaria para calcular los inventarios planeados y preparados.
CleanStoragePlan AS (
	SELECT 
	site_name,
	product_name,
	period_name,
	total_ending_inventory,
	total_ending_inv_holding_cost,
	scenario_ID
	FROM storagePlan WHERE scenario_ID between 19 AND 39
),
/*
    - Procesa los inventarios acumulados reales.
    - Asocia las fechas con los periodos calendario.
    - Asocia los materiales con sus nombres de producto.
    - Calcula el inventario real (en toneladas) para tipo 'CONFORME_BODEGA'.
    - Inicializa en cero los campos de costo y de inventario plan/prep.
*/
ProsecedAcumulatedInventories AS (
	SELECT 
		T1.fecha_descarga AS fecha,
		MAX(T2.id_periodo_anio_semana) AS id_periodo_anio_semana,
		MAX(T2.periodo_anio_semana) AS periodo_anio_semana,
		MAX(T2.id_periodo_anio_mes) AS id_periodo_anio_mes,
		MAX(T2.periodo_anio_mes) AS periodo_anio_mes,
		T1.sitio,
		T3.nombre AS producto,
		CASE
			WHEN T1.tipo_de_inventario like 'CONFORME_BODEGA' THEN  SUM(T1.inventario_ton) 
		END AS inventario_real_ton,
		0 AS inventario_real_costo,
		0 AS inventario_prep_ton,
		0 AS inventario_prep_costo,
		0 AS inventario_plan_ton,
		0 AS inventario_plan_costo
	FROM CleanAcumulatedInventories T1
	LEFT JOIN calendarCatalogU T2 ON T2.fecha = T1.fecha_descarga
	LEFT JOIN productsCatalogU T3 ON T3.material_SAP = T1.material
	GROUP BY T1.fecha_descarga, T1.sitio, T3.nombre, t1.tipo_de_inventario
),
/*
    - Obtiene los valores mínimo y máximo de los escenarios incluidos en CleanStoragePlan.
    - Estos valores se usan para identificar el escenario de "preparación" (mínimo) y el escenario "planeado" (máximo).
*/
Scenarios AS (
	SELECT
		MIN(scenario_ID) AS scenario_minimo,
		MAX(scenario_ID) AS scenario_maximo
	FROM CleanStoragePlan
),
/*
    - Calcula inventarios "preparados" y "planeados" en toneladas y costo.
    - Une los planes con el calendario y catálogo de productos.
    - Multiplica el inventario por el peso unitario (para expresar en toneladas).
    - Usa los escenarios mínimo y máximo para distinguir entre "prep" y "plan".
*/
ProcessStoragePlan AS (
	SELECT
		T2.fecha,
		MAX(T2.id_periodo_anio_semana) AS id_periodo_anio_semana,
		MAX(T2.periodo_anio_semana) AS periodo_anio_semana,
		MAX(T2.id_periodo_anio_mes) AS id_periodo_anio_mes,
		MAX(T1.period_name) AS periodo_anio_mes,
		T1.site_name AS sitio,
		T1.product_name AS producto,
		0 AS inventario_real_ton,
		0 AS inventario_real_costo,
		SUM(
			CASE 
				WHEN T1.scenario_ID = T4.scenario_minimo 
					THEN T1.total_ending_inventory
					ELSE 0
				END
		
		 ) * MAX(T3.peso_unitario_ton) AS inventario_prep_ton,

		 SUM(
			CASE 
				WHEN T1.scenario_ID = T4.scenario_minimo 
					THEN T1.total_ending_inv_holding_cost
					ELSE 0
				END
		
		 ) AS inventario_prep_costo,
		SUM(
				CASE 
					WHEN T1.scenario_ID = T4.scenario_maximo 
						THEN T1.total_ending_inventory
						ELSE 0
					END
		
			 ) * MAX(T3.peso_unitario_ton) AS inventario_plan_ton,
		SUM(
				CASE 
					WHEN T1.scenario_ID = T4.scenario_maximo 
						THEN T1.total_ending_inv_holding_cost
						ELSE 0
					END
		
			 ) AS inventario_plan_costo
	FROM CleanStoragePlan T1
	LEFT JOIN calendarCatalogU T2 ON T2.periodo_anio_mes = T1.period_name
	LEFT JOIN productsCatalogU T3 ON T3.nombre = T1.product_name
	CROSS JOIN Scenarios T4
	GROUP BY T2.fecha, T1.site_name,T1.product_name
)
-- Une (UNION ALL) los inventarios reales con los inventarios planeados/preparados en una sola vista consolidada.
SELECT * FROM ProsecedAcumulatedInventories T1
UNION ALL
SELECT * FROM ProcessStoragePlan T2

;
GO

--	**********	Vistas para el indicador GDI	**********
/*
	Vista dbo.processInvoicedExpenses
	- Esta vista procesa la información de gastos facturados (invoicedExpenses) para clasificar las cuentas de mayor, identificar el tipo de transporte y proveedor,
		calcular el peso en toneladas y convertir los montos a MXN con base en la tabla de conversión de moneda (currencyConversion).
	-Sirve como base para el cálculo de indicadores de gastos de transporte, almacenaje y maniobras en moneda nacional.
*/
CREATE OR ALTER VIEW dbo.processInvoicedExpenses
AS 
	WITH GrupoCuentaMayor AS(
		SELECT  
			T1.id_hoja_de_entrada,
			T1.usuario_gasto,
			T1.fecha_hoja_de_entrada,
			T1.texto_breve,
			T1.monto,
			T1.cantidad,
			T1.um_cantidad,
			T1.costo_por_peso,
			T1.cantidad_solicitada,
			T1.um_medida,
			T1.valor_total,
			T1.peso,
			T1.um_peso,
			T1.moneda,
			T1.usuario_pedido,
			T1.cl_documento_compras,
			T1.pedido,
			T1.posicion,
			T1.fecha_pedido,
			T1.grupo_de_compras,
			T1.id_proveedor,
			T1.descripcion_proveedor,
			T1.indicador_de_borrado,
			T1.centro,
			T1.centro_gestor,
			T1.centro_de_costos,
			T1.almacen,
			T1.denominacion_almacen,
			T1.pospre,
			T1.cuenta_mayor,
			T1.descripcion_cuenta_mayor,
			T1.referencia,
			T1.n_de_transporte,
			CASE	-- Se determina el grupo de cuenta mayor con base en los códigos contables
				WHEN T1.cuenta_mayor IN (6010180005, 6010180011, 6010180012, 6010180017, 6010180009) AND (T1.referencia IS NULL OR T1.referencia = '') THEN 'COMPLEMENTO'
				WHEN T1.cuenta_mayor IN (6010180005, 6010180011, 6010180012, 6010180017) THEN 'FLETES'
				WHEN T1.cuenta_mayor = 6010180009 AND T1.descripcion_proveedor <> 'ARGO ALMACENADORA SA DE CV' THEN 'FLETES'
				WHEN T1.cuenta_mayor = 6010180009 AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'MANIOBRAS'
				WHEN T1.cuenta_mayor IN (6010290003, 6010180008) THEN 'MANIOBRAS'
				WHEN T1.cuenta_mayor IN (6010180007, 6010290001) THEN 'ALMACENAJE'
				ELSE 'OTROS'
			END AS grupo_cuenta_mayor
		FROM invoicedExpenses T1
	),
InvoicedTransportation AS	-- Identificación del nombre corto y tipo de transporte de cada proveedor
	(SELECT 
		T1.*, 
		CASE	-- Se normaliza el nombre del proveedor según reglas predefinidas
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ALEJANDRO PIMENTEL' THEN 'PIMENTEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO EXPRESS ARRO S. DE R.L. DE C.V' THEN 'ESPRESS ARRO'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO LINEAS SAN ANTONIO SA DE CV' THEN 'ALSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO TRANSPORTES AZTECA PLUS SA DE' THEN 'AZTECA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ILHUILCAMINA SA DE' THEN 'ILHUILCAMINA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ZONTE SA DE CV' THEN 'ZONTE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'CORRECAMINOS TUCAN S.A. DE C.V.' THEN 'CORRECAMINOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'EDGAR RENTERIA' THEN 'RENTERIA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROCARRIL MEXICANO S.A. DE C.V.' THEN 'FERROMEX'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROSUR SA DE CV' THEN 'FERROSUR'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES TAPATIOS SA DE CV' THEN 'TAPATIOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES UNIFICADOS Y LOGISTICA ESPEC' THEN 'FULE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'HH EXPRESS S. DE R.L. DE C.V.' THEN 'HH EXPRESS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE AUTOTRANSPORTES DE C' THEN 'IACSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE SERVICIOS DE TRANSPO' THEN 'IST'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JESUS FRANCISCO SANCHEZ' THEN 'JESUS SANCHEZ'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JOSE JAIME SARABIA' THEN 'SARABIA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LOGISTICA Y SERVICIOS MULTIMODALES' THEN 'MULTIMODALES'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS HORACIO RANGEL' THEN 'HORACIO RANGEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS MARIO CAVAZOS' THEN 'CAVAZOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS SALVADOR RUEDA' THEN 'SALVADOR RUEDA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'MAEDA LOGISTICS SA DE CV' THEN 'MAEDA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NARCEA ENLACES LOGISTICOS' THEN 'NARCEA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NOE PALOS' THEN 'NOE PALOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'OSCAR PLATA' THEN 'OSCAR PLATA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PAPERBOARD PRODUCTS DE MEXICO SA DE' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PORTECALESA' THEN 'PORTECALESA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'RAEL LOGISTICA Y TRANSPORTACIONES S' THEN 'RAEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'SERVICIOS DE INTEGRACION PARA PRODU' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TODO MEXICO POR TIERRA S.A.P.I. DE' THEN 'TMT'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TORRES TRANSPORTES TERRESTRES SA DE' THEN 'TORRES'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANS LOGISTICOS TARCA S. DE R.L. D' THEN 'TLT'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES ESPECIALIZADOS' THEN 'ESPECIALIZADOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES INDUSTRIALES UNIDOS SA' THEN 'TIUSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES KUGAR DEL PAPALOAPAN' THEN 'KUGAR'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES LAURITA SA DE CV' THEN 'LAURITA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES NARCEA SA DE CV' THEN 'NARCEA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES TYSA SA DE CV' THEN 'TYSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES URGENTES NUEVO LEON SA' THEN 'URGENTES NUEVO'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES WONG DE LA TORRE SA' THEN 'WONG'
			END AS nombre_proveedor,
			CASE	-- Se determina el modo de transporte: FFCC, TRAILER o BODEGA según el proveedor
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ALEJANDRO PIMENTEL' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO EXPRESS ARRO S. DE R.L. DE C.V' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO LINEAS SAN ANTONIO SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO TRANSPORTES AZTECA PLUS SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ILHUILCAMINA SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ZONTE SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'CORRECAMINOS TUCAN S.A. DE C.V.' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'EDGAR RENTERIA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROCARRIL MEXICANO S.A. DE C.V.' THEN 'FFCC'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROSUR SA DE CV' THEN 'FFCC'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES TAPATIOS SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES UNIFICADOS Y LOGISTICA ESPEC' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'HH EXPRESS S. DE R.L. DE C.V.' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE AUTOTRANSPORTES DE C' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE SERVICIOS DE TRANSPO' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JESUS FRANCISCO SANCHEZ' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JOSE JAIME SARABIA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LOGISTICA Y SERVICIOS MULTIMODALES' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS HORACIO RANGEL' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS MARIO CAVAZOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS SALVADOR RUEDA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'MAEDA LOGISTICS SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NARCEA ENLACES LOGISTICOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NOE PALOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'OSCAR PLATA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PAPERBOARD PRODUCTS DE MEXICO SA DE' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PORTECALESA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'RAEL LOGISTICA Y TRANSPORTACIONES S' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'SERVICIOS DE INTEGRACION PARA PRODU' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TODO MEXICO POR TIERRA S.A.P.I. DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TORRES TRANSPORTES TERRESTRES SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANS LOGISTICOS TARCA S. DE R.L. D' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES ESPECIALIZADOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES INDUSTRIALES UNIDOS SA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES KUGAR DEL PAPALOAPAN' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES LAURITA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES NARCEA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES TYSA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES URGENTES NUEVO LEON SA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES WONG DE LA TORRE SA' THEN 'TRAILER'
			END AS modo_transporte,
			-- Se genera el periodo (ejemplo: 2024_MAY) y el ID de periodo (yyyymm)
			CONCAT(YEAR(T1.fecha_hoja_de_entrada),'_', LEFT(UPPER(DATENAME(MONTH,T1.fecha_hoja_de_entrada)),3)) AS periodo,
			FORMAT(T1.fecha_hoja_de_entrada,'yyyyMM') AS id_periodo
	from GrupoCuentaMayor T1)
	-- Cálculo del peso en toneladas y costo en MXN
	SELECT
		T1.fecha_hoja_de_entrada,
		T1.referencia,
		T1.nombre_proveedor,
		T1.periodo,
		T1.id_periodo,
		CASE	-- Conversión de peso a toneladas si aplica
			WHEN T1.um_peso = 'KG' AND T1.modo_transporte IN ('FFCC', 'TRAILER') THEN CAST(ROUND((T1.peso/1000),2) AS DECIMAL(18,2))
			WHEN T1.um_peso = 'TON' AND T1.modo_transporte IN ('FFCC', 'TRAILER') THEN CAST(ROUND(T1.peso,2) AS DECIMAL(18,2))
			ELSE CAST(1 AS DECIMAL(18,2))
		END AS peso_ton,
		T1.moneda,
		t1.valor_total,
		CASE -- Conversión de moneda a MXN usando la tabla currencyConversion
			WHEN T1.moneda = 'USD' THEN T1.valor_total * T2.dolar 
			WHEN T1.moneda = 'MXN' THEN T1.valor_total
			ELSE 0.0
			END AS costoMXN 
	FROM InvoicedTransportation T1
	LEFT JOIN currencyConversion T2 ON T2.fecha = T1.fecha_hoja_de_entrada
	
;
GO

/*
	Vista dbo.vw_invoicedExpensesIndicator
	- Esta vista consolida la información de gastos facturados y la cruza con los movimientos reales de transporte (vw_movementsReferences) 
		para generar indicadores comparativos entre lo facturado y lo entregado.
	- Calcula indicadores de eficiencia y desempeño logístico:
	- Compara peso facturado vs peso entregado.
	- Identifica diferencias por proveedor, periodo, origen y destino.
	- Integra los costos facturados en MXN.
*/
CREATE OR ALTER VIEW dbo.vw_invoicedExpensesIndicator
AS 
	-- Clasificación de cuentas contables igual que en la vista base
	WITH GrupoCuentaMayor AS(
		SELECT  
			T1.id_hoja_de_entrada,
			T1.usuario_gasto,
			T1.fecha_hoja_de_entrada,
			T1.texto_breve,
			T1.monto,
			T1.cantidad,
			T1.um_cantidad,
			T1.costo_por_peso,
			T1.cantidad_solicitada,
			T1.um_medida,
			T1.valor_total,
			T1.peso,
			T1.um_peso,
			T1.moneda,
			T1.usuario_pedido,
			T1.cl_documento_compras,
			T1.pedido,
			T1.posicion,
			T1.fecha_pedido,
			T1.grupo_de_compras,
			T1.id_proveedor,
			T1.descripcion_proveedor,
			T1.indicador_de_borrado,
			T1.centro,
			T1.centro_gestor,
			T1.centro_de_costos,
			T1.almacen,
			T1.denominacion_almacen,
			T1.pospre,
			T1.cuenta_mayor,
			T1.descripcion_cuenta_mayor,
			T1.referencia,
			T1.n_de_transporte,
			CASE
				WHEN T1.cuenta_mayor IN (6010180005, 6010180011, 6010180012, 6010180017, 6010180009) AND (T1.referencia IS NULL OR T1.referencia = '') THEN 'COMPLEMENTO'
				WHEN T1.cuenta_mayor IN (6010180005, 6010180011, 6010180012, 6010180017) THEN 'FLETES'
				WHEN T1.cuenta_mayor = 6010180009 AND T1.descripcion_proveedor <> 'ARGO ALMACENADORA SA DE CV' THEN 'FLETES'
				WHEN T1.cuenta_mayor = 6010180009 AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'MANIOBRAS'
				WHEN T1.cuenta_mayor IN (6010290003, 6010180008) THEN 'MANIOBRAS'
				WHEN T1.cuenta_mayor IN (6010180007, 6010290001) THEN 'ALMACENAJE'
				ELSE 'OTROS'
			END AS grupo_cuenta_mayor
		FROM invoicedExpenses T1
	),
-- Identificación del proveedor y modo de transporte (igual que la vista anterior)
InvoicedTransportation AS
	(SELECT 
		T1.*, 
		CASE
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ALEJANDRO PIMENTEL' THEN 'PIMENTEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO EXPRESS ARRO S. DE R.L. DE C.V' THEN 'ESPRESS ARRO'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO LINEAS SAN ANTONIO SA DE CV' THEN 'ALSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO TRANSPORTES AZTECA PLUS SA DE' THEN 'AZTECA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ILHUILCAMINA SA DE' THEN 'ILHUILCAMINA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ZONTE SA DE CV' THEN 'ZONTE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'CORRECAMINOS TUCAN S.A. DE C.V.' THEN 'CORRECAMINOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'EDGAR RENTERIA' THEN 'RENTERIA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROCARRIL MEXICANO S.A. DE C.V.' THEN 'FERROMEX'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROSUR SA DE CV' THEN 'FERROSUR'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES TAPATIOS SA DE CV' THEN 'TAPATIOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES UNIFICADOS Y LOGISTICA ESPEC' THEN 'FULE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'HH EXPRESS S. DE R.L. DE C.V.' THEN 'HH EXPRESS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE AUTOTRANSPORTES DE C' THEN 'IACSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE SERVICIOS DE TRANSPO' THEN 'IST'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JESUS FRANCISCO SANCHEZ' THEN 'JESUS SANCHEZ'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JOSE JAIME SARABIA' THEN 'SARABIA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LOGISTICA Y SERVICIOS MULTIMODALES' THEN 'MULTIMODALES'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS HORACIO RANGEL' THEN 'HORACIO RANGEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS MARIO CAVAZOS' THEN 'CAVAZOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS SALVADOR RUEDA' THEN 'SALVADOR RUEDA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'MAEDA LOGISTICS SA DE CV' THEN 'MAEDA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NARCEA ENLACES LOGISTICOS' THEN 'NARCEA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NOE PALOS' THEN 'NOE PALOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'OSCAR PLATA' THEN 'OSCAR PLATA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PAPERBOARD PRODUCTS DE MEXICO SA DE' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PORTECALESA' THEN 'PORTECALESA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'RAEL LOGISTICA Y TRANSPORTACIONES S' THEN 'RAEL'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'SERVICIOS DE INTEGRACION PARA PRODU' THEN 'B. PARAJE'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TODO MEXICO POR TIERRA S.A.P.I. DE' THEN 'TMT'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TORRES TRANSPORTES TERRESTRES SA DE' THEN 'TORRES'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANS LOGISTICOS TARCA S. DE R.L. D' THEN 'TLT'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES ESPECIALIZADOS' THEN 'ESPECIALIZADOS'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES INDUSTRIALES UNIDOS SA' THEN 'TIUSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES KUGAR DEL PAPALOAPAN' THEN 'KUGAR'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES LAURITA SA DE CV' THEN 'LAURITA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES NARCEA SA DE CV' THEN 'NARCEA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES TYSA SA DE CV' THEN 'TYSA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES URGENTES NUEVO LEON SA' THEN 'URGENTES NUEVO'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES WONG DE LA TORRE SA' THEN 'WONG'
			END AS nombre_proveedor,
			CASE
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ALEJANDRO PIMENTEL' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'ARGO ALMACENADORA SA DE CV' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO EXPRESS ARRO S. DE R.L. DE C.V' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO LINEAS SAN ANTONIO SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTO TRANSPORTES AZTECA PLUS SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ILHUILCAMINA SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'AUTOTRANSPORTES ZONTE SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'CORRECAMINOS TUCAN S.A. DE C.V.' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'EDGAR RENTERIA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROCARRIL MEXICANO S.A. DE C.V.' THEN 'FFCC'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FERROSUR SA DE CV' THEN 'FFCC'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES TAPATIOS SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'FLETES UNIFICADOS Y LOGISTICA ESPEC' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'HH EXPRESS S. DE R.L. DE C.V.' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE AUTOTRANSPORTES DE C' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'INTEGRADORA DE SERVICIOS DE TRANSPO' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JESUS FRANCISCO SANCHEZ' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'JOSE JAIME SARABIA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LOGISTICA Y SERVICIOS MULTIMODALES' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS HORACIO RANGEL' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS MARIO CAVAZOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'LUIS SALVADOR RUEDA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'MAEDA LOGISTICS SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NARCEA ENLACES LOGISTICOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'NOE PALOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'OSCAR PLATA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PAPERBOARD PRODUCTS DE MEXICO SA DE' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'PORTECALESA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'RAEL LOGISTICA Y TRANSPORTACIONES S' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'SERVICIOS DE INTEGRACION PARA PRODU' THEN 'BODEGA'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TODO MEXICO POR TIERRA S.A.P.I. DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TORRES TRANSPORTES TERRESTRES SA DE' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANS LOGISTICOS TARCA S. DE R.L. D' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES ESPECIALIZADOS' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES INDUSTRIALES UNIDOS SA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES KUGAR DEL PAPALOAPAN' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES LAURITA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES NARCEA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES TYSA SA DE CV' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES URGENTES NUEVO LEON SA' THEN 'TRAILER'
				WHEN T1.grupo_cuenta_mayor IN ('FLETES', 'FLETES P') AND T1.descripcion_proveedor = 'TRANSPORTES WONG DE LA TORRE SA' THEN 'TRAILER'
			END AS modo_transporte,
			CONCAT(YEAR(T1.fecha_hoja_de_entrada),'_', UPPER(LEFT(DATENAME(MONTH,T1.fecha_hoja_de_entrada),3))) AS periodo,
			CONVERT(CHAR(6), T1.fecha_hoja_de_entrada, 112) AS id_periodo
	from GrupoCuentaMayor T1),
-- Procesamiento de los gastos facturados con conversión de unidades y monedañ
InvoicedExpensesProcessing AS (
	SELECT
		T1.fecha_hoja_de_entrada,
		T1.referencia,
		T1.nombre_proveedor,
		T1.periodo,
		T1.id_periodo,
		CASE
			WHEN T1.um_peso = 'KG' AND T1.modo_transporte IN ('FFCC', 'TRAILER') THEN CAST(ROUND((T1.peso/1000),2) AS DECIMAL(18,2))
			WHEN T1.um_peso = 'TON' AND T1.modo_transporte IN ('FFCC', 'TRAILER') THEN CAST(ROUND(T1.peso,2) AS DECIMAL(18,2))
			ELSE CAST(1 AS DECIMAL(18,2))
		END AS peso_ton,
		T1.moneda,
		t1.valor_total,
		CASE 
			WHEN T1.moneda = 'USD' THEN T1.valor_total * T2.dolar 
			WHEN T1.moneda = 'MXN' THEN T1.valor_total
			ELSE 0.0
			END AS costoMXN 
	FROM InvoicedTransportation T1
	LEFT JOIN currencyConversion T2 ON T2.fecha = T1.fecha_hoja_de_entrada
	)
-- Procesamiento de los gastos facturados con conversión de unidades y moneda
SELECT
	T1.referencia,
	MAX(t1.fecha_hoja_de_entrada) AS fecha_factura,
	MAX(T2.fecha) AS fecha_de_carga,
	MAX(T3.nombre) AS origen,
	MAX(T4.nombre) AS destino,
	MAX(T5.nombre) AS producto,
	MAX(T1.nombre_proveedor) AS nombre_proveedor,
	MAX(T6.periodo_anio_mes) AS periodo,
	MAX(T6.id_periodo_anio_mes) AS id_periodo,
	MAX(T6.periodo_anio_semana) AS periodo_anio_semana,
	MAX(T6.id_periodo_anio_semana) AS id_periodo_anio_semana,
	SUM(T2.toneladas) AS peso_entregado,
	SUM(T1.peso_ton) AS peso_facturado,
	SUM(t1.costoMXN) AS gasto_factura
FROM InvoicedExpensesProcessing T1
LEFT JOIN vw_movementsReferences T2 ON T2.referencia = T1.referencia
LEFT JOIN originsCatalogU T3 ON T3.id_originsCatalogU = T2.id_originsCatalogU
LEFT JOIN destinationsCatalogU T4 ON T4.id_destinationsCatalogU = T2.id_destinationsCatalogU
LEFT JOIN productsCatalogU T5 ON T5.id_productsCatalogU = T2.id_productsCatalogU
LEFT JOIN calendarCatalogU T6 ON T6.id_calendarCatalogU = T2.id_calendarCatalogU
GROUP BY T1.referencia
;
GO

--	**********	Vistas para el indicador plan de distribución	**********
/*
    - Consolidar la información de escenarios provenientes de las tablas customersFlow y warehousesFlow dentro de un rango específico de escenarios (19 al 39).ñ
    - Unifica en una sola vista los datos de flujo de clientes y de almacenes.
    - Estandariza las columnas para permitir análisis posteriores en un formato común.
    - Los campos 'flow_weight_coupa' provienen de los datos de origen (Coupa).
    - Se inicializa 'flow_weight_movements' en 0, ya que se incorporará desde otra fuente.
    - Los costos de política de transporte y almacenaje se mantienen según el flujo original.
*/
CREATE OR ALTER VIEW dbo.vw_EscenariosConsolidados
AS
	select 
		scenario_id,
		scenario,
		source_name,
		customer_name AS destination_name,
		product_name,
		mode,
		departing_period_name,
		flow_weight AS flow_weight_coupa,
		0.0 AS flow_weight_movements,
		transportation_policy_cost,
		outbound_warehousing_policy_cost,
		0.0 AS inbound_warehousing_policy_cost
	from dbo.customersFlow
	WHERE scenario_id BETWEEN 19 AND 39

	UNION ALL

	select 
		scenario_id,
		scenario,
		source_name,
		destination_name,
		product_name,
		mode,
		departing_period_name,
		flow_weight AS  flow_weight_coupa,
		0.0 AS flow_weight_movements,
		transportation_policy_cost,
		outbound_warehousing_policy_cost,
		inbound_warehousing_policy_cost
		from dbo.warehousesFlow
	WHERE scenario_id BETWEEN 19 AND 39;
GO

/*
    - Generar un conjunto consolidado de datos de planificación de distribución, combinando información de escenarios (Coupa) con movimientos reales o simulados.
*/
CREATE OR ALTER VIEW dbo.vw_distributionPlanIndicator
AS
	-- Determina el rango de escenarios mínimo y máximo disponibles en la vista vw_EscenariosConsolidados.
WITH ScenariosValidos AS (
    select 
        MIN(scenario_id) AS scenario_inicial,
        MAX(scenario_id) AS scenario_final
    from dbo.vw_EscenariosConsolidados
),
	-- Convierte el rango de escenarios (inicial y final) en un conjunto de filas para poder cruzarlos con los datos consolidados.
ScenariosUtilizados AS (
    select tipo_scenario, scenario_id 
    from ScenariosValidos
    UNPIVOT (
        scenario_id for tipo_scenario in (scenario_inicial, scenario_final)
    ) AS upvt
),
	-- Obtiene los nombres de los escenarios correspondientes a los IDs identificados en el rango anterior.
Scenarios AS (
SELECT T1.scenario_id, max(ISNULL(T2.scenario,'Prueba')) as scenario
FROM ScenariosUtilizados T1
LEFT JOIN vw_EscenariosConsolidados T2 
    ON T2.scenario_id = T1.scenario_id
group by T1.scenario_id
),
/*
    - Construye una tabla con información de movimientos logísticos reales (origen, destino, producto, modo, periodo, peso).
    - Los datos se obtienen desde vw_movementsReferences y catálogos de referencia.
    - Calcula el peso total de los movimientos (flow_weight).
*/
Movements AS (
    SELECT 
        T1.origen AS source_name,
        MAX(T3.nombre) AS destination_name,
        MAX(t4.nombre) AS product_name,
        MAX(T1.modo) AS mode,
        MAX(t2.periodo_anio_mes) AS departing_period_name,
        SUM(T1.toneladas) AS flow_weight,
        0.0 AS transportation_policy_cost,
        0.0 AS outbound_warehousing_policy_cost,
        0.0 AS inbound_warehousing_policy_cost
    FROM vw_movementsReferences T1
    LEFT JOIN dbo.calendarCatalogU T2 
        ON T2.id_calendarCatalogU = T1.id_calendarCatalogU
    LEFT JOIN dbo.destinationsCatalogU T3 
        ON T3.id_destinationsCatalogU = T1.id_destinationsCatalogU
    LEFT JOIN dbo.productsCatalogU T4 
        ON T4.id_productsCatalogU = T1.id_productsCatalogU
    GROUP BY T2.id_periodo_anio_mes, T3.nombre_corto, T4.id_producto, T1.origen
),
/*
    - Combina cada escenario con todos los movimientos para generar 
        combinaciones completas (CROSS JOIN).
    - Se asignan los pesos de movimientos a ‘flow_weight_movements’.
*/
ScenariosMovements AS (
    SELECT 
        T1.scenario_id, 
        T1.scenario, 
        T2.source_name, 
        T2.destination_name, 
        T2.product_name, 
        T2.mode, 
        T2.departing_period_name, 
        0.0 as flow_weight_coupa, 
        T2.flow_weight as flow_weight_movements, 
        0.0 as transportation_policy_cost, 
        0.0 AS outbound_warehousing_policy_cost, 
        0.0 AS inbound_warehousing_policy_cost
    FROM Scenarios T1 CROSS JOIN Movements T2
)
/*
    - Se unen los resultados de ScenariosMovements con los datos de vw_EscenariosConsolidados (mediante UNION ALL).
    - El resultado integra tanto la información Coupa como los movimientos, facilitando comparaciones, validaciones y cálculos de indicadores de distribución.
*/
SELECT * FROM ScenariosMovements

UNION ALL

SELECT * FROM vw_EscenariosConsolidados
;
GO