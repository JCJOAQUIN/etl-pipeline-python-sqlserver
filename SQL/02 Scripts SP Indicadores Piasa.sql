/*
======================================================================================================================
Script general de creación de Procedimientos almacenados

======================================================================================================================

Elaborado por: JOSE CARLOS JOAQUIN VAZQUEZ - TESIS IT & AUTOMATION
Fecha: 31/10/2025

Modificado por: 
Fecha: 
Motivo: 
======================================================================================================================
*/

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_calendarCatalogU
/*
    Inserta o actualiza registros en el catálogo de calendario (calendarCatalogU)
    a partir de los datos enviados mediante un tipo de tabla (TVP).
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Si la combinación de fecha, id_periodo_anio_mes, periodo_anio_mes, id_periodo_anio_semana y periodo_anio_semana no existe, inserta un nuevo registro.
    - Si ya existe, actualiza los campos restantes.
    - Maneja errores mediante TRY...CATCH y lanza un mensaje personalizado.
*/
    @tvp calendarCatalogUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

    MERGE dbo.calendarCatalogU AS tgt
    USING (SELECT fecha, id_periodo_anio_mes, periodo_anio_mes, id_periodo_anio_semana, periodo_anio_semana, dias_por_mes, dias_por_semana, zafra, id_zafra
    FROM @tvp) AS src
        ON tgt.fecha = src.fecha
        AND tgt.id_periodo_anio_mes = src.id_periodo_anio_mes
        AND tgt.periodo_anio_mes = src.periodo_anio_mes
        AND tgt.id_periodo_anio_semana = src.id_periodo_anio_semana
        AND tgt.periodo_anio_semana = src.periodo_anio_semana
            
        
    WHEN NOT MATCHED THEN
        INSERT (fecha ,id_periodo_anio_mes ,periodo_anio_mes ,id_periodo_anio_semana ,periodo_anio_semana ,dias_por_mes ,dias_por_semana, zafra, id_zafra)
        VALUES (src.fecha, src.id_periodo_anio_mes, src.periodo_anio_mes, src.id_periodo_anio_semana, src.periodo_anio_semana, src.dias_por_mes, src.dias_por_semana, src.zafra,src.id_zafra)
        
    WHEN MATCHED THEN
        UPDATE SET
            tgt.dias_por_mes = src.dias_por_mes,
            tgt.dias_por_semana = src.dias_por_semana,
            tgt.zafra = src.zafra,
            tgt.id_zafra = src.id_zafra;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Catalogos (Calendario): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_destinationsCatalogU
/*
    Inserta o actualiza registros en el catálogo de destinos (destinationsCatalogU)
    usando datos enviados por un TVP.
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Si el destino no existe, lo inserta.
    - Si existe, actualiza los campos restantes.
    - Maneja errores mediante TRY...CATCH y lanza un mensaje personalizado.
*/
    @tvp destinationsCatalogUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

    MERGE dbo.destinationsCatalogU AS tgt
    USING @tvp AS src
        ON tgt.nombre = src.nombre
            AND tgt.nombre_corto = src.nombre_corto
            AND tgt.nombre_planta = src.nombre_planta
            AND tgt.nombre_PDP = src.nombre_PDP
            AND tgt.nombre_sap = src.nombre_sap
            AND tgt.nombre_ventas = src.nombre_ventas
        
    WHEN NOT MATCHED THEN
        INSERT (nombre, latitud, longitud, grupo_destino, estado, zona, nombre_corto, nombre_planta, id_grupo_destino, mercado, nombre_PDP, nombre_sap, nombre_ventas)
        VALUES (src.nombre, src.latitud, src.longitud, src.grupo_destino, src.estado, src.zona, src.nombre_corto, src.nombre_planta, src.id_grupo_destino, src.mercado, src.nombre_PDP, src.nombre_sap, src.nombre_ventas)
        
    WHEN MATCHED THEN
        UPDATE SET
            tgt.latitud = src.latitud,
            tgt.longitud = src.longitud,
            tgt.grupo_destino = src.grupo_destino,
            tgt.estado = src.estado,
            tgt.zona = src.zona,
            tgt.id_grupo_destino = src.id_grupo_destino,
            tgt.mercado = src.mercado;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Catalogos(Destinos): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_originsCatalogU
/*
    Inserta o actualiza registros en el catálogo de orígenes (originsCatalogU)
    usando datos enviados por un TVP.
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Inserta si el origen no existe, o actualiza su información si ya está registrado.
    - Maneja errores mediante TRY...CATCH y lanza un mensaje personalizado.
*/
    @tvp originsCatalogUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

    MERGE dbo.originsCatalogU AS tgt
    USING @tvp AS src
        ON tgt.nombre = src.nombre
            AND tgt.nombre_corto = src.nombre_corto
            AND tgt.nombre_planta = src.nombre_planta
            AND tgt.nombre_PDP = src.nombre_PDP
            AND tgt.nombre_sap = src.nombre_sap
        
    WHEN NOT MATCHED THEN
        INSERT (nombre, latitud, longitud, grupo_destino, estado, zona, nombre_corto, nombre_planta, nombre_PDP, nombre_sap)
        VALUES (src.nombre, src.latitud, src.longitud, src.grupo_destino, src.estado, src.zona, src.nombre_corto, src.nombre_planta, src.nombre_PDP, src.nombre_sap)
        
    WHEN MATCHED THEN
        UPDATE SET
            tgt.latitud = src.latitud,
            tgt.longitud = src.longitud,
            tgt.grupo_destino = src.grupo_destino,
            tgt.estado = src.estado,
            tgt.zona = src.zona;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Catalogos (Origenes): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_productsCatalogU
/*
    Inserta o actualiza registros en el catálogo de productos (productsCatalogU).
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Inserta nuevos productos o actualiza los datos existentes (peso, volumen, cantidad).
    - Utiliza una transacción explícita con control de errores para mantener consistencia.
*/
    @tvp productsCatalogUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;
            
            MERGE dbo.productsCatalogU AS tgt
            USING @tvp AS src
                ON tgt.nombre = src.nombre
                AND tgt.id_producto = src.id_producto
                AND tgt.grupo_producto = src.grupo_producto
                AND tgt.material_SAP = src.material_SAP
                AND tgt.material_plan_ventas = src.material_plan_ventas

            WHEN NOT MATCHED THEN
                INSERT (nombre, id_producto, grupo_producto, peso_unitario_ton, volumen_unitario_m3, cantidad_por_tonelada_pza_ton, material_SAP, material_plan_ventas)
                VALUES (src.nombre, src.id_producto, src.grupo_producto, src.peso_unitario_ton, src.volumen_unitario_m3, src.cantidad_por_tonelada_pza_ton, ISNULL(src.material_SAP,1), src.material_plan_ventas)
        
            WHEN MATCHED THEN
                UPDATE SET
                    tgt.peso_unitario_ton = src.peso_unitario_ton,
                    tgt.volumen_unitario_m3 = src.volumen_unitario_m3,
                    tgt.cantidad_por_tonelada_pza_ton = src.cantidad_por_tonelada_pza_ton;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Catalogos (Productos): %s', 16, 1, @ErrorMessage);

    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_carrierCatalogU
/*
    Inserta o actualiza registros en el catálogo de transportistas (carrierCatalogU).
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Compara por ID de transporte PDP y SAP.
    - Inserta nuevos registros o actualiza nombre y modo si ya existen.
    - Maneja errores mediante TRY...CATCH y lanza un mensaje personalizado.
*/
    @tvp carrierCatalogUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
  
        MERGE dbo.carrierCatalogU AS tgt
        USING @tvp AS src
            ON  tgt.id_transporte_PDP = src.id_transporte_PDP
            AND tgt.id_tranporte_SAP = src.id_tranporte_SAP
        
        WHEN NOT MATCHED THEN
            INSERT (nombre,modo,id_transporte_PDP,id_tranporte_SAP)
            VALUES (src.nombre, src.modo, src.id_transporte_PDP, src.id_tranporte_SAP)
        WHEN MATCHED THEN
            UPDATE SET
                tgt.nombre = src.nombre,
                tgt.modo = src.modo;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Catalogos (Transportistas): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_sapMovements
/*
    Inserta o actualiza movimientos SAP (tabla sapMovements) con base en un TVP.
    - Aplica un MERGE usando los campos clave de cada movimiento.
    - Previa a la fusión, agrupa los datos por referencia y calcula valores como:
        * cantidadalmacen (suma negativa)
        * tarifa (importe / por)
        * grupo_clase (clasificación del tipo de movimiento)
    - Inserta registros nuevos o actualiza los existentes con la información más reciente.
    - Maneja errores con TRY...CATCH.
*/
    @tvp sapMovementsTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

     MERGE dbo.sapMovements AS tgt
        USING 
        (SELECT  
                MAX(fe_contab) AS fe_contab,
                referencia, 
                MAX(ruta) AS ruta,
                MAX(ruta_descripcion) AS ruta_descripcion,
                MAX(entrega) AS entrega,
                MAX(transporte) AS transporte,
                MAX(material) AS material,
                MAX(talon) AS talon,
                MAX(general) AS general,
                MAX(licenc) AS licenc,
                MAX(marca) AS marca,
                MAX(operador) AS operador,
                MAX(placas) AS placas,
                MAX(sellos) AS sellos,
                MAX(zafra) AS zafra,
                MAX(signatur) AS signatur,
                MAX(centro) AS centro,
                MAX(almacen_numero) AS almacen_numero,
                MAX(almacen_desc) AS almacen_desc,
                SUM(cantidadalmacen) * -1 AS cantidadalmacen,
                MAX(cliente) AS cliente,
                MAX(cliente_direccion) AS cliente_direccion,
                MAX(destino) AS destino,
                MAX(entreganombre1) AS entreganombre1,
                MAX(entreganombre2) AS entreganombre2,
                MAX(entregacalle) AS entregacalle,
                MAX(entregacp) AS entregacp,
                MAX(entregapoblacion) AS entregapoblacion,
                MAX(destinatario) AS destinatario,
                MAX(lote) AS lote,
                MAX(idtransportista) AS idtransportista,
                MAX(transportista) AS transportista,
                MAX(facturaintercompania) AS facturaintercompania,
                MAX(pendfactintercomp) AS pendfactintercomp,
                MAX(orgventas) AS orgventas,
                MAX(planentregas) AS planentregas,
                MAX(TRY_CONVERT(INT, pedido)) AS pedido,
                MAX(clase) AS clase,
                MAX(importeml) AS importeml,
                CASE WHEN MAX(clase) = 'ZPEZ' THEN 'ZPEZ' ELSE 'OTRAS' END AS grupo_clase,
                RIGHT(MAX(lote), 5) AS anio_lote,
                MAX(canal) AS canal,
                MAX(motivo) AS motivo,
                MAX(desc_motivo) AS desc_motivo,
                MAX(importe) AS importe,
                MAX(unid) AS unid,
                MAX(mon) AS mon,
                MAX(por) AS por,
                MAX(um) AS um,
                CASE 
                    WHEN MAX(mon) = '' AND MAX(um) = '' THEN '' 
                    ELSE CONCAT(LTRIM(RTRIM(MAX(mon))), '/', MAX(um)) 
                END AS X,
                CASE 
                    WHEN MAX(importe) = 0.0 OR MAX(por) = 0 THEN 0.0 
                    ELSE MAX(importe) / MAX(por) 
                END AS tarifa
            FROM @tvp
            WHERE 
                fe_contab IS NOT NULL
                AND referencia IS NOT NULL
                AND ruta_descripcion IS NOT NULL
                AND material IS NOT NULL
                AND almacen_numero IS NOT NULL
                AND almacen_desc IS NOT NULL
                AND cantidadalmacen IS NOT NULL
                AND lote IS NOT NULL
                AND transportista IS NOT NULL
                AND clase IS NOT NULL
                AND material BETWEEN 56110016 AND 56110127
            GROUP BY referencia)
            AS src
            ON tgt.fe_contab = src.fe_contab
               AND tgt.referencia = src.referencia
               AND tgt.material = src.material
               AND tgt.centro = src.centro
               AND tgt.almacen_numero = src.almacen_numero
               AND tgt.cantidadalmacen = src.cantidadalmacen
               AND tgt.cliente = src.cliente
               AND tgt.destino = src.destino
               AND tgt.lote = src.lote
               AND tgt.idtransportista = src.idtransportista
               AND tgt.clase = src.clase
        
        WHEN NOT MATCHED THEN
            INSERT (fe_contab, referencia, ruta, ruta_descripcion, entrega, transporte, material, talon, general, licenc, marca, operador, 
                placas, sellos, zafra, signatur, centro, almacen_numero, almacen_desc, cantidadalmacen, cliente, cliente_direccion, destino, 
                entreganombre1, entreganombre2, entregacalle, entregacp, entregapoblacion, destinatario, lote, idtransportista, transportista, 
                facturaintercompania, pendfactintercomp, orgventas, planentregas, pedido, clase, importeml, grupo_clase, anio_lote, canal, motivo, 
                desc_motivo, importe, unid, mon, por, um, X, tarifa)
            VALUES (src.fe_contab, src.referencia, src.ruta, src.ruta_descripcion, src.entrega, src.transporte, src.material, src.talon, src.general, src.licenc, src.marca, src.operador, 
                src.placas, src.sellos, src.zafra, src.signatur, src.centro, src.almacen_numero, src.almacen_desc, src.cantidadalmacen, src.cliente, src.cliente_direccion, src.destino, 
                src.entreganombre1, src.entreganombre2, src.entregacalle, src.entregacp, src.entregapoblacion, src.destinatario, src.lote, src.idtransportista, src.transportista, 
                src.facturaintercompania, src.pendfactintercomp, src.orgventas, src.planentregas, src.pedido, src.clase, src.importeml, src.grupo_clase, src.anio_lote, src.canal, src.motivo, 
                src.desc_motivo, src.importe, src.unid, src.mon, src.por, src.um, src.X, src.tarifa)

        WHEN MATCHED THEN
            UPDATE SET
                tgt.ruta = src.ruta,
                tgt.ruta_descripcion = src.ruta_descripcion,
                tgt.entrega = src.entrega,
                tgt.transporte = src.transporte,
                tgt.talon = src.talon,
                tgt.general = src.general,
                tgt.licenc = src.licenc,
                tgt.marca = src.marca,
                tgt.operador = src.operador,
                tgt.placas = src.placas,
                tgt.sellos = src.sellos,
                tgt.zafra = src.zafra,
                tgt.signatur = src.signatur,
                tgt.almacen_desc = src.almacen_desc,
                tgt.facturaintercompania = src.facturaintercompania,
                tgt.pendfactintercomp = src.pendfactintercomp,
                tgt.orgventas = src.orgventas,
                tgt.planentregas = src.planentregas,
                tgt.pedido = src.pedido,
                tgt.importeml = src.importeml,
                tgt.cliente_direccion = src.cliente_direccion,
                tgt.entreganombre1 = src.entreganombre1,
                tgt.entreganombre2 = src.entreganombre2,
                tgt.entregacalle = src.entregacalle,
                tgt.entregacp = src.entregacp,
                tgt.entregapoblacion = src.entregapoblacion,
                tgt.destinatario = src.destinatario,
                tgt.transportista = src.transportista,
                tgt.grupo_clase = src.grupo_clase,
                tgt.anio_lote = src.anio_lote,
                tgt.canal = src.canal, 
                tgt.motivo = src.motivo, 
                tgt.desc_motivo = src.desc_motivo, 
                tgt.importe = src.importe, 
                tgt.unid = src.unid, 
                tgt.mon = src.mon, 
                tgt.por = src.por, 
                tgt.um = src.um, 
                tgt.X = src.X, 
                tgt.tarifa = src.tarifa;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar ZENTREGASCLIENTES: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_customersMovementsU
/*
    Inserta o actualiza movimientos entre clientes con base en un TVP.
    - Aplica un MERGE usando los campos clave de cada movimiento.
    - Inserta registros nuevos o actualiza los existentes con la información más reciente.
    - Maneja errores con TRY...CATCH.
*/
    @tvp customersMovementsUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

             MERGE dbo.customersMovementsU AS tgt
                USING (SELECT clave, estatus, destinationConfirm, statusFactura, statusConfirm, statusConfirmAlmacen, entrega, toneladas, claseentrega, solicitante, solicitante_desc, destino, nodestino, 
                        destinatario, destinatario_desc, numtransportista, transportista, centro, centrodestino, almacen, almacendestino, almacendestino_desc, almacen_origen, pto_recp_exp, orgventas, presentacion, 
                        lote, material, pedidotercero, ruta, sellos, operador, placas, talon, generales, TRY_CONVERT(DATETIME,fechaprogramada) AS fechaprogramada, TRY_CONVERT(DATETIME,fechaplanificada) AS fechaplanificada, TRY_CONVERT(DATETIME,fechacreacion) AS fechacreacion, TRY_CONVERT(DATETIME,fechaactualizacion) AS fechaactualizacion, TRY_CONVERT(DATETIME,fechadecarga) AS fechadecarga, transportistatmporiginal, 
                        transportistatmp, confirm, tipocliente, userUpdated, destino_corto, almacen_corto, almacendestino_corto, TRY_CONVERT(DATETIME,dtfechaprogramada) AS dtfechaprogramada, TRY_CONVERT(DATETIME,dtfechaplanificada) AS dtfechaplanificada, TRY_CONVERT(DATETIME,dtfechacreacion) AS dtfechacreacion,
                        TRY_CONVERT(DATETIME,dtfechaactualizacion)AS dtfechaactualizacion, TRY_CONVERT(DATETIME,dtfechadecarga) AS dtfechadecarga, TRY_CONVERT(DATETIME,dtfechaconfirm) AS dtfechaconfirm, orden_compra, TRY_CONVERT(DATETIME,dateCreated) AS dateCreated, TRY_CONVERT(DATETIME,dateUpdated)AS dateUpdated, valor, linea, hasFilesPiasa, fechaconfirm, TRY_CONVERT(DATETIME,dtfechaorigenentrada) AS dtfechaorigenentrada, TRY_CONVERT(DATETIME,dtfechaorigensalida) AS dtfechaorigensalida, fechaorigenentrada, fechaorigensalida, calidad_canalesno, 
                        calidad_canalessi, calidad_cubiertano, calidad_cubiertasi, TRY_CONVERT(DATETIME,calidad_dtfechachecklistprecargacalidad) AS calidad_dtfechachecklistprecargacalidad, calidad_fechachecklistprecargacalidad, calidad_filtracionno, calidad_filtracionsi, calidad_fugasno, 
                        calidad_fugassi, calidad_fumigacionno, calidad_fumigacionsi, calidad_limpiezano, calidad_limpiezasi, calidad_mohono, calidad_mohosi, calidad_numero_de_revisiones, calidad_objetossi, calidad_olorno, 
                        calidad_olorsi, calidad_plagano, calidad_plagasi, calidad_puertasno, calidad_puertassi, calidad_statuschecklistprecarga, calidad_tipotransporte, calidad_certificadofumigacion, calidad_objectosno, 
                        calidad_observaciones, TRY_CONVERT(DATETIME,bascula_dtfechaentrada) AS bascula_dtfechaentrada, TRY_CONVERT(DATETIME,bascula_dtfechasalida) AS bascula_dtfechasalida, bascula_fechaentrada, bascula_fechasalida, bascula_pesoentrada, bascula_pesoneto, bascula_pesosalida, bascula_ticket, almacenDeEntrada, 
                        calidad_revisor, almacenDeSalida, configReglas, logSendInventoryEntryToSAP, logSendInventoryExitToSAP, checklistPoscarga, foliosPWH, certificatesDates, correostatus, canalDeDistribucion, sector, 
                        dtfechadestinoentrada, dtfechadestinosalida, fechadestinoentrada, fechadestinosalida, entryInventory, hasEvidenceParcial, certificateStatus, dtfechaEnvioCalidad, fechaEnvioCalidad, statusLiberacion, 
                        statusSendInventoryEntryToSAP, dtfechaLiberacion, fechaLiberacion, fechaSubidaCT, numeconomico, usersResetLog, sacos, dtfechaEnvioMESAPWH, dtfechaPlanificadaMESAPWH, fechaDespachoMESAPWH, fechaEnvioMESAPWH, 
                        fechaFinCargaMESAPWH, fechaInicioCargaMESAPWH, fechaInicioTransporteMESAPWH, fechaPlanificadaMESAPWH, fechaRegistroMESAPWH, listaBodegasBancos, checklistposcarga_valido, dtfechaChecklistPoscarga, 
                        fechachecklistpostcarga, sellosPWH, dtfechaDespachoOPWH, dtfechaEnvioSAOPWH, dtfechaInicioCargaOPWH, dtfechaInicioTransporteOPWH, dtfechaPlanificadaOPWH, dtfechaRegistroOPWH, fechaDespachoOPWH, 
                        fechaEnvioSAOPWH, fechaInicioCargaOPWH, fechaInicioTransporteOPWH, fechaPlanificadaOPWH, fechaRegistroOPWH, dtfechaValidacionCalidad, fechaValidacionCalidad, statusSendInventoryExitToSAP, 
                        calidad_escalerano, calidad_escalerasi, calidad_materialajenono, calidad_materialajenosi, calidad_rejillaproteccionno, calidad_rejillaproteccionsi, calidad_tanqueno, calidad_tanquesi, calidad_taparegistrono, 
                        calidad_taparegistrosi, calidad_tractorlibreno, calidad_tractorlibresi, calidad_valvuladescargano, calidad_valvuladescargasi, docsFromPWH, dtfechaPoscargaOPWH, fechaPoscargaOPWH, listaBodegasBancosEntrada, 
                        packingType, checklistDescarga, entradaparcial, toneladasparciales, reasignacion, ManualRelease, idMR, dateMR, nameMR, roleMR, calidad_alergenosno, calidad_alergenossi, calidad_objetosno, idBanco, idBodega, 
                        nombreBanco, nombreBodega
                    FROM @tvp) AS src
                    ON tgt.clave = src.clave
        
                WHEN NOT MATCHED THEN
                    INSERT (clave, estatus, destinationConfirm, statusFactura, statusConfirm, statusConfirmAlmacen, entrega, toneladas, claseentrega, solicitante, solicitante_desc, destino, nodestino, destinatario, destinatario_desc, 
                    numtransportista, transportista, centro, centrodestino, almacen, almacendestino, almacendestino_desc, almacen_origen, pto_recp_exp, orgventas, presentacion, lote, material, pedidotercero, ruta, sellos, operador, placas, 
                    talon, generales, fechaprogramada, fechaplanificada, fechacreacion, fechaactualizacion, fechadecarga, transportistatmporiginal, transportistatmp, confirm, tipocliente, userUpdated, destino_corto, almacen_corto, almacendestino_corto, 
                    dtfechaprogramada, dtfechaplanificada, dtfechacreacion, dtfechaactualizacion, dtfechadecarga, dtfechaconfirm, ORDEN_COMPRA, dateCreated, dateUpdated, valor, linea, hasFilesPiasa, fechaconfirm, dtfechaorigenentrada, 
                    dtfechaorigensalida, fechaorigenentrada, fechaorigensalida, calidad_canalesno, calidad_canalessi, calidad_cubiertano, calidad_cubiertasi, calidad_dtfechachecklistprecargacalidad, calidad_fechachecklistprecargacalidad, 
                    calidad_filtracionno, calidad_filtracionsi, calidad_fugasno, calidad_fugassi, calidad_fumigacionno, calidad_fumigacionsi, calidad_limpiezano, calidad_limpiezasi, calidad_mohono, calidad_mohosi, calidad_numero_de_revisiones, 
                    calidad_objetossi, calidad_olorno, calidad_olorsi, calidad_plagano, calidad_plagasi, calidad_puertasno, calidad_puertassi, calidad_statuschecklistprecarga, calidad_tipotransporte, calidad_certificadofumigacion, calidad_objectosno, 
                    calidad_observaciones, bascula_dtfechaentrada, bascula_dtfechasalida, bascula_fechaentrada, bascula_fechasalida, bascula_pesoentrada, bascula_pesoneto, bascula_pesosalida, bascula_ticket, almacenDeEntrada, calidad_revisor, 
                    almacenDeSalida, configReglas, logSendInventoryEntryToSAP, logSendInventoryExitToSAP, checklistPoscarga, foliosPWH, certificatesDates, correostatus, canalDeDistribucion, sector, dtfechadestinoentrada, dtfechadestinosalida, 
                    fechadestinoentrada, fechadestinosalida, entryInventory, hasEvidenceParcial, certificateStatus, dtfechaEnvioCalidad, fechaEnvioCalidad, statusLiberacion, statusSendInventoryEntryToSAP, dtfechaLiberacion, fechaLiberacion, 
                    fechaSubidaCT, numeconomico, usersResetLog, sacos, dtfechaEnvioMESAPWH, dtfechaPlanificadaMESAPWH, fechaDespachoMESAPWH, fechaEnvioMESAPWH, fechaFinCargaMESAPWH, fechaInicioCargaMESAPWH, fechaInicioTransporteMESAPWH, 
                    fechaPlanificadaMESAPWH, fechaRegistroMESAPWH, listaBodegasBancos, checklistposcarga_valido, dtfechaChecklistPoscarga, fechachecklistpostcarga, sellosPWH, dtfechaDespachoOPWH, dtfechaEnvioSAOPWH, dtfechaInicioCargaOPWH, 
                    dtfechaInicioTransporteOPWH, dtfechaPlanificadaOPWH, dtfechaRegistroOPWH, fechaDespachoOPWH, fechaEnvioSAOPWH, fechaInicioCargaOPWH, fechaInicioTransporteOPWH, fechaPlanificadaOPWH, fechaRegistroOPWH, dtfechaValidacionCalidad, 
                    fechaValidacionCalidad, statusSendInventoryExitToSAP, calidad_escalerano, calidad_escalerasi, calidad_materialajenono, calidad_materialajenosi, calidad_rejillaproteccionno, calidad_rejillaproteccionsi, calidad_tanqueno, 
                    calidad_tanquesi, calidad_taparegistrono, calidad_taparegistrosi, calidad_tractorlibreno, calidad_tractorlibresi, calidad_valvuladescargano, calidad_valvuladescargasi, docsFromPWH, dtfechaPoscargaOPWH, fechaPoscargaOPWH, 
                    listaBodegasBancosEntrada, packingType, checklistDescarga, entradaparcial, toneladasparciales, reasignacion, ManualRelease, idMR, dateMR, nameMR, roleMR, calidad_alergenosno, calidad_alergenossi, calidad_objetosno, idBanco, 
                    idBodega, nombreBanco, nombreBodega
                    )
                    VALUES (src.clave, src.estatus, src.destinationConfirm, src.statusFactura, src.statusConfirm, src.statusConfirmAlmacen, src.entrega, src.toneladas, src.claseentrega, src.solicitante, src.solicitante_desc, 
                    src.destino, src.nodestino, src.destinatario, src.destinatario_desc, src.numtransportista, src.transportista, src.centro, src.centrodestino, src.almacen, src.almacendestino, src.almacendestino_desc, 
                    src.almacen_origen, src.pto_recp_exp, src.orgventas, src.presentacion, src.lote, src.material, src.pedidotercero, src.ruta, src.sellos, src.operador, src.placas, src.talon, src.generales, src.fechaprogramada, 
                    src.fechaplanificada, src.fechacreacion, src.fechaactualizacion, src.fechadecarga, src.transportistatmporiginal, src.transportistatmp, src.confirm, src.tipocliente, src.userUpdated, src.destino_corto, 
                    src.almacen_corto, src.almacendestino_corto, src.dtfechaprogramada, src.dtfechaplanificada, src.dtfechacreacion, src.dtfechaactualizacion, src.dtfechadecarga, src.dtfechaconfirm, src.ORDEN_COMPRA, src.dateCreated, 
                    src.dateUpdated, src.valor, src.linea, src.hasFilesPiasa, src.fechaconfirm, src.dtfechaorigenentrada, src.dtfechaorigensalida, src.fechaorigenentrada, src.fechaorigensalida, src.calidad_canalesno, 
                    src.calidad_canalessi, src.calidad_cubiertano, src.calidad_cubiertasi, src.calidad_dtfechachecklistprecargacalidad, src.calidad_fechachecklistprecargacalidad, src.calidad_filtracionno, src.calidad_filtracionsi, 
                    src.calidad_fugasno, src.calidad_fugassi, src.calidad_fumigacionno, src.calidad_fumigacionsi, src.calidad_limpiezano, src.calidad_limpiezasi, src.calidad_mohono, src.calidad_mohosi, src.calidad_numero_de_revisiones,
                    src.calidad_objetossi, src.calidad_olorno, src.calidad_olorsi, src.calidad_plagano, src.calidad_plagasi, src.calidad_puertasno, src.calidad_puertassi, src.calidad_statuschecklistprecarga, src.calidad_tipotransporte, 
                    src.calidad_certificadofumigacion, src.calidad_objectosno, src.calidad_observaciones, src.bascula_dtfechaentrada, src.bascula_dtfechasalida, src.bascula_fechaentrada, src.bascula_fechasalida, 
                    src.bascula_pesoentrada, src.bascula_pesoneto, src.bascula_pesosalida, src.bascula_ticket, src.almacenDeEntrada, src.calidad_revisor, src.almacenDeSalida, src.configReglas, src.logSendInventoryEntryToSAP, 
                    src.logSendInventoryExitToSAP, src.checklistPoscarga, src.foliosPWH, src.certificatesDates, src.correostatus, src.canalDeDistribucion, src.sector, src.dtfechadestinoentrada, src.dtfechadestinosalida, 
                    src.fechadestinoentrada, src.fechadestinosalida, src.entryInventory, src.hasEvidenceParcial, src.certificateStatus, src.dtfechaEnvioCalidad, src.fechaEnvioCalidad, src.statusLiberacion, 
                    src.statusSendInventoryEntryToSAP, src.dtfechaLiberacion, src.fechaLiberacion, src.fechaSubidaCT, src.numeconomico, src.usersResetLog, src.sacos, src.dtfechaEnvioMESAPWH, src.dtfechaPlanificadaMESAPWH, 
                    src.fechaDespachoMESAPWH, src.fechaEnvioMESAPWH, src.fechaFinCargaMESAPWH, src.fechaInicioCargaMESAPWH, src.fechaInicioTransporteMESAPWH, src.fechaPlanificadaMESAPWH, src.fechaRegistroMESAPWH, 
                    src.listaBodegasBancos, src.checklistposcarga_valido, src.dtfechaChecklistPoscarga, src.fechachecklistpostcarga, src.sellosPWH, src.dtfechaDespachoOPWH, src.dtfechaEnvioSAOPWH, src.dtfechaInicioCargaOPWH, 
                    src.dtfechaInicioTransporteOPWH, src.dtfechaPlanificadaOPWH, src.dtfechaRegistroOPWH, src.fechaDespachoOPWH, src.fechaEnvioSAOPWH, src.fechaInicioCargaOPWH, src.fechaInicioTransporteOPWH, src.fechaPlanificadaOPWH, 
                    src.fechaRegistroOPWH, src.dtfechaValidacionCalidad, src.fechaValidacionCalidad, src.statusSendInventoryExitToSAP, src.calidad_escalerano, src.calidad_escalerasi, src.calidad_materialajenono, 
                    src.calidad_materialajenosi, src.calidad_rejillaproteccionno, src.calidad_rejillaproteccionsi, src.calidad_tanqueno, src.calidad_tanquesi, src.calidad_taparegistrono, src.calidad_taparegistrosi, 
                    src.calidad_tractorlibreno, src.calidad_tractorlibresi, src.calidad_valvuladescargano, src.calidad_valvuladescargasi, src.docsFromPWH, src.dtfechaPoscargaOPWH, src.fechaPoscargaOPWH, src.listaBodegasBancosEntrada, 
                    src.packingType, src.checklistDescarga, src.entradaparcial, src.toneladasparciales, src.reasignacion, src.ManualRelease, src.idMR, src.dateMR, src.nameMR, src.roleMR, src.calidad_alergenosno, 
                    src.calidad_alergenossi, src.calidad_objetosno, src.idBanco, src.idBodega, src.nombreBanco, src.nombreBodega
                    )

                WHEN MATCHED THEN
                    UPDATE SET
                        tgt.estatus = src.estatus,
                        tgt.destinationConfirm = src.destinationConfirm,
                        tgt.statusFactura = src.statusFactura,
                        tgt.statusConfirm = src.statusConfirm,
                        tgt.statusConfirmAlmacen = src.statusConfirmAlmacen,
                        tgt.entrega = src.entrega,
                        tgt.toneladas = src.toneladas,
                        tgt.claseentrega = src.claseentrega,
                        tgt.solicitante = src.solicitante,
                        tgt.solicitante_desc = src.solicitante_desc,
                        tgt.destino = src.destino,
                        tgt.nodestino = src.nodestino,
                        tgt.destinatario = src.destinatario,
                        tgt.destinatario_desc = src.destinatario_desc,
                        tgt.numtransportista = src.numtransportista,
                        tgt.transportista = src.transportista,
                        tgt.centro = src.centro,
                        tgt.centrodestino = src.centrodestino,
                        tgt.almacen = src.almacen,
                        tgt.almacendestino = src.almacendestino,
                        tgt.almacendestino_desc = src.almacendestino_desc,
                        tgt.almacen_origen = src.almacen_origen,
                        tgt.pto_recp_exp = src.pto_recp_exp,
                        tgt.orgventas = src.orgventas,
                        tgt.presentacion = src.presentacion,
                        tgt.lote = src.lote,
                        tgt.material = src.material,
                        tgt.pedidotercero = src.pedidotercero,
                        tgt.ruta = src.ruta,
                        tgt.sellos = src.sellos,
                        tgt.operador = src.operador,
                        tgt.placas = src.placas,
                        tgt.talon = src.talon,
                        tgt.generales = src.generales,
                        tgt.fechaprogramada = src.fechaprogramada,
                        tgt.fechaplanificada = src.fechaplanificada,
                        tgt.fechacreacion = src.fechacreacion,
                        tgt.fechaactualizacion = src.fechaactualizacion,
                        tgt.fechadecarga = src.fechadecarga,
                        tgt.transportistatmporiginal = src.transportistatmporiginal,
                        tgt.transportistatmp = src.transportistatmp,
                        tgt.confirm = src.confirm,
                        tgt.tipocliente = src.tipocliente,
                        tgt.userUpdated = src.userUpdated,
                        tgt.destino_corto = src.destino_corto,
                        tgt.almacen_corto = src.almacen_corto,
                        tgt.almacendestino_corto = src.almacendestino_corto,
                        tgt.dtfechaprogramada = src.dtfechaprogramada,
                        tgt.dtfechaplanificada = src.dtfechaplanificada,
                        tgt.dtfechacreacion = src.dtfechacreacion,
                        tgt.dtfechaactualizacion = src.dtfechaactualizacion,
                        tgt.dtfechadecarga = src.dtfechadecarga,
                        tgt.dtfechaconfirm = src.dtfechaconfirm,
                        tgt.ORDEN_COMPRA = src.ORDEN_COMPRA,
                        tgt.dateCreated = src.dateCreated,
                        tgt.dateUpdated = src.dateUpdated,
                        tgt.valor = src.valor,
                        tgt.linea = src.linea,
                        tgt.hasFilesPiasa = src.hasFilesPiasa,
                        tgt.fechaconfirm = src.fechaconfirm,
                        tgt.dtfechaorigenentrada = src.dtfechaorigenentrada,
                        tgt.dtfechaorigensalida = src.dtfechaorigensalida,
                        tgt.fechaorigenentrada = src.fechaorigenentrada,
                        tgt.fechaorigensalida = src.fechaorigensalida,
                        tgt.calidad_canalesno = src.calidad_canalesno,
                        tgt.calidad_canalessi = src.calidad_canalessi,
                        tgt.calidad_cubiertano = src.calidad_cubiertano,
                        tgt.calidad_cubiertasi = src.calidad_cubiertasi,
                        tgt.calidad_dtfechachecklistprecargacalidad = src.calidad_dtfechachecklistprecargacalidad,
                        tgt.calidad_fechachecklistprecargacalidad = src.calidad_fechachecklistprecargacalidad,
                        tgt.calidad_filtracionno = src.calidad_filtracionno,
                        tgt.calidad_filtracionsi = src.calidad_filtracionsi,
                        tgt.calidad_fugasno = src.calidad_fugasno,
                        tgt.calidad_fugassi = src.calidad_fugassi,
                        tgt.calidad_fumigacionno = src.calidad_fumigacionno,
                        tgt.calidad_fumigacionsi = src.calidad_fumigacionsi,
                        tgt.calidad_limpiezano = src.calidad_limpiezano,
                        tgt.calidad_limpiezasi = src.calidad_limpiezasi,
                        tgt.calidad_mohono = src.calidad_mohono,
                        tgt.calidad_mohosi = src.calidad_mohosi,
                        tgt.calidad_numero_de_revisiones = src.calidad_numero_de_revisiones,
                        tgt.calidad_objetossi = src.calidad_objetossi,
                        tgt.calidad_olorno = src.calidad_olorno,
                        tgt.calidad_olorsi = src.calidad_olorsi,
                        tgt.calidad_plagano = src.calidad_plagano,
                        tgt.calidad_plagasi = src.calidad_plagasi,
                        tgt.calidad_puertasno = src.calidad_puertasno,
                        tgt.calidad_puertassi = src.calidad_puertassi,
                        tgt.calidad_statuschecklistprecarga = src.calidad_statuschecklistprecarga,
                        tgt.calidad_tipotransporte = src.calidad_tipotransporte,
                        tgt.calidad_certificadofumigacion = src.calidad_certificadofumigacion,
                        tgt.calidad_objectosno = src.calidad_objectosno,
                        tgt.calidad_observaciones = src.calidad_observaciones,
                        tgt.bascula_dtfechaentrada = src.bascula_dtfechaentrada,
                        tgt.bascula_dtfechasalida = src.bascula_dtfechasalida,
                        tgt.bascula_fechaentrada = src.bascula_fechaentrada,
                        tgt.bascula_fechasalida = src.bascula_fechasalida,
                        tgt.bascula_pesoentrada = src.bascula_pesoentrada,
                        tgt.bascula_pesoneto = src.bascula_pesoneto,
                        tgt.bascula_pesosalida = src.bascula_pesosalida,
                        tgt.bascula_ticket = src.bascula_ticket,
                        tgt.almacenDeEntrada = src.almacenDeEntrada,
                        tgt.calidad_revisor = src.calidad_revisor,
                        tgt.almacenDeSalida = src.almacenDeSalida,
                        tgt.configReglas = src.configReglas,
                        tgt.logSendInventoryEntryToSAP = src.logSendInventoryEntryToSAP,
                        tgt.logSendInventoryExitToSAP = src.logSendInventoryExitToSAP,
                        tgt.checklistPoscarga = src.checklistPoscarga,
                        tgt.foliosPWH = src.foliosPWH,
                        tgt.certificatesDates = src.certificatesDates,
                        tgt.correostatus = src.correostatus,
                        tgt.canalDeDistribucion = src.canalDeDistribucion,
                        tgt.sector = src.sector,
                        tgt.dtfechadestinoentrada = src.dtfechadestinoentrada,
                        tgt.dtfechadestinosalida = src.dtfechadestinosalida,
                        tgt.fechadestinoentrada = src.fechadestinoentrada,
                        tgt.fechadestinosalida = src.fechadestinosalida,
                        tgt.entryInventory = src.entryInventory,
                        tgt.hasEvidenceParcial = src.hasEvidenceParcial,
                        tgt.certificateStatus = src.certificateStatus,
                        tgt.dtfechaEnvioCalidad = src.dtfechaEnvioCalidad,
                        tgt.fechaEnvioCalidad = src.fechaEnvioCalidad,
                        tgt.statusLiberacion = src.statusLiberacion,
                        tgt.statusSendInventoryEntryToSAP = src.statusSendInventoryEntryToSAP,
                        tgt.dtfechaLiberacion = src.dtfechaLiberacion,
                        tgt.fechaLiberacion = src.fechaLiberacion,
                        tgt.fechaSubidaCT = src.fechaSubidaCT,
                        tgt.numeconomico = src.numeconomico,
                        tgt.usersResetLog = src.usersResetLog,
                        tgt.sacos = src.sacos,
                        tgt.dtfechaEnvioMESAPWH = src.dtfechaEnvioMESAPWH,
                        tgt.dtfechaPlanificadaMESAPWH = src.dtfechaPlanificadaMESAPWH,
                        tgt.fechaDespachoMESAPWH = src.fechaDespachoMESAPWH,
                        tgt.fechaEnvioMESAPWH = src.fechaEnvioMESAPWH,
                        tgt.fechaFinCargaMESAPWH = src.fechaFinCargaMESAPWH,
                        tgt.fechaInicioCargaMESAPWH = src.fechaInicioCargaMESAPWH,
                        tgt.fechaInicioTransporteMESAPWH = src.fechaInicioTransporteMESAPWH,
                        tgt.fechaPlanificadaMESAPWH = src.fechaPlanificadaMESAPWH,
                        tgt.fechaRegistroMESAPWH = src.fechaRegistroMESAPWH,
                        tgt.listaBodegasBancos = src.listaBodegasBancos,
                        tgt.checklistposcarga_valido = src.checklistposcarga_valido,
                        tgt.dtfechaChecklistPoscarga = src.dtfechaChecklistPoscarga,
                        tgt.fechachecklistpostcarga = src.fechachecklistpostcarga,
                        tgt.sellosPWH = src.sellosPWH,
                        tgt.dtfechaDespachoOPWH = src.dtfechaDespachoOPWH,
                        tgt.dtfechaEnvioSAOPWH = src.dtfechaEnvioSAOPWH,
                        tgt.dtfechaInicioCargaOPWH = src.dtfechaInicioCargaOPWH,
                        tgt.dtfechaInicioTransporteOPWH = src.dtfechaInicioTransporteOPWH,
                        tgt.dtfechaPlanificadaOPWH = src.dtfechaPlanificadaOPWH,
                        tgt.dtfechaRegistroOPWH = src.dtfechaRegistroOPWH,
                        tgt.fechaDespachoOPWH = src.fechaDespachoOPWH,
                        tgt.fechaEnvioSAOPWH = src.fechaEnvioSAOPWH,
                        tgt.fechaInicioCargaOPWH = src.fechaInicioCargaOPWH,
                        tgt.fechaInicioTransporteOPWH = src.fechaInicioTransporteOPWH,
                        tgt.fechaPlanificadaOPWH = src.fechaPlanificadaOPWH,
                        tgt.fechaRegistroOPWH = src.fechaRegistroOPWH,
                        tgt.dtfechaValidacionCalidad = src.dtfechaValidacionCalidad,
                        tgt.fechaValidacionCalidad = src.fechaValidacionCalidad,
                        tgt.statusSendInventoryExitToSAP = src.statusSendInventoryExitToSAP,
                        tgt.calidad_escalerano = src.calidad_escalerano,
                        tgt.calidad_escalerasi = src.calidad_escalerasi,
                        tgt.calidad_materialajenono = src.calidad_materialajenono,
                        tgt.calidad_materialajenosi = src.calidad_materialajenosi,
                        tgt.calidad_rejillaproteccionno = src.calidad_rejillaproteccionno,
                        tgt.calidad_rejillaproteccionsi = src.calidad_rejillaproteccionsi,
                        tgt.calidad_tanqueno = src.calidad_tanqueno,
                        tgt.calidad_tanquesi = src.calidad_tanquesi,
                        tgt.calidad_taparegistrono = src.calidad_taparegistrono,
                        tgt.calidad_taparegistrosi = src.calidad_taparegistrosi,
                        tgt.calidad_tractorlibreno = src.calidad_tractorlibreno,
                        tgt.calidad_tractorlibresi = src.calidad_tractorlibresi,
                        tgt.calidad_valvuladescargano = src.calidad_valvuladescargano,
                        tgt.calidad_valvuladescargasi = src.calidad_valvuladescargasi,
                        tgt.docsFromPWH = src.docsFromPWH,
                        tgt.dtfechaPoscargaOPWH = src.dtfechaPoscargaOPWH,
                        tgt.fechaPoscargaOPWH = src.fechaPoscargaOPWH,
                        tgt.listaBodegasBancosEntrada = src.listaBodegasBancosEntrada,
                        tgt.packingType = src.packingType,
                        tgt.checklistDescarga = src.checklistDescarga,
                        tgt.entradaparcial = src.entradaparcial,
                        tgt.toneladasparciales = src.toneladasparciales,
                        tgt.reasignacion = src.reasignacion,
                        tgt.ManualRelease = src.ManualRelease,
                        tgt.idMR = src.idMR,
                        tgt.dateMR = src.dateMR,
                        tgt.nameMR = src.nameMR,
                        tgt.roleMR = src.roleMR,
                        tgt.calidad_alergenosno = src.calidad_alergenosno,
                        tgt.calidad_alergenossi = src.calidad_alergenossi,
                        tgt.calidad_objetosno = src.calidad_objetosno,
                        tgt.idBanco = src.idBanco,
                        tgt.idBodega = src.idBodega,
                        tgt.nombreBanco = src.nombreBanco,
                        tgt.nombreBodega = src.nombreBodega
                        ;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar PDP ENTREGAS: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_warehouseMovementsU
/*
    Inserta o actualiza movimientos entre bodegas con base en un TVP.
    - Aplica un MERGE usando los campos clave de cada movimiento.
    - Inserta registros nuevos o actualiza los existentes con la información más reciente.
    - Maneja errores con TRY...CATCH.
*/
    @tvp warehouseMovementsUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

     MERGE dbo.warehouseMovementsU AS tgt
        USING 
            (SELECT clave, estatus, destinationConfirm, statusFactura, statusConfirm, statusConfirmAlmacen, configReglas, logSendInventoryEntryToSAP, logSendInventoryExitToSAP, checklistPoscarga, 
            foliosPWH, certificatesDates, usersResetLog, entrega, toneladas, claseentrega, solicitante, solicitante_desc, destino, nodestino, destinatario, destinatario_desc, numtransportista, 
            transportista, centro, centrodestino, almacen, almacendestino, almacendestino_desc, almacen_origen, pto_recp_exp, orgventas, presentacion, lote, material, pedidotercero, ruta, sellos, 
            operador, placas, talon, generales, TRY_CONVERT(DATETIME,fechaprogramada) AS fechaprogramada, TRY_CONVERT(DATETIME,fechaplanificada) AS fechaplanificada, TRY_CONVERT(DATETIME,fechacreacion) AS fechacreacion, TRY_CONVERT(DATETIME,fechaactualizacion) AS fechaactualizacion, 
            TRY_CONVERT(DATETIME,fechadecarga) AS fechadecarga, transportistatmporiginal, transportistatmp, confirm, TRY_CONVERT(DATETIME,fechaconfirm,105) AS fechaconfirm, 
            tipocliente, userUpdated, destino_corto, almacen_corto, almacendestino_corto, TRY_CONVERT(DATETIME,dtfechaprogramada,105) AS dtfechaprogramada, TRY_CONVERT(DATETIME,dtfechaplanificada,105) AS dtfechaplanificada, TRY_CONVERT(DATETIME,dtfechacreacion,105) AS dtfechacreacion, TRY_CONVERT(DATETIME,dtfechaactualizacion,105) AS dtfechaactualizacion, 
            TRY_CONVERT(DATETIME,dtfechadecarga,105) AS dtfechadecarga, TRY_CONVERT(DATETIME,dtfechaconfirm,105) AS dtfechaconfirm, 
            ORDEN_COMPRA, linea, correostatus, canalDeDistribucion, sector, TRY_CONVERT(DATETIME,dateCreated,105) AS dateCreated, 
            TRY_CONVERT(DATETIME,dateUpdated,105) AS dateUpdated, listaBodegasBancos, valor1, numeconomico, sellosPWH, almacenDeEntrada, TRY_CONVERT(DATETIME,dtfechaorigenentrada,105) AS dtfechaorigenentrada, TRY_CONVERT(DATETIME,dtfechaorigensalida,105) AS dtfechaorigensalida, fechaorigenentrada, fechaorigensalida, calidad_alergenosno, calidad_alergenossi, calidad_canalesno, calidad_canalessi, calidad_certificadofumigacion, calidad_cubiertano, 
            calidad_cubiertasi, TRY_CONVERT(DATETIME,calidad_dtfechachecklistprecargacalidad,105) AS calidad_dtfechachecklistprecargacalidad, calidad_fechachecklistprecargacalidad, calidad_filtracionno, calidad_filtracionsi, calidad_fugasno, calidad_fugassi, 
            calidad_fumigacionno, calidad_fumigacionsi, calidad_limpiezano, calidad_limpiezasi, calidad_mohono, calidad_mohosi, calidad_numero_de_revisiones, calidad_objetosno, calidad_objetossi, 
            calidad_observaciones, calidad_olorno, calidad_olorsi, calidad_plagano, calidad_plagasi, calidad_puertasno, calidad_puertassi, calidad_statuschecklistprecarga, calidad_tipotransporte, 
            sacos, checklistposcarga_valido, dtfechaChecklistPoscarga, fechachecklistpostcarga, certificateStatus, dtfechaEnvioCalidad, fechaEnvioCalidad, statusLiberacion, dtfechaValidacionCalidad, 
            fechaValidacionCalidad, dtfechaDespachoOPWH, dtfechaEnvioSAOPWH, dtfechaInicioCargaOPWH, dtfechaInicioTransporteOPWH, dtfechaPlanificadaOPWH, dtfechaPoscargaOPWH, dtfechaRegistroOPWH, 
            fechaDespachoOPWH, fechaEnvioSAOPWH, fechaInicioCargaOPWH, fechaInicioTransporteOPWH, fechaPlanificadaOPWH, fechaPoscargaOPWH, fechaRegistroOPWH, statusSendInventoryExitToSAP, 
            dtfechaLiberacion, fechaLiberacion, hasFilesPiasa, fechaSubidaCT, almacenDeSalida, dtfechadestinoentrada, dtfechadestinosalida, fechadestinoentrada, fechadestinosalida, 
            dtfechaEnvioMESAPWH, dtfechaPlanificadaMESAPWH, fechaDespachoMESAPWH, fechaEnvioMESAPWH, fechaFinCargaMESAPWH, fechaInicioCargaMESAPWH, fechaInicioTransporteMESAPWH, 
            fechaPlanificadaMESAPWH, fechaRegistroMESAPWH, entryInventory, hasEvidenceParcial, statusSendInventoryEntryToSAP, checklistDescarga
            FROM @tvp)
        AS src
            ON tgt.clave = src.clave
        
        WHEN NOT MATCHED THEN
            INSERT (clave, estatus, destinationConfirm, statusFactura, statusConfirm, statusConfirmAlmacen, configReglas, logSendInventoryEntryToSAP, logSendInventoryExitToSAP, checklistPoscarga, foliosPWH, certificatesDates, 
            usersResetLog, entrega, toneladas, claseentrega, solicitante, solicitante_desc, destino, nodestino, destinatario, destinatario_desc, numtransportista, transportista, centro, centrodestino, almacen, almacendestino, 
            almacendestino_desc, almacen_origen, pto_recp_exp, orgventas, presentacion, lote, material, pedidotercero, ruta, sellos, operador, placas, talon, generales, fechaprogramada, fechaplanificada, fechacreacion, 
            fechaactualizacion, fechadecarga, transportistatmporiginal, transportistatmp, confirm, fechaconfirm, tipocliente, userUpdated, destino_corto, almacen_corto, almacendestino_corto, dtfechaprogramada, 
            dtfechaplanificada, dtfechacreacion, dtfechaactualizacion, dtfechadecarga, dtfechaconfirm, ORDEN_COMPRA, linea, correostatus, canalDeDistribucion, sector, dateCreated, dateUpdated, listaBodegasBancos, valor1, 
            numeconomico, sellosPWH, almacenDeEntrada, dtfechaorigenentrada, dtfechaorigensalida, fechaorigenentrada, fechaorigensalida, calidad_alergenosno, calidad_alergenossi, calidad_canalesno, calidad_canalessi, 
            calidad_certificadofumigacion, calidad_cubiertano, calidad_cubiertasi, calidad_dtfechachecklistprecargacalidad, calidad_fechachecklistprecargacalidad, calidad_filtracionno, calidad_filtracionsi, calidad_fugasno, 
            calidad_fugassi, calidad_fumigacionno, calidad_fumigacionsi, calidad_limpiezano, calidad_limpiezasi, calidad_mohono, calidad_mohosi, calidad_numero_de_revisiones, calidad_objetosno, calidad_objetossi, 
            calidad_observaciones, calidad_olorno, calidad_olorsi, calidad_plagano, calidad_plagasi, calidad_puertasno, calidad_puertassi, calidad_statuschecklistprecarga, calidad_tipotransporte, sacos, 
            checklistposcarga_valido, dtfechaChecklistPoscarga, fechachecklistpostcarga, certificateStatus, dtfechaEnvioCalidad, fechaEnvioCalidad, statusLiberacion, dtfechaValidacionCalidad, fechaValidacionCalidad, 
            dtfechaDespachoOPWH, dtfechaEnvioSAOPWH, dtfechaInicioCargaOPWH, dtfechaInicioTransporteOPWH, dtfechaPlanificadaOPWH, dtfechaPoscargaOPWH, dtfechaRegistroOPWH, fechaDespachoOPWH, fechaEnvioSAOPWH, 
            fechaInicioCargaOPWH, fechaInicioTransporteOPWH, fechaPlanificadaOPWH, fechaPoscargaOPWH, fechaRegistroOPWH, statusSendInventoryExitToSAP, dtfechaLiberacion, fechaLiberacion, hasFilesPiasa, fechaSubidaCT, 
            almacenDeSalida, dtfechadestinoentrada, dtfechadestinosalida, fechadestinoentrada, fechadestinosalida, dtfechaEnvioMESAPWH, dtfechaPlanificadaMESAPWH, fechaDespachoMESAPWH, fechaEnvioMESAPWH, fechaFinCargaMESAPWH, 
            fechaInicioCargaMESAPWH, fechaInicioTransporteMESAPWH, fechaPlanificadaMESAPWH, fechaRegistroMESAPWH, entryInventory, hasEvidenceParcial, statusSendInventoryEntryToSAP, checklistDescarga)
            VALUES (src.clave, src.estatus, src.destinationConfirm, src.statusFactura, src.statusConfirm, src.statusConfirmAlmacen, src.configReglas, src.logSendInventoryEntryToSAP, src.logSendInventoryExitToSAP, 
            src.checklistPoscarga, src.foliosPWH, src.certificatesDates, src.usersResetLog, src.entrega, src.toneladas, src.claseentrega, src.solicitante, src.solicitante_desc, src.destino, src.nodestino, 
            src.destinatario, src.destinatario_desc, src.numtransportista, src.transportista, src.centro, src.centrodestino, src.almacen, src.almacendestino, src.almacendestino_desc, src.almacen_origen, 
            src.pto_recp_exp, src.orgventas, src.presentacion, src.lote, src.material, src.pedidotercero, src.ruta, src.sellos, src.operador, src.placas, src.talon, src.generales, src.fechaprogramada, 
            src.fechaplanificada, src.fechacreacion, src.fechaactualizacion, src.fechadecarga, src.transportistatmporiginal, src.transportistatmp, src.confirm, src.fechaconfirm, src.tipocliente, src.userUpdated, 
            src.destino_corto, src.almacen_corto, src.almacendestino_corto, src.dtfechaprogramada, src.dtfechaplanificada, src.dtfechacreacion, src.dtfechaactualizacion, src.dtfechadecarga, src.dtfechaconfirm, 
            src.ORDEN_COMPRA, src.linea, src.correostatus, src.canalDeDistribucion, src.sector, src.dateCreated, src.dateUpdated, src.listaBodegasBancos, src.valor1, src.numeconomico, src.sellosPWH, 
            src.almacenDeEntrada, src.dtfechaorigenentrada, src.dtfechaorigensalida, src.fechaorigenentrada, src.fechaorigensalida, src.calidad_alergenosno, src.calidad_alergenossi, src.calidad_canalesno, 
            src.calidad_canalessi, src.calidad_certificadofumigacion, src.calidad_cubiertano, src.calidad_cubiertasi, src.calidad_dtfechachecklistprecargacalidad, src.calidad_fechachecklistprecargacalidad, 
            src.calidad_filtracionno, src.calidad_filtracionsi, src.calidad_fugasno, src.calidad_fugassi, src.calidad_fumigacionno, src.calidad_fumigacionsi, src.calidad_limpiezano, src.calidad_limpiezasi, 
            src.calidad_mohono, src.calidad_mohosi, src.calidad_numero_de_revisiones, src.calidad_objetosno, src.calidad_objetossi, src.calidad_observaciones, src.calidad_olorno, src.calidad_olorsi, 
            src.calidad_plagano, src.calidad_plagasi, src.calidad_puertasno, src.calidad_puertassi, src.calidad_statuschecklistprecarga, src.calidad_tipotransporte, src.sacos, src.checklistposcarga_valido, 
            src.dtfechaChecklistPoscarga, src.fechachecklistpostcarga, src.certificateStatus, src.dtfechaEnvioCalidad, src.fechaEnvioCalidad, src.statusLiberacion, src.dtfechaValidacionCalidad, 
            src.fechaValidacionCalidad, src.dtfechaDespachoOPWH, src.dtfechaEnvioSAOPWH, src.dtfechaInicioCargaOPWH, src.dtfechaInicioTransporteOPWH, src.dtfechaPlanificadaOPWH, src.dtfechaPoscargaOPWH, 
            src.dtfechaRegistroOPWH, src.fechaDespachoOPWH, src.fechaEnvioSAOPWH, src.fechaInicioCargaOPWH, src.fechaInicioTransporteOPWH, src.fechaPlanificadaOPWH, src.fechaPoscargaOPWH, src.fechaRegistroOPWH, 
            src.statusSendInventoryExitToSAP, src.dtfechaLiberacion, src.fechaLiberacion, src.hasFilesPiasa, src.fechaSubidaCT, src.almacenDeSalida, src.dtfechadestinoentrada, src.dtfechadestinosalida, 
            src.fechadestinoentrada, src.fechadestinosalida, src.dtfechaEnvioMESAPWH, src.dtfechaPlanificadaMESAPWH, src.fechaDespachoMESAPWH, src.fechaEnvioMESAPWH, src.fechaFinCargaMESAPWH, 
            src.fechaInicioCargaMESAPWH, src.fechaInicioTransporteMESAPWH, src.fechaPlanificadaMESAPWH, src.fechaRegistroMESAPWH, src.entryInventory, src.hasEvidenceParcial, src.statusSendInventoryEntryToSAP, 
            src.checklistDescarga)
        
        WHEN MATCHED THEN
            UPDATE SET
                tgt.clave = src.clave,
                tgt.estatus = src.estatus,
                tgt.destinationConfirm = src.destinationConfirm,
                tgt.statusFactura = src.statusFactura,
                tgt.statusConfirm = src.statusConfirm,
                tgt.statusConfirmAlmacen = src.statusConfirmAlmacen,
                tgt.configReglas = src.configReglas,
                tgt.logSendInventoryEntryToSAP = src.logSendInventoryEntryToSAP,
                tgt.logSendInventoryExitToSAP = src.logSendInventoryExitToSAP,
                tgt.checklistPoscarga = src.checklistPoscarga,
                tgt.foliosPWH = src.foliosPWH,
                tgt.certificatesDates = src.certificatesDates,
                tgt.usersResetLog = src.usersResetLog,
                tgt.entrega = src.entrega,
                tgt.toneladas = src.toneladas,
                tgt.claseentrega = src.claseentrega,
                tgt.solicitante = src.solicitante,
                tgt.solicitante_desc = src.solicitante_desc,
                tgt.destino = src.destino,
                tgt.nodestino = src.nodestino,
                tgt.destinatario = src.destinatario,
                tgt.destinatario_desc = src.destinatario_desc,
                tgt.numtransportista = src.numtransportista,
                tgt.transportista = src.transportista,
                tgt.centro = src.centro,
                tgt.centrodestino = src.centrodestino,
                tgt.almacen = src.almacen,
                tgt.almacendestino = src.almacendestino,
                tgt.almacendestino_desc = src.almacendestino_desc,
                tgt.almacen_origen = src.almacen_origen,
                tgt.pto_recp_exp = src.pto_recp_exp,
                tgt.orgventas = src.orgventas,
                tgt.presentacion = src.presentacion,
                tgt.lote = src.lote,
                tgt.material = src.material,
                tgt.pedidotercero = src.pedidotercero,
                tgt.ruta = src.ruta,
                tgt.sellos = src.sellos,
                tgt.operador = src.operador,
                tgt.placas = src.placas,
                tgt.talon = src.talon,
                tgt.generales = src.generales,
                tgt.fechaprogramada = src.fechaprogramada,
                tgt.fechaplanificada = src.fechaplanificada,
                tgt.fechacreacion = src.fechacreacion,
                tgt.fechaactualizacion = src.fechaactualizacion,
                tgt.fechadecarga = src.fechadecarga,
                tgt.transportistatmporiginal = src.transportistatmporiginal,
                tgt.transportistatmp = src.transportistatmp,
                tgt.confirm = src.confirm,
                tgt.fechaconfirm = src.fechaconfirm,
                tgt.tipocliente = src.tipocliente,
                tgt.userUpdated = src.userUpdated,
                tgt.destino_corto = src.destino_corto,
                tgt.almacen_corto = src.almacen_corto,
                tgt.almacendestino_corto = src.almacendestino_corto,
                tgt.dtfechaprogramada = src.dtfechaprogramada,
                tgt.dtfechaplanificada = src.dtfechaplanificada,
                tgt.dtfechacreacion = src.dtfechacreacion,
                tgt.dtfechaactualizacion = src.dtfechaactualizacion,
                tgt.dtfechadecarga = src.dtfechadecarga,
                tgt.dtfechaconfirm = src.dtfechaconfirm,
                tgt.ORDEN_COMPRA = src.ORDEN_COMPRA,
                tgt.linea = src.linea,
                tgt.correostatus = src.correostatus,
                tgt.canalDeDistribucion = src.canalDeDistribucion,
                tgt.sector = src.sector,
                tgt.dateCreated = src.dateCreated,
                tgt.dateUpdated = src.dateUpdated,
                tgt.listaBodegasBancos = src.listaBodegasBancos,
                tgt.valor1 = src.valor1,
                tgt.numeconomico = src.numeconomico,
                tgt.sellosPWH = src.sellosPWH,
                tgt.almacenDeEntrada = src.almacenDeEntrada,
                tgt.dtfechaorigenentrada = src.dtfechaorigenentrada,
                tgt.dtfechaorigensalida = src.dtfechaorigensalida,
                tgt.fechaorigenentrada = src.fechaorigenentrada,
                tgt.fechaorigensalida = src.fechaorigensalida,
                tgt.calidad_alergenosno = src.calidad_alergenosno,
                tgt.calidad_alergenossi = src.calidad_alergenossi,
                tgt.calidad_canalesno = src.calidad_canalesno,
                tgt.calidad_canalessi = src.calidad_canalessi,
                tgt.calidad_certificadofumigacion = src.calidad_certificadofumigacion,
                tgt.calidad_cubiertano = src.calidad_cubiertano,
                tgt.calidad_cubiertasi = src.calidad_cubiertasi,
                tgt.calidad_dtfechachecklistprecargacalidad = src.calidad_dtfechachecklistprecargacalidad,
                tgt.calidad_fechachecklistprecargacalidad = src.calidad_fechachecklistprecargacalidad,
                tgt.calidad_filtracionno = src.calidad_filtracionno,
                tgt.calidad_filtracionsi = src.calidad_filtracionsi,
                tgt.calidad_fugasno = src.calidad_fugasno,
                tgt.calidad_fugassi = src.calidad_fugassi,
                tgt.calidad_fumigacionno = src.calidad_fumigacionno,
                tgt.calidad_fumigacionsi = src.calidad_fumigacionsi,
                tgt.calidad_limpiezano = src.calidad_limpiezano,
                tgt.calidad_limpiezasi = src.calidad_limpiezasi,
                tgt.calidad_mohono = src.calidad_mohono,
                tgt.calidad_mohosi = src.calidad_mohosi,
                tgt.calidad_numero_de_revisiones = src.calidad_numero_de_revisiones,
                tgt.calidad_objetosno = src.calidad_objetosno,
                tgt.calidad_objetossi = src.calidad_objetossi,
                tgt.calidad_observaciones = src.calidad_observaciones,
                tgt.calidad_olorno = src.calidad_olorno,
                tgt.calidad_olorsi = src.calidad_olorsi,
                tgt.calidad_plagano = src.calidad_plagano,
                tgt.calidad_plagasi = src.calidad_plagasi,
                tgt.calidad_puertasno = src.calidad_puertasno,
                tgt.calidad_puertassi = src.calidad_puertassi,
                tgt.calidad_statuschecklistprecarga = src.calidad_statuschecklistprecarga,
                tgt.calidad_tipotransporte = src.calidad_tipotransporte,
                tgt.sacos = src.sacos,
                tgt.checklistposcarga_valido = src.checklistposcarga_valido,
                tgt.dtfechaChecklistPoscarga = src.dtfechaChecklistPoscarga,
                tgt.fechachecklistpostcarga = src.fechachecklistpostcarga,
                tgt.certificateStatus = src.certificateStatus,
                tgt.dtfechaEnvioCalidad = src.dtfechaEnvioCalidad,
                tgt.fechaEnvioCalidad = src.fechaEnvioCalidad,
                tgt.statusLiberacion = src.statusLiberacion,
                tgt.dtfechaValidacionCalidad = src.dtfechaValidacionCalidad,
                tgt.fechaValidacionCalidad = src.fechaValidacionCalidad,
                tgt.dtfechaDespachoOPWH = src.dtfechaDespachoOPWH,
                tgt.dtfechaEnvioSAOPWH = src.dtfechaEnvioSAOPWH,
                tgt.dtfechaInicioCargaOPWH = src.dtfechaInicioCargaOPWH,
                tgt.dtfechaInicioTransporteOPWH = src.dtfechaInicioTransporteOPWH,
                tgt.dtfechaPlanificadaOPWH = src.dtfechaPlanificadaOPWH,
                tgt.dtfechaPoscargaOPWH = src.dtfechaPoscargaOPWH,
                tgt.dtfechaRegistroOPWH = src.dtfechaRegistroOPWH,
                tgt.fechaDespachoOPWH = src.fechaDespachoOPWH,
                tgt.fechaEnvioSAOPWH = src.fechaEnvioSAOPWH,
                tgt.fechaInicioCargaOPWH = src.fechaInicioCargaOPWH,
                tgt.fechaInicioTransporteOPWH = src.fechaInicioTransporteOPWH,
                tgt.fechaPlanificadaOPWH = src.fechaPlanificadaOPWH,
                tgt.fechaPoscargaOPWH = src.fechaPoscargaOPWH,
                tgt.fechaRegistroOPWH = src.fechaRegistroOPWH,
                tgt.statusSendInventoryExitToSAP = src.statusSendInventoryExitToSAP,
                tgt.dtfechaLiberacion = src.dtfechaLiberacion,
                tgt.fechaLiberacion = src.fechaLiberacion,
                tgt.hasFilesPiasa = src.hasFilesPiasa,
                tgt.fechaSubidaCT = src.fechaSubidaCT,
                tgt.almacenDeSalida = src.almacenDeSalida,
                tgt.dtfechadestinoentrada = src.dtfechadestinoentrada,
                tgt.dtfechadestinosalida = src.dtfechadestinosalida,
                tgt.fechadestinoentrada = src.fechadestinoentrada,
                tgt.fechadestinosalida = src.fechadestinosalida,
                tgt.dtfechaEnvioMESAPWH = src.dtfechaEnvioMESAPWH,
                tgt.dtfechaPlanificadaMESAPWH = src.dtfechaPlanificadaMESAPWH,
                tgt.fechaDespachoMESAPWH = src.fechaDespachoMESAPWH,
                tgt.fechaEnvioMESAPWH = src.fechaEnvioMESAPWH,
                tgt.fechaFinCargaMESAPWH = src.fechaFinCargaMESAPWH,
                tgt.fechaInicioCargaMESAPWH = src.fechaInicioCargaMESAPWH,
                tgt.fechaInicioTransporteMESAPWH = src.fechaInicioTransporteMESAPWH,
                tgt.fechaPlanificadaMESAPWH = src.fechaPlanificadaMESAPWH,
                tgt.fechaRegistroMESAPWH = src.fechaRegistroMESAPWH,
                tgt.entryInventory = src.entryInventory,
                tgt.hasEvidenceParcial = src.hasEvidenceParcial,
                tgt.statusSendInventoryEntryToSAP = src.statusSendInventoryEntryToSAP,
                tgt.checklistDescarga = src.checklistDescarga
                ;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar PDP TRALADOS: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO


CREATE OR ALTER PROCEDURE dbo.sp_insert_data_salesPlanU
/*
    - Este procedimiento inserta o actualiza información del **Plan de Ventas Comercial**
    - en la tabla `salesPlanU`, usando los datos recibidos en un parámetro tipo tabla (TVP).
    - El objetivo es mantener sincronizada la información de ventas, precios, costos y clientes
    - cruzando datos con los catálogos de productos, destinos y calendario.
*/
    @tvp salesPlanUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

                MERGE dbo.salesPlanU AS tgt
                USING (
                        SELECT 
                        T1.contrato,
                        T1.estatus,
                        T1.negociación,
                        CASE 
                            WHEN T1.fecha_de_cierre IS NULL THEN NULL 
                            WHEN LTRIM(RTRIM(T1.fecha_de_cierre)) = 'N/A' THEN NULL 
                            ELSE TRY_CONVERT(DATE, T1.fecha_de_cierre, 103) 
                        END AS fecha_de_cierre,
                        T1.mercado,
                        T1.tag_mp,
                        T1._volumen_cliente_mercado_columna_e_,
                        T1._volumen_cliente_mercado_sku_columna_e_,
                        T1.motivo_de_pedido,
                        T1.referencia,
                        T1.condiciones_de_crédito,
                        T1.tipo_de_venta,
                        T1.precio_lab_piasa,
                        T1.tipo_de_precio,
                        T1.precio_fijo,
                        T1.precio_fijo_mnx_ton_,
                        T1.referencia_precio_moneda_volumen_,
                        T1.sniim_cedas_,
                        T1.descuento,
                        T1.prima_refinación,
                        T1.prima_refinación_mxn_ton_,
                        T1.fletes,
                        T1.fletes_mxn_ton_,
                        T1.maniobras,
                        T1.maquila_cribado_,
                        T1.costo_de_financiamiento,
                        T1.costo_aduanal,
                        T1.costo_aduanal_mxn_ton_,
                        T1.otros_costos,
                        T1.otros_costos_mxn_usd_,
                        T1.origen_logística_,
                        T1.cliente,
                        T1.concatenate_dest_sap,
                        T1.destinatario_sap,
                        T1.destino,
                        T1.código_postal,
                        T1.región_nielsen,
                        T1.transporte,
                        T1.marca,
                        T1.envase,
                        T1.calidad,
                        T1.material_sap,
                        T1.programa_total,
                        T1.retiro_acumulado_total,
                        CONVERT(date,'01-' + REPLACE(REPLACE(REPLACE(REPLACE(T1.periodo,'Ene','Jan'),'Abr','Apr'),'Ago','Aug'),'Dic','Dec'), 105) AS periodo,
                        T1.demanda,
                        T1.fecha_entrega,
                        T2.id_productsCatalogU,
                        T3.id_destinationsCatalogU,
                        T4.id_calendarCatalogU
                    FROM @tvp T1
                    LEFT JOIN productsCatalogU T2 
                        ON T2.material_plan_ventas = T1.envase
                    LEFT JOIN destinationsCatalogU T3 
                        ON T3.nombre_ventas = T1.concatenate_dest_sap
                    LEFT JOIN calendarCatalogU T4 
                        ON T4.fecha = 
                            CASE 
                                WHEN T1.fecha_de_cierre IS NULL THEN NULL 
                                WHEN LTRIM(RTRIM(T1.fecha_de_cierre)) = 'N/A' THEN NULL 
                                ELSE TRY_CONVERT(DATE, T1.fecha_de_cierre, 103) 
                            END
                ) AS src
                    ON tgt.contrato = src.contrato
                    AND tgt.concatenate_dest_sap = src.concatenate_dest_sap
                    AND tgt.destinatario_sap = src.destinatario_sap
                    AND tgt.destino = src.destino
                    AND tgt.material_sap = src.material_sap
                    AND tgt.periodo = src.periodo
                    AND tgt.id_productsCatalogU = src.id_productsCatalogU
                    AND tgt.id_destinationsCatalogU = src.id_destinationsCatalogU
                    AND tgt.id_calendarCatalogU = src.id_calendarCatalogU
        
                WHEN NOT MATCHED THEN
                    INSERT (contrato, estatus, negociación, fecha_de_cierre, mercado, tag_mp, _volumen_cliente_mercado_columna_e_, _volumen_cliente_mercado_sku_columna_e_, motivo_de_pedido, referencia, condiciones_de_crédito, tipo_de_venta, 
                    precio_lab_piasa, tipo_de_precio, precio_fijo, precio_fijo_mnx_ton_, referencia_precio_moneda_volumen_, sniim_cedas_, descuento, prima_refinación, prima_refinación_mxn_ton_, fletes, fletes_mxn_ton_, maniobras, maquila_cribado_, 
                    costo_de_financiamiento, costo_aduanal, costo_aduanal_mxn_ton_, otros_costos, otros_costos_mxn_usd_, origen_logística_, cliente, concatenate_dest_sap, destinatario_sap, destino, código_postal, región_nielsen, transporte, marca, 
                    envase, calidad, material_sap, programa_total, retiro_acumulado_total, periodo, demanda, fecha_entrega, id_productsCatalogU, id_destinationsCatalogU, id_calendarCatalogU)
                    VALUES (src.contrato, src.estatus, src.negociación, src.fecha_de_cierre, src.mercado, src.tag_mp, src._volumen_cliente_mercado_columna_e_, src._volumen_cliente_mercado_sku_columna_e_, src.motivo_de_pedido, src.referencia, 
                    src.condiciones_de_crédito, src.tipo_de_venta, src.precio_lab_piasa, src.tipo_de_precio, src.precio_fijo, src.precio_fijo_mnx_ton_, src.referencia_precio_moneda_volumen_, src.sniim_cedas_, src.descuento, src.prima_refinación, 
                    src.prima_refinación_mxn_ton_, src.fletes, src.fletes_mxn_ton_, src.maniobras, src.maquila_cribado_, src.costo_de_financiamiento, src.costo_aduanal, src.costo_aduanal_mxn_ton_, src.otros_costos, src.otros_costos_mxn_usd_, 
                    src.origen_logística_, src.cliente, src.concatenate_dest_sap, src.destinatario_sap, src.destino, src.código_postal, src.región_nielsen, src.transporte, src.marca, src.envase, src.calidad, src.material_sap, src.programa_total, 
                    src.retiro_acumulado_total, src.periodo, src.demanda, src.fecha_entrega, src.id_productsCatalogU, src.id_destinationsCatalogU, src.id_calendarCatalogU
                    )

                WHEN MATCHED THEN
                    UPDATE SET
                        tgt.estatus = src.estatus,
                        tgt.negociación = src.negociación,
                        tgt.fecha_de_cierre = src.fecha_de_cierre,
                        tgt.mercado = src.mercado,
                        tgt.tag_mp = src.tag_mp,
                        tgt._volumen_cliente_mercado_columna_e_ = src._volumen_cliente_mercado_columna_e_,
                        tgt._volumen_cliente_mercado_sku_columna_e_ = src._volumen_cliente_mercado_sku_columna_e_,
                        tgt.motivo_de_pedido = src.motivo_de_pedido,
                        tgt.referencia = src.referencia,
                        tgt.condiciones_de_crédito = src.condiciones_de_crédito,
                        tgt.tipo_de_venta = src.tipo_de_venta,
                        tgt.precio_lab_piasa = src.precio_lab_piasa,
                        tgt.tipo_de_precio = src.tipo_de_precio,
                        tgt.precio_fijo = src.precio_fijo,
                        tgt.precio_fijo_mnx_ton_ = src.precio_fijo_mnx_ton_,
                        tgt.referencia_precio_moneda_volumen_ = src.referencia_precio_moneda_volumen_,
                        tgt.sniim_cedas_ = src.sniim_cedas_,
                        tgt.descuento = src.descuento,
                        tgt.prima_refinación = src.prima_refinación,
                        tgt.prima_refinación_mxn_ton_ = src.prima_refinación_mxn_ton_,
                        tgt.fletes = src.fletes,
                        tgt.fletes_mxn_ton_ = src.fletes_mxn_ton_,
                        tgt.maniobras = src.maniobras,
                        tgt.maquila_cribado_ = src.maquila_cribado_,
                        tgt.costo_de_financiamiento = src.costo_de_financiamiento,
                        tgt.costo_aduanal = src.costo_aduanal,
                        tgt.costo_aduanal_mxn_ton_ = src.costo_aduanal_mxn_ton_,
                        tgt.otros_costos = src.otros_costos,
                        tgt.otros_costos_mxn_usd_ = src.otros_costos_mxn_usd_,
                        tgt.origen_logística_ = src.origen_logística_,
                        tgt.cliente = src.cliente,
                        tgt.código_postal = src.código_postal,
                        tgt.región_nielsen = src.región_nielsen,
                        tgt.transporte = src.transporte,
                        tgt.marca = src.marca,
                        tgt.envase = src.envase,
                        tgt.calidad = src.calidad,
                        tgt.programa_total = src.programa_total,
                        tgt.retiro_acumulado_total = src.retiro_acumulado_total,
                        tgt.demanda = src.demanda,
                        tgt.fecha_entrega = src.fecha_entrega;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Plan de Ventas Comercial (Valores): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_customersFlow
/*
    - Recibe un parámetro tipo tabla (customersFlowTVP) con los datos a procesar.
    - Usa la instrucción MERGE para comparar los registros del TVP (src) con los registros
        existentes en la tabla destino (tgt) con base en múltiples campos de coincidencia:
        idCoupa, source_name, customer_name, product_name, periodos, escenarios, etc.
    - Si no existe coincidencia, el registro se INSERTA.
    - Si ya existe, el registro se ACTUALIZA con los datos más recientes.
    - Se utiliza una transacción (BEGIN TRAN / COMMIT TRAN) para garantizar consistencia:
    - Si ocurre un error, se hace ROLLBACK.
*/
    @tvp customersFlowTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;
            
            MERGE dbo.customersFlow AS tgt
            USING @tvp AS src
                ON tgt.idCoupa = src.idCoupa
                AND tgt.source_name = src.source_name
                AND tgt.customer_name = src.customer_name
                AND tgt.product_name = src.product_name
                AND tgt.departing_period_name = src.departing_period_name
                AND tgt.departing_period_number = src.departing_period_number
                AND tgt.scenario_id = src.scenario_id
                AND tgt.sub_scenario_id = src.sub_scenario_id
                AND tgt.arriving_period_name = src.arriving_period_name
                AND tgt.arriving_period_number = src.arriving_period_number

            WHEN NOT MATCHED THEN
                INSERT (idCoupa, source_name, customer_name, product_name, organization_name, mode, departing_period_name, departing_period_number, total_demand, total_demand_served, flow_units, flow_weight, flow_cubic, flow_revenue, 
                outbound_warehousing_policy_cost, transportation_policy_cost, sourcing_policy_cost, duty_cost, intransit_inventory_holding_cost, service_hours, service_distance, co2, scenario, scenario_id, sub_scenario_id, in_transit_inventory, 
                co2_cost, total_cost, lead_time_cost, arriving_period_name, arriving_period_number, sourcing_process_cost, transportation_process_cost, outbound_inventory_process_cost, total_outbound_warehousing_cost, total_sourcing_cost, 
                total_transportation_cost, shipment_size, shipment_size_basis, temperature_class, hazardous_goods, mode_type)
                VALUES (src.idCoupa, src.source_name, src.customer_name, src.product_name, src.organization_name, src.mode, src.departing_period_name, src.departing_period_number, src.total_demand, src.total_demand_served, src.flow_units, 
                src.flow_weight, src.flow_cubic, src.flow_revenue, src.outbound_warehousing_policy_cost, src.transportation_policy_cost, src.sourcing_policy_cost, src.duty_cost, src.intransit_inventory_holding_cost, src.service_hours, 
                src.service_distance, src.co2, src.scenario, src.scenario_id, src.sub_scenario_id, src.in_transit_inventory, src.co2_cost, src.total_cost, src.lead_time_cost, src.arriving_period_name, src.arriving_period_number, 
                src.sourcing_process_cost, src.transportation_process_cost, src.outbound_inventory_process_cost, src.total_outbound_warehousing_cost, src.total_sourcing_cost, src.total_transportation_cost, src.shipment_size, 
                src.shipment_size_basis, src.temperature_class, src.hazardous_goods, src.mode_type)
        
            WHEN MATCHED THEN
                UPDATE SET
                tgt.organization_name = src.organization_name,
                tgt.mode = src.mode,
                tgt.total_demand = src.total_demand,
                tgt.total_demand_served = src.total_demand_served,
                tgt.flow_units = src.flow_units,
                tgt.flow_weight = src.flow_weight,
                tgt.flow_cubic = src.flow_cubic,
                tgt.flow_revenue = src.flow_revenue,
                tgt.outbound_warehousing_policy_cost = src.outbound_warehousing_policy_cost,
                tgt.transportation_policy_cost = src.transportation_policy_cost,
                tgt.sourcing_policy_cost = src.sourcing_policy_cost,
                tgt.duty_cost = src.duty_cost,
                tgt.intransit_inventory_holding_cost = src.intransit_inventory_holding_cost,
                tgt.service_hours = src.service_hours,
                tgt.service_distance = src.service_distance,
                tgt.co2 = src.co2,
                tgt.sub_scenario_id = src.sub_scenario_id,
                tgt.in_transit_inventory = src.in_transit_inventory,
                tgt.co2_cost = src.co2_cost,
                tgt.total_cost = src.total_cost,
                tgt.lead_time_cost = src.lead_time_cost,
                tgt.sourcing_process_cost = src.sourcing_process_cost,
                tgt.transportation_process_cost = src.transportation_process_cost,
                tgt.outbound_inventory_process_cost = src.outbound_inventory_process_cost,
                tgt.total_outbound_warehousing_cost = src.total_outbound_warehousing_cost,
                tgt.total_sourcing_cost = src.total_sourcing_cost,
                tgt.total_transportation_cost = src.total_transportation_cost,
                tgt.shipment_size = src.shipment_size,
                tgt.shipment_size_basis = src.shipment_size_basis,
                tgt.temperature_class = src.temperature_class,
                tgt.hazardous_goods = src.hazardous_goods,
                tgt.mode_type = src.mode_type;
            
        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar CustomerS Flow: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_warehousesFlow
/*
    - Inserta o actualiza registros en la tabla flujo entre bodegas.
    - Usa la instrucción MERGE para comparar los datos del TVP con la tabla destino.
    - Inserta nuevos productos o actualiza los datos existentes.
    - Maneja errores mediante TRY...CATCH y lanza un mensaje personalizado.
*/
    @tvp warehousesFlowTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

    MERGE dbo.warehousesFlow AS tgt
    USING @tvp AS src
        ON tgt.idCoupa = src.idCoupa
        AND tgt.source_name = src.source_name
        AND tgt.destination_name = src.destination_name
        AND tgt.product_name = src.product_name
        AND tgt.departing_period_name = src.departing_period_name
        AND tgt.departing_period_number = src.departing_period_number
        AND tgt.arriving_period_name = src.arriving_period_name
        AND tgt.arriving_period_number = src.arriving_period_number
        AND tgt.scenario_id = src.scenario_id
        AND tgt.sub_scenario_id = src.sub_scenario_id

    WHEN NOT MATCHED THEN
        INSERT (idCoupa, source_name, destination_name , product_name, mode, organization_name, departing_period_name, departing_period_number, flow_units, flow_weight, flow_cubic, inbound_warehousing_policy_cost, 
                outbound_warehousing_policy_cost, transportation_policy_cost, sourcing_policy_cost, duty_cost, intransit_inventory_holding_cost, service_hours, service_distance, CO2, cycle_stock, replenishment_frequency, 
                in_transit_inventory, CO2_cost, total_cost, lead_time_cost, arriving_period_name, arriving_period_number, scenario, scenario_id, sub_scenario_id, sourcing_process_cost, transportation_process_cost, 
                inbound_warehousing_process_cost, outbound_warehousing_process_cost, total_sourcing_cost, total_inbound_warehousing_cost, total_outbound_warehousing_cost, total_transportation_cost, shipment_size, 
                shipment_size_basis, temperature_class, hazardous_goods, mode_type)
        VALUES (src.idCoupa, src.source_name, src.destination_name, src.product_name, src.mode, src.organization_name, src.departing_period_name, src.departing_period_number, src.flow_units, src.flow_weight, 
                src.flow_cubic, src.inbound_warehousing_policy_cost, src.outbound_warehousing_policy_cost, src.transportation_policy_cost, src.sourcing_policy_cost, src.duty_cost, src.intransit_inventory_holding_cost, 
                src.service_hours, src.service_distance, src.CO2, src.cycle_stock, src.replenishment_frequency, src.in_transit_inventory, src.CO2_cost, src.total_cost, src.lead_time_cost, src.arriving_period_name, 
                src.arriving_period_number, src.scenario, src.scenario_id, src.sub_scenario_id, src.sourcing_process_cost, src.transportation_process_cost, src.inbound_warehousing_process_cost, src.outbound_warehousing_process_cost, 
                src.total_sourcing_cost, src.total_inbound_warehousing_cost, src.total_outbound_warehousing_cost, src.total_transportation_cost, src.shipment_size, src.shipment_size_basis, src.temperature_class, src.hazardous_goods, 
                src.mode_type)
        
    WHEN MATCHED THEN
        UPDATE SET
            tgt.mode = src.mode,
            tgt.organization_name = src.organization_name,
            tgt.flow_units = src.flow_units,
            tgt.flow_weight = src.flow_weight,
            tgt.flow_cubic = src.flow_cubic,
            tgt.inbound_warehousing_policy_cost = src.inbound_warehousing_policy_cost,
            tgt.outbound_warehousing_policy_cost = src.outbound_warehousing_policy_cost,
            tgt.transportation_policy_cost = src.transportation_policy_cost,
            tgt.sourcing_policy_cost = src.sourcing_policy_cost,
            tgt.duty_cost = src.duty_cost,
            tgt.intransit_inventory_holding_cost = src.intransit_inventory_holding_cost,
            tgt.service_hours = src.service_hours,
            tgt.service_distance = src.service_distance,
            tgt.CO2 = src.CO2,
            tgt.cycle_stock = src.cycle_stock,
            tgt.replenishment_frequency = src.replenishment_frequency,
            tgt.in_transit_inventory = src.in_transit_inventory,
            tgt.CO2_cost = src.CO2_cost,
            tgt.total_cost = src.total_cost,
            tgt.lead_time_cost = src.lead_time_cost,
            tgt.scenario = src.scenario,
            tgt.sourcing_process_cost = src.sourcing_process_cost,
            tgt.transportation_process_cost = src.transportation_process_cost,
            tgt.inbound_warehousing_process_cost = src.inbound_warehousing_process_cost,
            tgt.outbound_warehousing_process_cost = src.outbound_warehousing_process_cost,
            tgt.total_sourcing_cost = src.total_sourcing_cost,
            tgt.total_inbound_warehousing_cost = src.total_inbound_warehousing_cost,
            tgt.total_outbound_warehousing_cost = src.total_outbound_warehousing_cost,
            tgt.total_transportation_cost = src.total_transportation_cost,
            tgt.shipment_size = src.shipment_size,
            tgt.shipment_size_basis = src.shipment_size_basis,
            tgt.temperature_class = src.temperature_class,
            tgt.hazardous_goods = src.hazardous_goods,
            tgt.mode_type = src.mode_type;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar INTERFACILITY: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_bussinessPlanU
/*
    - Inserta o actualiza registros del plan de negocios de producción en la tabla dbo.bussinessPlanU.
    - Recibe un parámetro tipo tabla (TVP) con la información de producción semanal.
    - Realiza un MERGE contra la tabla destino para insertar nuevos registros o actualizar existentes.
    - Enlaza datos de productos, orígenes y calendario mediante joins.
    - Omite registros con "dias_zafra" igual a 0.
    - Maneja errores con TRY...CATCH para reportar fallos específicos durante la carga.
*/
    @tvp bussinessPlanUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        MERGE dbo.bussinessPlanU AS tgt
        USING 
        (select t1.dias_zafra, t1.id_semana_produccion, t1.fecha_inicio, t1.fecha_fin, t1.cania_molida_diaria, t1.cania_molida_semanal, t1.cania_molida_semanal_acumulada, 
        t1.Produccción_semanal, t1.Produccción_semanal_acumulada, t1.rendimiento_semanal, t1.rendimiento_semanal_acumulado, t1.sitio, t1.plan_negocio, 'CAN_AZUCAR' as producto,
        (select id_productsCatalogU from productsCatalogU where nombre = 'CAN_AZUCAR') as id_catalogo_producto,t2.id_originsCatalogU, t3.id_calendarCatalogU
        from @tvp t1
        left join originsCatalogU t2 on t2.nombre = t1.sitio
        left join calendarCatalogU t3 on t3.fecha = t1.fecha_inicio
        where dias_zafra <> 0)
        AS src
            ON tgt.id_semana_produccion = src.id_semana_produccion
                AND tgt.sitio = src.sitio
                AND tgt.producto = src.producto
                AND tgt.id_catalogo_calendarios = src.id_calendarCatalogU
        
        WHEN NOT MATCHED THEN
            INSERT (dias_zafra, id_semana_produccion, fecha_inicio, fecha_fin, cania_molida_diaria, cania_molida_semanal, cania_molida_semanal_acumulada, Produccción_semanal, Produccción_semanal_acumulada, 
            rendimiento_semanal, rendimiento_semanal_acumulado, sitio, plan_negocio, producto, id_catalogo_producto, id_catalogo_origenes, id_catalogo_calendarios)
            VALUES (src.dias_zafra, src.id_semana_produccion, src.fecha_inicio, src.fecha_fin, src.cania_molida_diaria, src.cania_molida_semanal, src.cania_molida_semanal_acumulada, src.Produccción_semanal, src.Produccción_semanal_acumulada, 
                src.rendimiento_semanal, src.rendimiento_semanal_acumulado, src.sitio, src.plan_negocio, src.producto, src.id_catalogo_producto, src.id_originsCatalogU, src.id_calendarCatalogU)
        
        WHEN MATCHED THEN
            UPDATE SET
                tgt.dias_zafra = src.dias_zafra,
                tgt.fecha_inicio = src.fecha_inicio,
                tgt.fecha_fin = src.fecha_fin,
                tgt.cania_molida_diaria = src.cania_molida_diaria,
                tgt.cania_molida_semanal = src.cania_molida_semanal,
                tgt.cania_molida_semanal_acumulada = src.cania_molida_semanal_acumulada,
                tgt.Produccción_semanal = src.Produccción_semanal,
                tgt.Produccción_semanal_acumulada = src.Produccción_semanal_acumulada,
                tgt.rendimiento_semanal = src.rendimiento_semanal,
                tgt.rendimiento_semanal_acumulado = src.rendimiento_semanal_acumulado,
                tgt.plan_negocio = src.plan_negocio,
                tgt.id_catalogo_producto = src.id_catalogo_producto,
                tgt.id_catalogo_origenes = src.id_originsCatalogU;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Plan de Negocios Z (PRODUCCION): %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_planProduction
    @tvp planProductionTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
    MERGE dbo.planProduction AS tgt
    USING @tvp AS src
        ON tgt.idCoupa = src.idCoupa
        
    WHEN NOT MATCHED THEN

        INSERT (idCoupa, site_name, product_name, organization_name, start_period_name, start_period_no, gross_production_quantity, 
        total_available_production_weight, total_available_production_cubic, production_policy_cost, co2_cost, co2, total_production_cost, 
        scenario, scenario_id, sub_scenario_id, end_period_name, end_period_no, net_production_quantity, byproduct_production_quantity, 
        total_available_production_quantity, bill_of_materials_cost, production_process_cos)
        VALUES (src.idCoupa, src.site_name, src.product_name, src.organization_name, src.start_period_name, src.start_period_no, 
        src.gross_production_quantity, src.total_available_production_weight, src.total_available_production_cubic, 
        src.production_policy_cost, src.co2_cost, src.co2, src.total_production_cost, src.scenario, src.scenario_id, src.sub_scenario_id, 
        src.end_period_name, src.end_period_no, src.net_production_quantity, src.byproduct_production_quantity, 
        src.total_available_production_quantity, src.bill_of_materials_cost, src.production_process_cos)

    WHEN MATCHED THEN
        UPDATE SET
            tgt.site_name = src.site_name,
            tgt.product_name = src.product_name,
            tgt.organization_name = src.organization_name,
            tgt.start_period_name = src.start_period_name,
            tgt.start_period_no = src.start_period_no,
            tgt.gross_production_quantity = src.gross_production_quantity,
            tgt.total_available_production_weight = src.total_available_production_weight,
            tgt.total_available_production_cubic = src.total_available_production_cubic,
            tgt.production_policy_cost = src.production_policy_cost,
            tgt.co2_cost = src.co2_cost,
            tgt.co2 = src.co2,
            tgt.total_production_cost = src.total_production_cost,
            tgt.scenario = src.scenario,
            tgt.scenario_id = src.scenario_id,
            tgt.sub_scenario_id = src.sub_scenario_id,
            tgt.end_period_name = src.end_period_name,
            tgt.end_period_no = src.end_period_no,
            tgt.net_production_quantity = src.net_production_quantity,
            tgt.byproduct_production_quantity = src.byproduct_production_quantity,
            tgt.total_available_production_quantity = src.total_available_production_quantity,
            tgt.bill_of_materials_cost = src.bill_of_materials_cost,
            tgt.production_process_cos = src.production_process_cos
            ;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Plan de Envasado: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_realProductionU
/*
    - Consolida los registros únicos de producción (por combinación de almacen, material y pedido), 
      evitando duplicados y garantizando que la información más reciente quede reflejada en la base.
    - Usa una subconsulta con ROW_NUMBER() para eliminar registros duplicados del TVP.
    - Filtra los registros que tengan valores válidos en las columnas clave (almacen y fe_contab).
    - Utiliza MERGE para comparar los registros del origen (src) con el destino (tgt).
    - Si el registro no existe, se inserta.
    - Si ya existe, se actualizan los campos con la información más reciente.
    - Maneja errores con TRY...CATCH para reportar cualquier fallo durante la ejecución.
*/
    @tvp realProductionUTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        MERGE dbo.realProductionU AS tgt
        USING
            (SELECT t.*
                FROM (
                    SELECT 
                        *,
                        ROW_NUMBER() OVER (
                            PARTITION BY almacen, material, pedido
                            ORDER BY almacen
                        ) AS rn
                    FROM @tvp
                ) AS t
                WHERE rn = 1
                  AND almacen IS NOT NULL 
                  AND fe_contab IS NOT NULL)
            AS src
            ON tgt.almacen = src.almacen
            AND tgt.material = src.material
            AND tgt.pedido = src.pedido
            
        WHEN NOT MATCHED THEN
                INSERT (almacen, fe_contab, documento_material, texto_clase_movimiento, clase_movimiento, texto_material, nombre1, material, centro, cliente, cantidad, unidad_medida_base, cantidad_um_entrada, proveedor, 
                unidad_medida_entrada, importe_mon_local, moneda, fecha_documento, referencia, usuario, lote, texto_cab_documento, valor_venta, pedido_cliente, reparto_pedido_cliente, posicion, orden, centro_coste, pedido)
                VALUES (src.almacen, src.fe_contab, src.documento_material, src.texto_clase_movimiento, src.clase_movimiento, src.texto_material, src.nombre1, src.material, src.centro, src.cliente, src.cantidad, src.unidad_medida_base, src.cantidad_um_entrada, src.proveedor, 
                src.unidad_medida_entrada, src.importe_mon_local, src.moneda, src.fecha_documento, src.referencia, src.usuario, src.lote, src.texto_cab_documento, src.valor_venta, src.pedido_cliente, src.reparto_pedido_cliente, src.posicion, src.orden, src.centro_coste, src.pedido)
        
        WHEN MATCHED THEN
            UPDATE SET
                    tgt.fe_contab = src.fe_contab,
                    tgt.documento_material = src.documento_material,
                    tgt.texto_clase_movimiento = src.texto_clase_movimiento,
                    tgt.clase_movimiento = src.clase_movimiento,
                    tgt.texto_material = src.texto_material,
                    tgt.nombre1 = src.nombre1,
                    tgt.centro = src.centro,
                    tgt.cliente = src.cliente,
                    tgt.cantidad = src.cantidad,
                    tgt.unidad_medida_base = src.unidad_medida_base,
                    tgt.cantidad_um_entrada = src.cantidad_um_entrada,
                    tgt.proveedor = src.proveedor,
                    tgt.unidad_medida_entrada = src.unidad_medida_entrada,
                    tgt.importe_mon_local = src.importe_mon_local,
                    tgt.moneda = src.moneda,
                    tgt.fecha_documento = src.fecha_documento,
                    tgt.referencia = src.referencia,
                    tgt.usuario = src.usuario,
                    tgt.lote = src.lote,
                    tgt.texto_cab_documento = src.texto_cab_documento,
                    tgt.valor_venta = src.valor_venta,
                    tgt.pedido_cliente = src.pedido_cliente,
                    tgt.reparto_pedido_cliente = src.reparto_pedido_cliente,
                    tgt.posicion = src.posicion,
                    tgt.orden = src.orden,
                    tgt.centro_coste = src.centro_coste
                ;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Plan de Envasado: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_accumulatedInventories
/*
    - Inserta o actualiza registros en la tabla dbo.accumulatedInventories a partir de un Table-Valued Parameter (TVP) llamado @tvp, que contiene datos de inventarios acumulados.
    - Utiliza la sentencia MERGE para comparar los datos del TVP contra la tabla destino.
    - Se identifican duplicados en el TVP mediante ROW_NUMBER() y se conserva el primer registro.
    - Si el registro no existe en la tabla destino se inserta.
    - Si el registro ya existe se actualizan las columnas relevantes.
    - Maneja errores mediante TRY/CATCH para capturar y reportar problemas durante la ejecución.
*/
    @tvp accumulatedInventoriesTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        MERGE dbo.accumulatedInventories AS tgt
        USING 
            (SELECT t.bodega,
                t.almacen,
                t.material,
                t.presentacion,
                t.lote,
                t.fecha_descarga,
                t.tipo_de_inventario,
                t.inventario_ton
            FROM (
                SELECT *,
                       ROW_NUMBER() OVER (PARTITION BY almacen, material, fecha_descarga, tipo_de_inventario ORDER BY almacen DESC) AS rn
                FROM @tvp) AS t
            WHERE rn = 1) 
            AS src
            ON tgt.almacen = src.almacen
            AND tgt.material = src.material
            AND tgt.fecha_descarga = src.fecha_descarga
            AND tgt.tipo_de_inventario = src.tipo_de_inventario
            
        WHEN NOT MATCHED THEN
            INSERT (bodega, almacen, material, presentacion, lote, fecha_descarga, tipo_de_inventario, inventario_ton)
            VALUES (src.bodega, src.almacen, src.material, src.presentacion, src.lote, src.fecha_descarga, src.tipo_de_inventario, src.inventario_ton)
        
        WHEN MATCHED THEN
            UPDATE SET
                tgt.bodega = src.bodega,
                tgt.presentacion = src.presentacion,
                tgt.lote = src.lote,
                tgt.inventario_ton = src.inventario_ton
                ;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Concentrado de inventarios: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_storagePlan
/*
    - Inserta o actualiza información del plan de almacenamiento (storage plan) en la tabla dbo.storagePlan a partir de un TVP @tvp.
    - Emplea la instrucción MERGE para insertar o actualizar registros según coincidencias 
      en los campos idCoupa, period_name y period_no.
    - Cuando no existe un registro en destino, se inserta un nuevo registro con todos los campos.
    - Cuando ya existe, se actualizan los valores con la información más reciente.
    - Se utiliza transacción explícita (BEGIN TRAN / COMMIT TRAN) para asegurar consistencia.
    - TRY/CATCH maneja errores y revierte la transacción en caso de fallo.
*/
    @tvp storagePlanTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;
            
            MERGE dbo.storagePlan AS tgt
            USING @tvp AS src
                ON tgt.idCoupa = src.idCoupa
                AND tgt.period_name = src.period_name
                AND tgt.period_no = src.period_no

            WHEN NOT MATCHED THEN
                INSERT (idCoupa, site_name, product_name, organization_name, period_name, pre_build_inventory, cycle_stock, turn_estimated_inventory, total_inventory, total_inv_holding_cost, total_ending_inventory, total_ending_inv_holding_cost, 
                        scenario, scenario_ID, sub_Scenario_ID, work_in_progress_inventory, period_no, safety_inventory, transportation_safety_stock, transportation_safety_stock_cost, scheduled_receipt, excess_inventory)
                VALUES (src.idCoupa, src.site_name, src.product_name, src.organization_name, src.period_name, src.pre_build_inventory, src.cycle_stock, src.turn_estimated_inventory, src.total_inventory, src.total_inv_holding_cost, 
                src.total_ending_inventory, src.total_ending_inv_holding_cost, src.scenario, src.scenario_ID, src.sub_Scenario_ID, src.work_in_progress_inventory, src.period_no, src.safety_inventory, src.transportation_safety_stock, 
                src.transportation_safety_stock_cost, src.scheduled_receipt, src.excess_inventory)
        
            WHEN MATCHED THEN
                UPDATE SET
                tgt.site_name = src.site_name,
                tgt.product_name = src.product_name,
                tgt.organization_name = src.organization_name,
                tgt.pre_build_inventory = src.pre_build_inventory,
                tgt.cycle_stock = src.cycle_stock,
                tgt.turn_estimated_inventory = src.turn_estimated_inventory,
                tgt.total_inventory = src.total_inventory,
                tgt.total_inv_holding_cost = src.total_inv_holding_cost,
                tgt.total_ending_inventory = src.total_ending_inventory,
                tgt.total_ending_inv_holding_cost = src.total_ending_inv_holding_cost,
                tgt.scenario = src.scenario,
                tgt.scenario_ID = src.scenario_ID,
                tgt.sub_Scenario_ID = src.sub_Scenario_ID,
                tgt.work_in_progress_inventory = src.work_in_progress_inventory,
                tgt.safety_inventory = src.safety_inventory,
                tgt.transportation_safety_stock = src.transportation_safety_stock,
                tgt.transportation_safety_stock_cost = src.transportation_safety_stock_cost,
                tgt.scheduled_receipt = src.scheduled_receipt,
                tgt.excess_inventory = src.excess_inventory
                ;
            
        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar Inventory: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_currencyConversionTVP
/*
    - Inserta o actualiza los tipos de cambio (peso-dólar) en la tabla dbo.currencyConversion a partir de un TVP @tvp.
    - Realiza un MERGE para comparar las fechas de tipo de cambio entre la tabla destino
      y el TVP.
    - Si la fecha no existe, se inserta un nuevo registro.
    - Si ya existe, se actualizan los valores de peso y dólar.
    - Incluye manejo transaccional y control de errores para garantizar consistencia.
*/
    @tvp currencyConversionTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;
            
            MERGE dbo.currencyConversion AS tgt
            USING @tvp AS src
                ON tgt.fecha = src.fecha
            WHEN NOT MATCHED THEN
                INSERT (peso, dolar, fecha)
                VALUES (src.peso, src.dolar, src.fecha)
            WHEN MATCHED THEN
                UPDATE SET
                tgt.peso = src.peso,
                tgt.dolar = src.dolar
                ;
            
        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar CustomerS Flow: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_insert_data_invoicedExpenses
/*
    - Inserta o actualiza gastos facturados en la tabla dbo.invoicedExpenses a partir de un TVP @tvp que contiene datos provenientes de hojas de entrada o pedidos.
    - Utiliza MERGE para comparar registros basándose en id_hoja_de_entrada, usuario_gasto,
      usuario_pedido y pedido.
    - Si no existe el registro se inserta uno nuevo.
    - Si existe se actualizan múltiples campos relacionados con montos, cantidades, 
      proveedores, centros de costo, etc.
    - Incluye control transaccional para mantener la integridad de los datos.
    - Captura y reporta errores mediante TRY/CATCH.
*/
    @tvp invoicedExpensesTVP READONLY
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;
            
            MERGE dbo.invoicedExpenses AS tgt
            USING @tvp AS src
                ON tgt.id_hoja_de_entrada = src.id_hoja_de_entrada
                AND tgt.usuario_gasto = src.usuario_gasto
                AND tgt.usuario_pedido = src.usuario_pedido
                AND tgt.pedido = src.pedido

            WHEN NOT MATCHED THEN
                INSERT (st, id_hoja_de_entrada, usuario_gasto, fecha_hoja_de_entrada, texto_breve, monto, cantidad, um_cantidad, costo_por_peso, cantidad_solicitada, um_medida, valor_total, peso, um_peso, moneda, usuario_pedido, 
                cl_documento_compras, pedido, posicion, fecha_pedido, grupo_de_compras, id_proveedor, descripcion_proveedor, indicador_de_borrado, centro, centro_gestor, centro_de_costos, almacen, denominacion_almacen, pospre, 
                cuenta_mayor, descripcion_cuenta_mayor, referencia, n_de_transporte)
                VALUES (src.st, src.id_hoja_de_entrada, src.usuario_gasto, src.fecha_hoja_de_entrada, src.texto_breve, src.monto, src.cantidad, src.um_cantidad, src.costo_por_peso, src.cantidad_solicitada, src.um_medida, src.valor_total, 
                src.peso, src.um_peso, src.moneda, src.usuario_pedido, src.cl_documento_compras, src.pedido, src.posicion, src.fecha_pedido, src.grupo_de_compras, src.id_proveedor, src.descripcion_proveedor, src.indicador_de_borrado, 
                src.centro, src.centro_gestor, src.centro_de_costos, src.almacen, src.denominacion_almacen, src.pospre, src.cuenta_mayor, src.descripcion_cuenta_mayor, src.referencia, src.n_de_transporte)
        
            WHEN MATCHED THEN
                UPDATE SET
                tgt.st = src.st,
                tgt.fecha_hoja_de_entrada = src.fecha_hoja_de_entrada,
                tgt.texto_breve = src.texto_breve,
                tgt.monto = src.monto,
                tgt.cantidad = src.cantidad,
                tgt.um_cantidad = src.um_cantidad,
                tgt.costo_por_peso = src.costo_por_peso,
                tgt.cantidad_solicitada = src.cantidad_solicitada,
                tgt.um_medida = src.um_medida,
                tgt.valor_total = src.valor_total,
                tgt.peso = src.peso,
                tgt.um_peso = src.um_peso,
                tgt.moneda = src.moneda,
                tgt.cl_documento_compras = src.cl_documento_compras,
                tgt.posicion = src.posicion,
                tgt.fecha_pedido = src.fecha_pedido,
                tgt.grupo_de_compras = src.grupo_de_compras,
                tgt.id_proveedor = src.id_proveedor,
                tgt.descripcion_proveedor = src.descripcion_proveedor,
                tgt.indicador_de_borrado = src.indicador_de_borrado,
                tgt.centro = src.centro,
                tgt.centro_gestor = src.centro_gestor,
                tgt.centro_de_costos = src.centro_de_costos,
                tgt.almacen = src.almacen,
                tgt.denominacion_almacen = src.denominacion_almacen,
                tgt.pospre = src.pospre,
                tgt.cuenta_mayor = src.cuenta_mayor,
                tgt.descripcion_cuenta_mayor = src.descripcion_cuenta_mayor,
                tgt.referencia = src.referencia,
                tgt.n_de_transporte = src.n_de_transporte;
            
        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR('Error al procesar CustomerS Flow: %s', 16, 1, @ErrorMessage);
    END CATCH;
END;
GO
