/*
======================================================================================================================
Script general de creación de tablas y TVP

======================================================================================================================

Elaborado por: JOSE CARLOS JOAQUIN VAZQUEZ - TESIS IT & AUTOMATION
Fecha: 31/10/2025

Modificado por: 
Fecha: 
Motivo: 
======================================================================================================================
*/

--Se eliminan los SP que existan y que utilizan las tvp para poder actualizarlas

DROP PROCEDURE IF EXISTS sp_insert_data_calendarCatalogU
DROP PROCEDURE IF EXISTS sp_insert_data_destinationsCatalogU
DROP PROCEDURE IF EXISTS sp_insert_data_originsCatalogU
DROP PROCEDURE IF EXISTS sp_insert_data_productsCatalogU
DROP PROCEDURE IF EXISTS sp_insert_data_carrierCatalogU
DROP PROCEDURE IF EXISTS sp_insert_data_sapMovements
DROP PROCEDURE IF EXISTS sp_insert_data_customersMovementsU
DROP PROCEDURE IF EXISTS sp_insert_data_warehouseMovementsU
DROP PROCEDURE IF EXISTS sp_insert_data_salesPlanU
DROP PROCEDURE IF EXISTS sp_insert_data_customersFlow
DROP PROCEDURE IF EXISTS sp_insert_data_warehousesFlow
DROP PROCEDURE IF EXISTS sp_insert_data_bussinessPlanU
DROP PROCEDURE IF EXISTS sp_insert_data_planProduction
DROP PROCEDURE IF EXISTS sp_insert_data_realProductionU
DROP PROCEDURE IF EXISTS sp_insert_accumulatedInventories
DROP PROCEDURE IF EXISTS sp_insert_data_storagePlan
DROP PROCEDURE IF EXISTS sp_insert_data_currencyConversionTVP
DROP PROCEDURE IF EXISTS sp_insert_data_invoicedExpenses

--  **********  Creación de las tablas para los diferentes catalogos    **********
-- Catalogo de Calendarios
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'calendarCatalogU' AND TYPE = 'U')
BEGIN
    DROP TABLE calendarCatalogU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'calendarCatalogU' AND TYPE = 'U')
BEGIN
    CREATE TABLE calendarCatalogU
    (
        [id_calendarCatalogU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [fecha] DATE NULL,
        [id_periodo_anio_mes] INT NULL,
        [periodo_anio_mes] VARCHAR(50) NULL,
        [id_periodo_anio_semana] INT NULL,
        [periodo_anio_semana] VARCHAR(50) NULL,
        [dias_por_mes] INT NULL,
        [dias_por_semana] INT NULL,
        [zafra] INT NULL,
        [id_zafra] INT NULL,
    ) ON [PRIMARY]
END
GO

-- TVP de Calendarios
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'calendarCatalogUTVP')
BEGIN
    DROP TYPE calendarCatalogUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'calendarCatalogUTVP')
BEGIN
    CREATE TYPE calendarCatalogUTVP AS TABLE
    (
        [fecha] DATETIME NULL,
        [id_periodo_anio_mes_r] VARCHAR(100) NULL,
        [periodo_anio_mes_r] VARCHAR(100) NULL,
        [id_periodo_anio_semana_r] VARCHAR(100) NULL,
        [periodo_anio_semana_r] VARCHAR(100) NULL,
        [dias_por_mes_r] VARCHAR(100) NULL,
        [dias_por_semana_r] VARCHAR(100) NULL,
        [id_periodo_anio_mes] INT NOT NULL,
        [periodo_anio_mes] VARCHAR(50) NOT NULL,
        [id_periodo_anio_semana] INT NOT NULL,
        [periodo_anio_semana] VARCHAR(50) NULL,
        [dias_por_mes] INT NULL,
        [dias_por_semana] INT NULL,
        [zafra] INT NULL,
        [id_zafra] INT NULL
    )
END
GO

-- Catalogo de Destinos
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'destinationsCatalogU' AND TYPE = 'U')
BEGIN
    DROP TABLE destinationsCatalogU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'destinationsCatalogU' AND TYPE = 'U')
BEGIN
    CREATE TABLE destinationsCatalogU
    (
        [id_destinationsCatalogU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [nombre] VARCHAR(200) NOT NULL,
        [latitud] DECIMAL(25,15) NULL,
        [longitud] DECIMAL(25,15) NULL,
        [grupo_destino] VARCHAR(30) NULL,
        [estado] VARCHAR(100) NULL,
        [zona] VARCHAR(100) NULL,
        [nombre_corto] VARCHAR(100) NULL,
        [nombre_planta] VARCHAR(100) NULL,
        [id_grupo_destino] INT NULL,
        [mercado] VARCHAR(100) NULL,
        [nombre_PDP] VARCHAR(100) NULL,
        [nombre_sap] VARCHAR(400) NULL,
        [nombre_ventas] VARCHAR(400) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de Destinos
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'destinationsCatalogUTVP')
BEGIN
    DROP TYPE destinationsCatalogUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'destinationsCatalogUTVP')
BEGIN
    CREATE TYPE destinationsCatalogUTVP AS TABLE
    (
        [nombre] VARCHAR(200) NOT NULL,
        [latitud] DECIMAL(25,15) NULL,
        [longitud] DECIMAL(25,15) NULL,
        [grupo_destino] VARCHAR(30) NULL,
        [estado] VARCHAR(100) NULL,
        [zona] VARCHAR(100) NULL,
        [nombre_corto] VARCHAR(100) NULL,
        [nombre_planta] VARCHAR(100) NULL,
        [id_grupo_destino] INT NULL,
        [mercado] VARCHAR(100) NULL,
        [nombre_PDP] VARCHAR(100) NULL,
        [nombre_sap] VARCHAR(400) NULL,
        [nombre_ventas] VARCHAR(400) NULL
    )
END
GO

-- Catalogo de Origenes
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'originsCatalogU' AND TYPE = 'U')
BEGIN
    DROP TABLE originsCatalogU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'originsCatalogU' AND TYPE = 'U')
BEGIN
    CREATE TABLE originsCatalogU
    (
        [id_originsCatalogU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [nombre] VARCHAR(30) NOT NULL,
        [latitud] DECIMAL(18,10) NULL,
        [longitud] DECIMAL(18,10) NULL,
        [grupo_destino] VARCHAR(30) NULL,
        [estado] VARCHAR(100) NULL,
        [zona] VARCHAR(100) NULL,
        [nombre_corto] VARCHAR(100) NULL,
        [nombre_planta] VARCHAR(100) NULL,
        [nombre_PDP] VARCHAR(100) NULL,
        [nombre_sap] VARCHAR(100) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de Origenes
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'originsCatalogUTVP')
BEGIN
    DROP TYPE originsCatalogUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'originsCatalogUTVP')
BEGIN
    CREATE TYPE originsCatalogUTVP AS TABLE
    (
        [nombre] VARCHAR(30) NOT NULL,
        [latitud] DECIMAL(18,10) NULL,
        [longitud] DECIMAL(18,10) NULL,
        [grupo_destino] VARCHAR(30) NULL,
        [estado] VARCHAR(100) NULL,
        [zona] VARCHAR(100) NULL,
        [nombre_corto] VARCHAR(100) NULL,
        [nombre_planta] VARCHAR(100) NULL,
        [nombre_PDP] VARCHAR(100) NULL,
        [nombre_sap] VARCHAR(100) NULL
    )
END
GO

-- Catalogo de Productos
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'productsCatalogU' AND TYPE = 'U')
BEGIN
    DROP TABLE productsCatalogU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'productsCatalogU' AND TYPE = 'U')
BEGIN
    CREATE TABLE productsCatalogU
    (
        [id_productsCatalogU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [nombre] VARCHAR(100),
        [id_producto] INT,
        [grupo_producto] VARCHAR(100),
        [peso_unitario_ton] DECIMAL(18,6),
        [volumen_unitario_m3] DECIMAL(18,6),
        [cantidad_por_tonelada_pza_ton] DECIMAL(20,15),
        [material_SAP] INT,
        [material_plan_ventas] VARCHAR(200)
    ) ON [PRIMARY]
END
GO

-- TVP de Productos
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'productsCatalogUTVP')
BEGIN
    DROP TYPE productsCatalogUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'productsCatalogUTVP')
BEGIN
    CREATE TYPE productsCatalogUTVP AS TABLE
    (
        [nombre] VARCHAR(100),
        [id_producto] INT,
        [grupo_producto] VARCHAR(100),
        [peso_unitario_ton] DECIMAL(18,6),
        [volumen_unitario_m3] DECIMAL(18,6),
        [cantidad_por_tonelada_pza_ton] DECIMAL(20,15),
        [material_SAP] INT,
        [material_plan_ventas] VARCHAR(200)
    );
END
GO
-- Catalogo de Transportistas
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'carrierCatalogUTVP')
BEGIN
    DROP TYPE carrierCatalogUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'carrierCatalogUTVP')
BEGIN
    CREATE TYPE carrierCatalogUTVP AS TABLE
    (
        [nombre] VARCHAR(200) NULL,
        [modo] VARCHAR(200) NULL,
        [id_transporte_PDP] BIGINT NULL,
        [id_tranporte_SAP] BIGINT NULL
    )
END
GO

-- TVP de Transportistas
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'carrierCatalogU' AND TYPE = 'U')
BEGIN
    DROP TABLE carrierCatalogU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'carrierCatalogU' AND TYPE = 'U')
BEGIN
    CREATE TABLE carrierCatalogU
    (
        [id_carrierCatalogU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [nombre] VARCHAR(200) NULL,
        [modo] VARCHAR(200) NULL,
        [id_transporte_PDP] BIGINT NULL,
        [id_tranporte_SAP] BIGINT NULL
    ) ON [PRIMARY]
END
GO

-- **********   Creación de tablas para el Indicador Plan de ventas **********
-- Tabla de movimientos SAP
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'sapMovements' AND TYPE = 'U')
BEGIN
    DROP TABLE sapMovements
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'sapMovements' AND TYPE = 'U')
BEGIN
    CREATE TABLE sapMovements
    (
        [id_sapMovements] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [fe_contab] DATE NOT NULL,
        [referencia] BIGINT NULL,
        [ruta] VARCHAR(10) NULL,
        [ruta_descripcion] VARCHAR(100) NULL,
        [entrega] BIGINT NULL,
        [transporte] BIGINT NULL,
        [material] BIGINT NULL,
        [talon] VARCHAR(100) NULL,
        [general] VARCHAR(100) NULL,
        [licenc] VARCHAR(30) NULL,
        [marca] VARCHAR(100) NULL,
        [operador] VARCHAR(100) NULL,
        [placas] VARCHAR(100) NULL,
        [sellos] VARCHAR(300) NULL,
        [zafra] VARCHAR(30) NULL,
        [signatur] VARCHAR(100) NULL,
        [centro] VARCHAR(100) NULL,
        [almacen_numero] INT NULL,
        [almacen_desc] VARCHAR(100) NULL,
        [cantidadalmacen] DECIMAL(18,6) NULL,
        [cliente] VARCHAR(100) NULL,
        [cliente_direccion] VARCHAR(100) NULL,
        [destino] VARCHAR(100) NULL,
        [entreganombre1] VARCHAR(100) NULL,
        [entreganombre2] VARCHAR(100) NULL,
        [entregacalle] VARCHAR(100) NULL,
        [entregacp] VARCHAR(10) NULL,
        [entregapoblacion] VARCHAR(100) NULL,
        [destinatario] VARCHAR(50) NULL,
        [lote] VARCHAR(15) NULL,
        [idtransportista] BIGINT NULL,
        [transportista] VARCHAR(100) NULL,
        [facturaintercompania] VARCHAR(100) NULL,
        [pendfactintercomp] VARCHAR(100) NULL,
        [orgventas] CHAR(6) NULL,
        [planentregas] BIGINT NULL,
        [pedido] BIGINT NULL,
        [clase] CHAR(6) NULL,
        [importeml] DECIMAL(18,6) NULL,
        [grupo_clase] VARCHAR(10) NULL,
        [anio_lote] VARCHAR(10)NULL,
        [canal] INT NULL,
        [motivo] CHAR(8) NULL,
        [desc_motivo] VARCHAR(200) NULL,
        [importe] DECIMAL(15,2) NULL,
        [unid] VARCHAR(200) NULL,
        [mon] CHAR(8) NULL,
        [por] INT NULL,
        [um] CHAR(10) NULL,
        [X] VARCHAR(15) NULL,
        [tarifa] DECIMAL(15,2) NULL
    ) ON [PRIMARY]
END
GO

IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'sapMovementsTVP')
BEGIN
    DROP TYPE sapMovementsTVP
END
GO

-- TVP de movimientos SAP
IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'sapMovementsTVP')
BEGIN
    CREATE TYPE sapMovementsTVP AS TABLE
    (
        [fe_contab] DATE NULL,
        [referencia] BIGINT NULL,
        [ruta] VARCHAR(10) NULL,
        [ruta_descripcion] VARCHAR(100) NULL,
        [entrega] BIGINT NULL,
        [transporte] BIGINT NULL,
        [material] BIGINT NULL,
        [talon] VARCHAR(100) NULL,
        [general] VARCHAR(100) NULL,
        [licenc] VARCHAR(30) NULL,
        [marca] VARCHAR(100) NULL,
        [operador] VARCHAR(100) NULL,
        [placas] VARCHAR(100) NULL,
        [sellos] VARCHAR(300) NULL,
        [zafra] VARCHAR(30) NULL,
        [signatur] VARCHAR(100) NULL,
        [centro] VARCHAR(100) NULL,
        [almacen_numero] INT NULL,
        [almacen_desc] VARCHAR(100) NULL,
        [cantidadalmacen] DECIMAL(18,6) NULL,
        [cliente] VARCHAR(100) NULL,
        [cliente_direccion] VARCHAR(100) NULL,
        [destino] VARCHAR(100) NULL,
        [entreganombre1] VARCHAR(100) NULL,
        [entreganombre2] VARCHAR(100) NULL,
        [entregacalle] VARCHAR(100) NULL,
        [entregacp] VARCHAR(10) NULL,
        [entregapoblacion] VARCHAR(100) NULL,
        [destinatario] VARCHAR(50) NULL,
        [lote] VARCHAR(15) NULL,
        [idtransportista] BIGINT NULL,
        [transportista] VARCHAR(100) NULL,
        [facturaintercompania] VARCHAR(100) NULL,
        [pendfactintercomp] VARCHAR(100) NULL,
        [orgventas] CHAR(6) NULL,
        [planentregas] BIGINT NULL,
        [pedido] BIGINT NULL,
        [clase] CHAR(6) NULL,
        [importeml] DECIMAL(18,6) NULL,
        [canal] INT NULL,
        [motivo] CHAR(8) NULL,
        [desc_motivo] VARCHAR(200) NULL,
        [importe] DECIMAL(15,2) NULL,
        [unid] VARCHAR(200) NULL,
        [mon] CHAR(8) NULL,
        [por] INT NULL,
        [um] CHAR(10) NULL 
    )
END
GO

-- Tabla de movimientos entre clientes (PDP)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'customersMovementsU' AND TYPE = 'U')
BEGIN
    DROP TABLE customersMovementsU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'customersMovementsU' AND TYPE = 'U')
BEGIN
    CREATE TABLE customersMovementsU
    (
        [id_customersMovementsU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [clave] VARCHAR(100) NULL,
        [estatus] INT NULL,
        [destinationConfirm] VARCHAR(30) NULL,
        [statusFactura] VARCHAR(100) NULL,
        [statusConfirm] INT NULL,
        [statusConfirmAlmacen] INT NULL,
        [entrega] INT NULL,
        [toneladas] DECIMAL(18,6) NULL,
        [claseentrega] CHAR(8) NULL,
        [solicitante] INT NULL,
        [solicitante_desc] VARCHAR(300) NULL,
        [destino] VARCHAR(600) NULL,
        [nodestino] INT NULL,
        [destinatario] INT NULL,
        [destinatario_desc] VARCHAR(400) NULL,
        [numtransportista] VARCHAR(800) NULL,
        [transportista] VARCHAR(800) NULL,
        [centro] INT NULL,
        [centrodestino] INT NULL,
        [almacen] INT NULL,
        [almacendestino] INT NULL,
        [almacendestino_desc] VARCHAR(100) NULL,
        [almacen_origen] VARCHAR(100) NULL,
        [pto_recp_exp] VARCHAR(200) NULL,
        [orgventas] CHAR(10) NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(15) NULL,
        [material] INT NULL,
        [pedidotercero] INT NULL,
        [ruta] CHAR(10) NULL,
        [sellos] VARCHAR(800) NULL,
        [operador] VARCHAR(800) NULL,
        [placas] VARCHAR(300) NULL,
        [talon] VARCHAR(300) NULL,
        [generales] VARCHAR(300) NULL,
        [fechaprogramada] DATETIME  NULL,
        [fechaplanificada] DATETIME NULL,
        [fechacreacion] DATETIME NULL,
        [fechaactualizacion] DATETIME NULL,
        [fechadecarga] DATETIME NULL,
        [transportistatmporiginal] VARCHAR(800) NULL,
        [transportistatmp] VARCHAR(800) NULL,
        [confirm] INT NULL,
        [tipocliente] VARCHAR(100) NULL,
        [userUpdated] VARCHAR(300) NULL,
        [destino_corto] VARCHAR(200) NULL,
        [almacen_corto] VARCHAR(50) NULL,
        [almacendestino_corto] VARCHAR(100) NULL,
        [dtfechaprogramada] DATETIME NULL,
        [dtfechaplanificada] DATETIME NULL,
        [dtfechacreacion] DATETIME NULL,
        [dtfechaactualizacion] DATETIME NULL,
        [dtfechadecarga] DATETIME NULL,
        [dtfechaconfirm] DATETIME NULL,
        [orden_compra] VARCHAR(300) NULL,
        [dateCreated] DATETIME NULL,
        [dateUpdated] DATETIME NULL,
        [valor] INT NULL,
        [linea] VARCHAR(500) NULL,
        [hasFilesPiasa] INT NULL,
        [fechaconfirm] DATE NULL,
        [dtfechaorigenentrada] DATETIME NULL,
        [dtfechaorigensalida] DATETIME NULL,
        [fechaorigenentrada] VARCHAR(50) NULL,
        [fechaorigensalida] VARCHAR(50) NULL,
        [calidad_canalesno] INT NULL,
        [calidad_canalessi] INT NULL,
        [calidad_cubiertano] INT NULL,
        [calidad_cubiertasi] INT NULL,
        [calidad_dtfechachecklistprecargacalidad] DATETIME NULL,
        [calidad_fechachecklistprecargacalidad] VARCHAR(50) NULL,
        [calidad_filtracionno] INT NULL,
        [calidad_filtracionsi] INT NULL,
        [calidad_fugasno] INT NULL,
        [calidad_fugassi] INT NULL,
        [calidad_fumigacionno] INT NULL,
        [calidad_fumigacionsi] INT NULL,
        [calidad_limpiezano] INT NULL,
        [calidad_limpiezasi] INT NULL,
        [calidad_mohono] INT NULL,
        [calidad_mohosi] INT NULL,
        [calidad_numero_de_revisiones] INT NULL,
        [calidad_objetossi] INT NULL,
        [calidad_olorno] INT NULL,
        [calidad_olorsi] INT NULL,
        [calidad_plagano] INT NULL,
        [calidad_plagasi] INT NULL,
        [calidad_puertasno] INT NULL,
        [calidad_puertassi] INT NULL,
        [calidad_statuschecklistprecarga] VARCHAR(50) NULL,
        [calidad_tipotransporte] VARCHAR(50) NULL,
        [calidad_certificadofumigacion] VARCHAR(400) NULL,
        [calidad_objectosno] INT NULL,
        [calidad_observaciones] VARCHAR(300) NULL,
        [bascula_dtfechaentrada] DATETIME NULL,
        [bascula_dtfechasalida] DATETIME NULL,
        [bascula_fechaentrada] VARCHAR(100) NULL,
        [bascula_fechasalida] VARCHAR(100) NULL,
        [bascula_pesoentrada] VARCHAR(100) NULL,
        [bascula_pesoneto] VARCHAR(100) NULL,
        [bascula_pesosalida] VARCHAR(100) NULL,
        [bascula_ticket] VARCHAR(100) NULL,
        [almacenDeEntrada] INT NULL,
        [calidad_revisor] VARCHAR(50) NULL,
        [almacenDeSalida] INT NULL,
        [configReglas] VARCHAR(100) NULL,
        [logSendInventoryEntryToSAP] VARCHAR(100) NULL,
        [logSendInventoryExitToSAP] VARCHAR(100) NULL,
        [checklistPoscarga] VARCHAR(100) NULL,
        [foliosPWH] VARCHAR(100) NULL,
        [certificatesDates] VARCHAR(100) NULL,
        [correostatus] VARCHAR(100) NULL,
        [canalDeDistribucion] INT NULL,
        [sector] INT NULL,
        [dtfechadestinoentrada] VARCHAR(100) NULL,
        [dtfechadestinosalida] VARCHAR(100) NULL,
        [fechadestinoentrada] VARCHAR(100) NULL,
        [fechadestinosalida] VARCHAR(100) NULL,
        [entryInventory] VARCHAR(30) NULL,
        [hasEvidenceParcial] VARCHAR(30) NULL,
        [certificateStatus] VARCHAR(30) NULL,
        [dtfechaEnvioCalidad] VARCHAR(100) NULL,
        [fechaEnvioCalidad] VARCHAR(100) NULL,
        [statusLiberacion] VARCHAR(50) NULL,
        [statusSendInventoryEntryToSAP] VARCHAR(30) NULL,
        [dtfechaLiberacion] VARCHAR(100) NULL,
        [fechaLiberacion] VARCHAR(100) NULL,
        [fechaSubidaCT] VARCHAR(100) NULL,
        [numeconomico] VARCHAR(200) NULL,
        [usersResetLog] VARCHAR(200) NULL,
        [sacos] VARCHAR(200) NULL,
        [dtfechaEnvioMESAPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaDespachoMESAPWH] VARCHAR(200) NULL,
        [fechaEnvioMESAPWH] VARCHAR(200) NULL,
        [fechaFinCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteMESAPWH] VARCHAR(200) NULL,
        [fechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaRegistroMESAPWH] VARCHAR(200) NULL,
        [listaBodegasBancos] VARCHAR(200) NULL,
        [checklistposcarga_valido] VARCHAR(200) NULL,
        [dtfechaChecklistPoscarga] VARCHAR(200) NULL,
        [fechachecklistpostcarga] VARCHAR(200) NULL,
        [sellosPWH] VARCHAR(200) NULL,
        [dtfechaDespachoOPWH] VARCHAR(200) NULL,
        [dtfechaEnvioSAOPWH] VARCHAR(200) NULL,
        [dtfechaInicioCargaOPWH] VARCHAR(200) NULL,
        [dtfechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaOPWH] VARCHAR(200) NULL,
        [dtfechaRegistroOPWH] VARCHAR(200) NULL,
        [fechaDespachoOPWH] VARCHAR(200) NULL,
        [fechaEnvioSAOPWH] VARCHAR(200) NULL,
        [fechaInicioCargaOPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [fechaPlanificadaOPWH] VARCHAR(200) NULL,
        [fechaRegistroOPWH] VARCHAR(200) NULL,
        [dtfechaValidacionCalidad] VARCHAR(200) NULL,
        [fechaValidacionCalidad] VARCHAR(200) NULL,
        [statusSendInventoryExitToSAP] VARCHAR(30) NULL,
        [calidad_escalerano] VARCHAR(200) NULL,
        [calidad_escalerasi] VARCHAR(200) NULL,
        [calidad_materialajenono] VARCHAR(200) NULL,
        [calidad_materialajenosi] VARCHAR(200) NULL,
        [calidad_rejillaproteccionno] VARCHAR(200) NULL,
        [calidad_rejillaproteccionsi] VARCHAR(200) NULL,
        [calidad_tanqueno] VARCHAR(200) NULL,
        [calidad_tanquesi] VARCHAR(200) NULL,
        [calidad_taparegistrono] VARCHAR(200) NULL,
        [calidad_taparegistrosi] VARCHAR(200) NULL,
        [calidad_tractorlibreno] VARCHAR(200) NULL,
        [calidad_tractorlibresi] VARCHAR(200) NULL,
        [calidad_valvuladescargano] VARCHAR(200) NULL,
        [calidad_valvuladescargasi] VARCHAR(200) NULL,
        [docsFromPWH] VARCHAR(100) NULL,
        [dtfechaPoscargaOPWH] VARCHAR(200) NULL,
        [fechaPoscargaOPWH] VARCHAR(200) NULL,
        [listaBodegasBancosEntrada] VARCHAR(100) NULL,
        [packingType] VARCHAR(100),
        [checklistDescarga] VARCHAR(200) NULL,
        [entradaparcial] VARCHAR(200) NULL,
        [toneladasparciales] DECIMAL(18,6) NULL,
        [reasignacion] VARCHAR(200) NULL,
        [ManualRelease] VARCHAR(200) NULL,
        [idMR] VARCHAR(200) NULL,
        [dateMR] VARCHAR(200) NULL,
        [nameMR] VARCHAR(200) NULL,
        [roleMR] VARCHAR(200) NULL,
        [calidad_alergenosno] VARCHAR(200) NULL,
        [calidad_alergenossi] VARCHAR(200) NULL,
        [calidad_objetosno] INT NULL,
        [idBanco] VARCHAR(200) NULL,
        [idBodega]  VARCHAR(200) NULL,
        [nombreBanco] VARCHAR(100) NULL,
        [nombreBodega]  VARCHAR(100) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de movimientos entre Clientes (PDP)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'customersMovementsUTVP')
BEGIN
    DROP TYPE customersMovementsUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'customersMovementsUTVP')
BEGIN
    CREATE TYPE customersMovementsUTVP AS TABLE
    (
        [clave] VARCHAR(100) NULL,
        [estatus] INT NULL,
        [destinationConfirm] VARCHAR(30) NULL,
        [statusFactura] VARCHAR(100) NULL,
        [statusConfirm] INT NULL,
        [statusConfirmAlmacen] INT NULL,
        [entrega] INT NULL,
        [toneladas] DECIMAL(18,6) NULL,
        [claseentrega] CHAR(8) NULL,
        [solicitante] INT NULL,
        [solicitante_desc] VARCHAR(300) NULL,
        [destino] VARCHAR(600) NULL,
        [nodestino] INT NULL,
        [destinatario] INT NULL,
        [destinatario_desc] VARCHAR(400) NULL,
        [numtransportista] VARCHAR(800) NULL,
        [transportista] VARCHAR(800) NULL,
        [centro] INT NULL,
        [centrodestino] INT NULL,
        [almacen] INT NULL,
        [almacendestino] INT NULL,
        [almacendestino_desc] VARCHAR(100) NULL,
        [almacen_origen] VARCHAR(100) NULL,
        [pto_recp_exp] VARCHAR(200) NULL,
        [orgventas] CHAR(10) NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(15) NULL,
        [material] INT NULL,
        [pedidotercero] INT NULL,
        [ruta] CHAR(10) NULL,
        [sellos] VARCHAR(800) NULL,
        [operador] VARCHAR(800) NULL,
        [placas] VARCHAR(300) NULL,
        [talon] VARCHAR(300) NULL,
        [generales] VARCHAR(300) NULL,
        [fechaprogramada] VARCHAR(100)  NULL,
        [fechaplanificada] VARCHAR(100) NULL,
        [fechacreacion] VARCHAR(100) NULL,
        [fechaactualizacion] VARCHAR(100) NULL,
        [fechadecarga] VARCHAR(100) NULL,
        [transportistatmporiginal] VARCHAR(800) NULL,
        [transportistatmp] VARCHAR(800) NULL,
        [confirm] INT NULL,
        [tipocliente] VARCHAR(100) NULL,
        [userUpdated] VARCHAR(300) NULL,
        [destino_corto] VARCHAR(200) NULL,
        [almacen_corto] VARCHAR(50) NULL,
        [almacendestino_corto] VARCHAR(100) NULL,
        [dtfechaprogramada] VARCHAR(100) NULL,
        [dtfechaplanificada] VARCHAR(100) NULL,
        [dtfechacreacion] VARCHAR(100) NULL,
        [dtfechaactualizacion] VARCHAR(100) NULL,
        [dtfechadecarga] VARCHAR(100) NULL,
        [dtfechaconfirm] VARCHAR(100) NULL,
        [orden_compra] VARCHAR(300) NULL,
        [dateCreated] VARCHAR(100) NULL,
        [dateUpdated] VARCHAR(100) NULL,
        [valor] INT NULL,
        [linea] VARCHAR(500) NULL,
        [hasFilesPiasa] INT NULL,
        [fechaconfirm] VARCHAR(100) NULL,
        [dtfechaorigenentrada] VARCHAR(100) NULL,
        [dtfechaorigensalida] VARCHAR(100) NULL,
        [fechaorigenentrada] VARCHAR(50) NULL,
        [fechaorigensalida] VARCHAR(50) NULL,
        [calidad_canalesno] INT NULL,
        [calidad_canalessi] INT NULL,
        [calidad_cubiertano] INT NULL,
        [calidad_cubiertasi] INT NULL,
        [calidad_dtfechachecklistprecargacalidad] VARCHAR(100) NULL,
        [calidad_fechachecklistprecargacalidad] VARCHAR(50) NULL,
        [calidad_filtracionno] INT NULL,
        [calidad_filtracionsi] INT NULL,
        [calidad_fugasno] INT NULL,
        [calidad_fugassi] INT NULL,
        [calidad_fumigacionno] INT NULL,
        [calidad_fumigacionsi] INT NULL,
        [calidad_limpiezano] INT NULL,
        [calidad_limpiezasi] INT NULL,
        [calidad_mohono] INT NULL,
        [calidad_mohosi] INT NULL,
        [calidad_numero_de_revisiones] INT NULL,
        [calidad_objetossi] INT NULL,
        [calidad_olorno] INT NULL,
        [calidad_olorsi] INT NULL,
        [calidad_plagano] INT NULL,
        [calidad_plagasi] INT NULL,
        [calidad_puertasno] INT NULL,
        [calidad_puertassi] INT NULL,
        [calidad_statuschecklistprecarga] VARCHAR(50) NULL,
        [calidad_tipotransporte] VARCHAR(50) NULL,
        [calidad_certificadofumigacion] VARCHAR(400) NULL,
        [calidad_objectosno] INT NULL,
        [calidad_observaciones] VARCHAR(300) NULL,
        [bascula_dtfechaentrada] VARCHAR(100) NULL,
        [bascula_dtfechasalida] VARCHAR(100) NULL,
        [bascula_fechaentrada] VARCHAR(100) NULL,
        [bascula_fechasalida] VARCHAR(100) NULL,
        [bascula_pesoentrada] VARCHAR(100) NULL,
        [bascula_pesoneto] VARCHAR(100) NULL,
        [bascula_pesosalida] VARCHAR(100) NULL,
        [bascula_ticket] VARCHAR(100) NULL,
        [almacenDeEntrada] INT NULL,
        [calidad_revisor] VARCHAR(50) NULL,
        [almacenDeSalida] INT NULL,
        [configReglas] VARCHAR(100) NULL,
        [logSendInventoryEntryToSAP] VARCHAR(100) NULL,
        [logSendInventoryExitToSAP] VARCHAR(100) NULL,
        [checklistPoscarga] VARCHAR(100) NULL,
        [foliosPWH] VARCHAR(100) NULL,
        [certificatesDates] VARCHAR(100) NULL,
        [correostatus] VARCHAR(100) NULL,
        [canalDeDistribucion] INT NULL,
        [sector] INT NULL,
        [dtfechadestinoentrada] VARCHAR(100) NULL,
        [dtfechadestinosalida] VARCHAR(100) NULL,
        [fechadestinoentrada] VARCHAR(100) NULL,
        [fechadestinosalida] VARCHAR(100) NULL,
        [entryInventory] VARCHAR(30) NULL,
        [hasEvidenceParcial] VARCHAR(30) NULL,
        [certificateStatus] VARCHAR(30) NULL,
        [dtfechaEnvioCalidad] VARCHAR(100) NULL,
        [fechaEnvioCalidad] VARCHAR(100) NULL,
        [statusLiberacion] VARCHAR(50) NULL,
        [statusSendInventoryEntryToSAP] VARCHAR(30) NULL,
        [dtfechaLiberacion] VARCHAR(100) NULL,
        [fechaLiberacion] VARCHAR(100) NULL,
        [fechaSubidaCT] VARCHAR(100) NULL,
        [numeconomico] VARCHAR(200) NULL,
        [usersResetLog] VARCHAR(200) NULL,
        [sacos] VARCHAR(200) NULL,
        [dtfechaEnvioMESAPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaDespachoMESAPWH] VARCHAR(200) NULL,
        [fechaEnvioMESAPWH] VARCHAR(200) NULL,
        [fechaFinCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteMESAPWH] VARCHAR(200) NULL,
        [fechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaRegistroMESAPWH] VARCHAR(200) NULL,
        [listaBodegasBancos] VARCHAR(200) NULL,
        [checklistposcarga_valido] VARCHAR(200) NULL,
        [dtfechaChecklistPoscarga] VARCHAR(200) NULL,
        [fechachecklistpostcarga] VARCHAR(200) NULL,
        [sellosPWH] VARCHAR(200) NULL,
        [dtfechaDespachoOPWH] VARCHAR(200) NULL,
        [dtfechaEnvioSAOPWH] VARCHAR(200) NULL,
        [dtfechaInicioCargaOPWH] VARCHAR(200) NULL,
        [dtfechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaOPWH] VARCHAR(200) NULL,
        [dtfechaRegistroOPWH] VARCHAR(200) NULL,
        [fechaDespachoOPWH] VARCHAR(200) NULL,
        [fechaEnvioSAOPWH] VARCHAR(200) NULL,
        [fechaInicioCargaOPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [fechaPlanificadaOPWH] VARCHAR(200) NULL,
        [fechaRegistroOPWH] VARCHAR(200) NULL,
        [dtfechaValidacionCalidad] VARCHAR(200) NULL,
        [fechaValidacionCalidad] VARCHAR(200) NULL,
        [statusSendInventoryExitToSAP] VARCHAR(30) NULL,
        [calidad_escalerano] VARCHAR(200) NULL,
        [calidad_escalerasi] VARCHAR(200) NULL,
        [calidad_materialajenono] VARCHAR(200) NULL,
        [calidad_materialajenosi] VARCHAR(200) NULL,
        [calidad_rejillaproteccionno] VARCHAR(200) NULL,
        [calidad_rejillaproteccionsi] VARCHAR(200) NULL,
        [calidad_tanqueno] VARCHAR(200) NULL,
        [calidad_tanquesi] VARCHAR(200) NULL,
        [calidad_taparegistrono] VARCHAR(200) NULL,
        [calidad_taparegistrosi] VARCHAR(200) NULL,
        [calidad_tractorlibreno] VARCHAR(200) NULL,
        [calidad_tractorlibresi] VARCHAR(200) NULL,
        [calidad_valvuladescargano] VARCHAR(200) NULL,
        [calidad_valvuladescargasi] VARCHAR(200) NULL,
        [docsFromPWH] VARCHAR(100) NULL,
        [dtfechaPoscargaOPWH] VARCHAR(200) NULL,
        [fechaPoscargaOPWH] VARCHAR(200) NULL,
        [listaBodegasBancosEntrada] VARCHAR(100) NULL,
        [packingType] VARCHAR(100),
        [checklistDescarga] VARCHAR(200) NULL,
        [entradaparcial] VARCHAR(200) NULL,
        [toneladasparciales] DECIMAL(18,6) NULL,
        [reasignacion] VARCHAR(200) NULL,
        [ManualRelease] VARCHAR(200) NULL,
        [idMR] VARCHAR(200) NULL,
        [dateMR] VARCHAR(200) NULL,
        [nameMR] VARCHAR(200) NULL,
        [roleMR] VARCHAR(200) NULL,
        [calidad_alergenosno] VARCHAR(200) NULL,
        [calidad_alergenossi] VARCHAR(200) NULL,
        [calidad_objetosno] INT NULL,
        [idBanco] VARCHAR(200) NULL,
        [idBodega]  VARCHAR(200) NULL,
        [nombreBanco] VARCHAR(100) NULL,
        [nombreBodega]  VARCHAR(100) NULL
    )
END
GO

-- Tabla de movimientos entre Bodegas (PDP)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'warehouseMovementsU' AND TYPE = 'U')
BEGIN
    DROP TABLE warehouseMovementsU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'warehouseMovementsU' AND TYPE = 'U')
BEGIN
    CREATE TABLE warehouseMovementsU
    (
        [id_warehouseMovementsU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [clave] VARCHAR(100) NULL, 
        [estatus] VARCHAR(30) NULL,
        [destinationConfirm] VARCHAR(15) NULL,
        [statusFactura] VARCHAR(100) NULL,
        [statusConfirm] VARCHAR(30) NULL,
        [statusConfirmAlmacen] VARCHAR(30) NULL,
        [entrega] INT NULL,
        [toneladas] DECIMAL(18,6) NULL,
        [claseentrega] CHAR(8) NULL,
        [solicitante] INT NULL,
        [solicitante_desc] VARCHAR(200) NULL,
        [destino] VARCHAR(350) NULL,
        [nodestino] INT NULL,
        [destinatario] INT NULL,
        [destinatario_desc] VARCHAR(200) NULL,
        [numtransportista] NVARCHAR(MAX) NULL,
        [transportista] VARCHAR(300) NULL,
        [centro] INT NULL,
        [centrodestino] INT NULL,
        [almacen] INT NULL,
        [almacendestino] INT NULL,
        [almacendestino_desc] VARCHAR(100) NULL,
        [almacen_origen] VARCHAR(100) NULL,
        [pto_recp_exp] CHAR(10) NULL,
        [orgventas] CHAR(10) NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(15) NULL,
        [material] INT NULL,
        [pedidotercero] BIGINT NULL,
        [ruta] CHAR(10) NULL,
        [sellos] VARCHAR(100) NULL,
        [operador] VARCHAR(100) NULL,
        [placas] VARCHAR(100) NULL,
        [talon] VARCHAR(50) NULL,
        [generales] VARCHAR(50) NULL,
        [fechaprogramada] DATETIME NULL,
        [fechaplanificada] DATETIME NULL,
        [fechacreacion] DATETIME NULL,
        [fechaactualizacion] DATETIME NULL,
        [fechadecarga] DATETIME NULL,
        [transportistatmporiginal] VARCHAR(1000) NULL,
        [transportistatmp] VARCHAR(1000) NULL,
        [confirm] INT NULL,
        [fechaconfirm] DATETIME NULL,
        [tipocliente] VARCHAR(100) NULL,
        [userUpdated] VARCHAR(50) NULL,
        [destino_corto] VARCHAR(100) NULL,
        [almacen_corto] VARCHAR(50) NULL,
        [almacendestino_corto] VARCHAR(100) NULL,
        [dtfechaprogramada] DATETIME NULL,
        [dtfechaplanificada] DATETIME NULL,
        [dtfechacreacion] DATETIME NULL,
        [dtfechaactualizacion] DATETIME NULL,
        [dtfechadecarga] DATETIME NULL,
        [dtfechaconfirm] DATETIME NULL,
        [ORDEN_COMPRA] VARCHAR(300) NULL,
        [dateCreated] DATETIME NULL,
        [dateUpdated] DATETIME NULL,
        [valor1] INT NULL,
        [hasFilesPiasa] INT NULL,
        [dtfechaorigenentrada] DATETIME NULL,
        [dtfechaorigensalida] DATETIME NULL,
        [fechaorigenentrada] VARCHAR(50) NULL,
        [fechaorigensalida] VARCHAR(50) NULL,
        [calidad_canalesno] INT NULL,
        [calidad_canalessi] INT NULL,
        [calidad_certificadofumigacion] VARCHAR(350) NULL,
        [calidad_cubiertano] INT NULL,
        [calidad_cubiertasi] INT NULL,
        [calidad_dtfechachecklistprecargacalidad] DATETIME NULL,
        [calidad_fechachecklistprecargacalidad] VARCHAR(50) NULL,
        [calidad_filtracionno] INT NULL,
        [calidad_filtracionsi] INT NULL,
        [calidad_fugasno] INT NULL,
        [calidad_fugassi] INT NULL,
        [calidad_fumigacionno] INT NULL,
        [calidad_fumigacionsi] INT NULL,
        [calidad_limpiezano] INT NULL,
        [calidad_limpiezasi] INT NULL,
        [calidad_mohono] INT NULL,
        [calidad_mohosi] INT NULL,
        [calidad_numero_de_revisiones] INT NULL,
        [calidad_objectosno] INT NULL,
        [calidad_objetossi] INT NULL,
        [calidad_observaciones] VARCHAR(200) NULL,
        [calidad_olorno] INT NULL,
        [calidad_olorsi] INT NULL,
        [calidad_plagano] INT NULL,
        [calidad_plagasi] INT NULL,
        [calidad_puertasno] INT NULL,
        [calidad_puertassi] INT NULL,
        [calidad_statuschecklistprecarga] VARCHAR(50) NULL,
        [calidad_tipotransporte] VARCHAR(50) NULL,
        [bascula_dtfechaentrada] VARCHAR(800),
        [bascula_dtfechasalida] VARCHAR(800),
        [bascula_fechaentrada] VARCHAR(800),
        [bascula_fechasalida] VARCHAR(800),
        [bascula_pesoentrada] VARCHAR(800),
        [bascula_pesoneto] VARCHAR(800),
        [bascula_pesosalida] VARCHAR(800),
        [bascula_ticket] VARCHAR(800),
        [linea] VARCHAR(500) NULL,
        [canalDeDistribucion] VARCHAR(200) NULL,
        [certificatesDates] VARCHAR(200) NULL,
        [checklistPoscarga] VARCHAR(200) NULL,
        [configReglas] VARCHAR(200) NULL, 
        [foliosPWH] VARCHAR(200) NULL,
        [logSendInventoryEntryToSAP] VARCHAR(200) NULL,
        [logSendInventoryExitToSAP] VARCHAR(200) NULL,
        [sector] VARCHAR(200) NULL,
        [fechaSubidaCT] VARCHAR(200) NULL,
        [usersResetLog] VARCHAR(200) NULL,
        [correostatus] VARCHAR(200) NULL,
        [listaBodegasBancos] VARCHAR(200) NULL,
        [sellosPWH] VARCHAR(200) NULL,
        [almacenDeEntrada] VARCHAR(200) NULL,
        [calidad_alergenosno] VARCHAR(200) NULL,
        [calidad_alergenossi] VARCHAR(200) NULL,
        [calidad_objetosno] INT NULL,
        [sacos] VARCHAR(200) NULL,
        [checklistposcarga_valido] VARCHAR(200) NULL,
        [dtfechaChecklistPoscarga] VARCHAR(200) NULL,
        [fechachecklistpostcarga] VARCHAR(200) NULL,
        [certificateStatus] VARCHAR(200) NULL,
        [dtfechaEnvioCalidad] VARCHAR(200) NULL,
        [fechaEnvioCalidad] VARCHAR(200) NULL,
        [statusLiberacion] VARCHAR(200) NULL,
        [dtfechaValidacionCalidad] VARCHAR(200) NULL,
        [fechaValidacionCalidad] VARCHAR(200) NULL,
        [dtfechaDespachoOPWH] VARCHAR(200) NULL,
        [dtfechaEnvioSAOPWH] VARCHAR(200) NULL,
        [dtfechaInicioCargaOPWH] VARCHAR(200) NULL,
        [dtfechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaOPWH] VARCHAR(200) NULL,
        [dtfechaPoscargaOPWH] VARCHAR(200) NULL,
        [dtfechaRegistroOPWH] VARCHAR(200) NULL,
        [fechaDespachoOPWH] VARCHAR(200) NULL,
        [fechaEnvioSAOPWH] VARCHAR(200) NULL,
        [fechaInicioCargaOPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [fechaPlanificadaOPWH] VARCHAR(200) NULL,
        [fechaPoscargaOPWH] VARCHAR(200) NULL,
        [fechaRegistroOPWH] VARCHAR(200) NULL,
        [statusSendInventoryExitToSAP] VARCHAR(200) NULL,
        [dtfechaLiberacion] VARCHAR(200) NULL,
        [fechaLiberacion] VARCHAR(200) NULL,
        [almacenDeSalida] VARCHAR(200) NULL,
        [listaBodegasBancosEntrada] VARCHAR(800),
        [calidad_revisor] VARCHAR(800),
        [dtfechadestinoentrada] VARCHAR(200) NULL,
        [dtfechadestinosalida] VARCHAR(200) NULL,
        [fechadestinoentrada] VARCHAR(200) NULL,
        [fechadestinosalida] VARCHAR(200) NULL,
        [entryInventory] VARCHAR(200) NULL,
        [dtfechaEnvioMESAPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaDespachoMESAPWH] VARCHAR(200) NULL,
        [fechaEnvioMESAPWH] VARCHAR(200) NULL,
        [fechaFinCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteMESAPWH] VARCHAR(200) NULL,
        [fechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaRegistroMESAPWH] VARCHAR(200) NULL,
        [statusSendInventoryEntryToSAP] VARCHAR(200) NULL,
        [docsFromPWH] VARCHAR(800),
        [numeconomico] VARCHAR(200) NULL,
        [hasEvidenceParcial] VARCHAR(200) NULL,
        [packingType] VARCHAR(800),
        [entradaparcial] VARCHAR(800),
        [toneladasparciales] VARCHAR(800),
        [ManualRelease] VARCHAR(800),
        [_idMR] VARCHAR(800),
        [dateMR] VARCHAR(800),
        [nameMR] VARCHAR(800),
        [roleMR] VARCHAR(800),
        [reasignacion] VARCHAR(800),
        [checklistDescarga] VARCHAR(200) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de movimientos entre Bodegas (PDP)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'warehouseMovementsUTVP')
BEGIN
    DROP TYPE warehouseMovementsUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'warehouseMovementsUTVP')
BEGIN
    CREATE TYPE warehouseMovementsUTVP AS TABLE
    (
        [clave] VARCHAR(100) NULL, 
        [estatus] VARCHAR(30) NULL,
        [destinationConfirm] VARCHAR(15) NULL,
        [statusFactura] VARCHAR(100) NULL,
        [statusConfirm] VARCHAR(30) NULL,
        [statusConfirmAlmacen] VARCHAR(30) NULL,
        [configReglas] VARCHAR(200) NULL, 
        [logSendInventoryEntryToSAP] VARCHAR(200) NULL,
        [logSendInventoryExitToSAP] VARCHAR(200) NULL,
        [checklistPoscarga] VARCHAR(200) NULL,
        [foliosPWH] VARCHAR(200) NULL,
        [certificatesDates] VARCHAR(200) NULL,
        [usersResetLog] VARCHAR(200) NULL,
        [entrega] INT NULL,
        [toneladas] DECIMAL(18,6) NULL,
        [claseentrega] CHAR(8) NULL,
        [solicitante] INT NULL,
        [solicitante_desc] VARCHAR(200) NULL,
        [destino] VARCHAR(350) NULL,
        [nodestino] INT NULL,
        [destinatario] INT NULL,
        [destinatario_desc] VARCHAR(200) NULL,
        [numtransportista] NVARCHAR(MAX) NULL,
        [transportista] VARCHAR(300) NULL,
        [centro] INT NULL,
        [centrodestino] INT NULL,
        [almacen] INT NULL,
        [almacendestino] INT NULL,
        [almacendestino_desc] VARCHAR(100) NULL,
        [almacen_origen] VARCHAR(100) NULL,
        [pto_recp_exp] CHAR(10) NULL,
        [orgventas] CHAR(10) NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(15) NULL,
        [material] INT NULL,
        [pedidotercero] BIGINT NULL,
        [ruta] CHAR(10) NULL,
        [sellos] VARCHAR(100) NULL,
        [operador] VARCHAR(100) NULL,
        [placas] VARCHAR(100) NULL,
        [talon] VARCHAR(50) NULL,
        [generales] VARCHAR(50) NULL,
        [fechaprogramada] VARCHAR(100) NULL,
        [fechaplanificada] VARCHAR(100) NULL,
        [fechacreacion] VARCHAR(100) NULL,
        [fechaactualizacion] VARCHAR(100) NULL,
        [fechadecarga] VARCHAR(100) NULL,
        [transportistatmporiginal] NVARCHAR(MAX) NULL,
        [transportistatmp] NVARCHAR(MAX) NULL,
        [confirm] INT NULL,
        [fechaconfirm] VARCHAR(100) NULL,
        [tipocliente] VARCHAR(100) NULL,
        [userUpdated] VARCHAR(50) NULL,
        [destino_corto] VARCHAR(100) NULL,
        [almacen_corto] VARCHAR(50) NULL,
        [almacendestino_corto] VARCHAR(100) NULL,
        [dtfechaprogramada] VARCHAR(100) NULL,
        [dtfechaplanificada] VARCHAR(100) NULL,
        [dtfechacreacion] VARCHAR(100) NULL,
        [dtfechaactualizacion] VARCHAR(100) NULL,
        [dtfechadecarga] VARCHAR(100) NULL,
        [dtfechaconfirm] VARCHAR(100) NULL,
        [ORDEN_COMPRA] VARCHAR(300) NULL,
        [linea] VARCHAR(500) NULL,
        [correostatus] VARCHAR(200) NULL,
        [canalDeDistribucion] VARCHAR(200) NULL,
        [sector] VARCHAR(200) NULL,
        [dateCreated] VARCHAR(100) NULL,
        [dateUpdated] VARCHAR(100) NULL,
        [listaBodegasBancos] VARCHAR(200) NULL,
        [valor1] INT NULL,
        [numeconomico] VARCHAR(200) NULL,
        [sellosPWH] VARCHAR(200) NULL,
        [almacenDeEntrada] VARCHAR(200) NULL,
        [dtfechaorigenentrada] VARCHAR(100) NULL,
        [dtfechaorigensalida] VARCHAR(100) NULL,
        [fechaorigenentrada] VARCHAR(50) NULL,
        [fechaorigensalida] VARCHAR(50) NULL,
        [calidad_alergenosno] VARCHAR(200) NULL,
        [calidad_alergenossi] VARCHAR(200) NULL,
        [calidad_canalesno] INT NULL,
        [calidad_canalessi] INT NULL,
        [calidad_certificadofumigacion] VARCHAR(350) NULL,
        [calidad_cubiertano] INT NULL,
        [calidad_cubiertasi] INT NULL,
        [calidad_dtfechachecklistprecargacalidad] VARCHAR(100) NULL,
        [calidad_fechachecklistprecargacalidad] VARCHAR(50) NULL,
        [calidad_filtracionno] INT NULL,
        [calidad_filtracionsi] INT NULL,
        [calidad_fugasno] INT NULL,
        [calidad_fugassi] INT NULL,
        [calidad_fumigacionno] INT NULL,
        [calidad_fumigacionsi] INT NULL,
        [calidad_limpiezano] INT NULL,
        [calidad_limpiezasi] INT NULL,
        [calidad_mohono] INT NULL,
        [calidad_mohosi] INT NULL,
        [calidad_numero_de_revisiones] INT NULL,
        [calidad_objetosno] INT NULL,
        [calidad_objetossi] INT NULL,
        [calidad_observaciones] VARCHAR(200) NULL,
        [calidad_olorno] INT NULL,
        [calidad_olorsi] INT NULL,
        [calidad_plagano] INT NULL,
        [calidad_plagasi] INT NULL,
        [calidad_puertasno] INT NULL,
        [calidad_puertassi] INT NULL,
        [calidad_statuschecklistprecarga] VARCHAR(50) NULL,
        [calidad_tipotransporte] VARCHAR(50) NULL,
        [sacos] VARCHAR(200) NULL,
        [checklistposcarga_valido] VARCHAR(200) NULL,
        [dtfechaChecklistPoscarga] VARCHAR(200) NULL,
        [fechachecklistpostcarga] VARCHAR(200) NULL,
        [certificateStatus] VARCHAR(200) NULL,
        [dtfechaEnvioCalidad] VARCHAR(200) NULL,
        [fechaEnvioCalidad] VARCHAR(200) NULL,
        [statusLiberacion] VARCHAR(200) NULL,
        [dtfechaValidacionCalidad] VARCHAR(200) NULL,
        [fechaValidacionCalidad] VARCHAR(200) NULL,
        [dtfechaDespachoOPWH] VARCHAR(200) NULL,
        [dtfechaEnvioSAOPWH] VARCHAR(200) NULL,
        [dtfechaInicioCargaOPWH] VARCHAR(200) NULL,
        [dtfechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaOPWH] VARCHAR(200) NULL,
        [dtfechaPoscargaOPWH] VARCHAR(200) NULL,
        [dtfechaRegistroOPWH] VARCHAR(200) NULL,
        [fechaDespachoOPWH] VARCHAR(200) NULL,
        [fechaEnvioSAOPWH] VARCHAR(200) NULL,
        [fechaInicioCargaOPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteOPWH] VARCHAR(200) NULL,
        [fechaPlanificadaOPWH] VARCHAR(200) NULL,
        [fechaPoscargaOPWH] VARCHAR(200) NULL,
        [fechaRegistroOPWH] VARCHAR(200) NULL,
        [statusSendInventoryExitToSAP] VARCHAR(200) NULL,
        [dtfechaLiberacion] VARCHAR(200) NULL,
        [fechaLiberacion] VARCHAR(200) NULL,
        [hasFilesPiasa] INT NULL,
        [fechaSubidaCT] VARCHAR(200) NULL,
        [almacenDeSalida] VARCHAR(200) NULL,
        [dtfechadestinoentrada] VARCHAR(200) NULL,
        [dtfechadestinosalida] VARCHAR(200) NULL,
        [fechadestinoentrada] VARCHAR(200) NULL,
        [fechadestinosalida] VARCHAR(200) NULL,
        [dtfechaEnvioMESAPWH] VARCHAR(200) NULL,
        [dtfechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaDespachoMESAPWH] VARCHAR(200) NULL,
        [fechaEnvioMESAPWH] VARCHAR(200) NULL,
        [fechaFinCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioCargaMESAPWH] VARCHAR(200) NULL,
        [fechaInicioTransporteMESAPWH] VARCHAR(200) NULL,
        [fechaPlanificadaMESAPWH] VARCHAR(200) NULL,
        [fechaRegistroMESAPWH] VARCHAR(200) NULL,
        [entryInventory] VARCHAR(200) NULL,
        [hasEvidenceParcial] VARCHAR(200) NULL,
        [statusSendInventoryEntryToSAP] VARCHAR(200) NULL,
        [checklistDescarga] VARCHAR(200) NULL 
    )
END
GO

-- Tabla de Plan de Ventas
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'salesPlanU' AND TYPE = 'U')
BEGIN
    DROP TABLE salesPlanU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'salesPlanU' AND TYPE = 'U')
BEGIN
    CREATE TABLE salesPlanU
    (
        [id_salesPlanU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [contrato] VARCHAR(30) NULL,
        [estatus] VARCHAR(30) NULL,
        [negociación] VARCHAR(30) NULL,
        [fecha_de_cierre] DATE NULL,
        [mercado] VARCHAR(100) NULL,
        [tag_mp] VARCHAR(100) NULL,
        [_volumen_cliente_mercado_columna_e_] DECIMAL(25,16) NULL,
        [_volumen_cliente_mercado_sku_columna_e_] DECIMAL(25,16) NULL,
        [motivo_de_pedido] VARCHAR(200) NULL,
        [referencia] VARCHAR(200) NULL,
        [condiciones_de_crédito] VARCHAR(100) NULL,
        [tipo_de_venta] VARCHAR(100) NULL,
        [precio_lab_piasa] VARCHAR(300) NULL,
        [tipo_de_precio] VARCHAR(100) NULL,
        [precio_fijo] DECIMAL(16,6) NULL,
        [precio_fijo_mnx_ton_] DECIMAL(16,6) NULL,
        [referencia_precio_moneda_volumen_] VARCHAR(100) NULL,
        [sniim_cedas_] INT NULL,
        [descuento] DECIMAL(10,5) NULL,
        [prima_refinación] INT NULL,
        [prima_refinación_mxn_ton_] INT NULL,
        [fletes] VARCHAR(100) NULL,
        [fletes_mxn_ton_] VARCHAR(100) NULL,
        [maniobras] VARCHAR(100) NULL,
        [maquila_cribado_] DECIMAL(10,5) NULL,
        [costo_de_financiamiento] DECIMAL(18,12) NULL,
        [costo_aduanal] DECIMAL(18,12) NULL,
        [costo_aduanal_mxn_ton_] DECIMAL(18,12) NULL,
        [otros_costos] DECIMAL(18,12) NULL,
        [otros_costos_mxn_usd_] DECIMAL(18,12) NULL,
        [origen_logística_] VARCHAR(100) NULL,
        [cliente] VARCHAR(100) NULL,
        [concatenate_dest_sap] VARCHAR(300) NULL,
        [destinatario_sap] INT NULL,
        [destino] VARCHAR(100) NULL,
        [código_postal] INT NULL,
        [región_nielsen] VARCHAR(100) NULL,
        [transporte] VARCHAR(100) NULL,
        [marca] VARCHAR(100) NULL,
        [envase] VARCHAR(100) NULL,
        [calidad] VARCHAR(100) NULL,
        [material_sap] INT NULL,
        [programa_total] DECIMAL(18,12) NULL,
        [retiro_acumulado_total] DECIMAL(18,12) NULL,
        [periodo] DATE NULL,
        [demanda] DECIMAL(18,12) NULL,
        [fecha_entrega] DATE NULL,
        [id_productsCatalogU] INT NULL,
        [id_calendarCatalogU] INT NULL,
        [id_destinationsCatalogU] INT NULL
    ) ON [PRIMARY]
END
GO

-- TVP de Plan de Ventas
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'salesPlanUTVP')
BEGIN
    DROP TYPE salesPlanUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'salesPlanUTVP')
BEGIN
    CREATE TYPE salesPlanUTVP AS TABLE
    (
        [contrato] VARCHAR(30) NULL,
        [estatus] VARCHAR(30) NULL,
        [negociación] VARCHAR(30) NULL,
        [fecha_de_cierre] VARCHAR(15) NULL,
        [mercado] VARCHAR(100) NULL,
        [tag_mp] VARCHAR(100) NULL,
        [_volumen_cliente_mercado_columna_e_] DECIMAL(25,16) NULL,
        [_volumen_cliente_mercado_sku_columna_e_] DECIMAL(25,16) NULL,
        [motivo_de_pedido] VARCHAR(200) NULL,
        [referencia] VARCHAR(200) NULL,
        [condiciones_de_crédito] VARCHAR(100) NULL,
        [tipo_de_venta] VARCHAR(100) NULL,
        [precio_lab_piasa] VARCHAR(300) NULL,
        [tipo_de_precio] VARCHAR(100) NULL,
        [precio_fijo] DECIMAL(16,6) NULL,
        [precio_fijo_mnx_ton_] DECIMAL(16,6) NULL,
        [referencia_precio_moneda_volumen_] VARCHAR(100) NULL,
        [sniim_cedas_] DECIMAL(10,5) NULL,
        [descuento] DECIMAL(10,5) NULL,
        [prima_refinación] INT NULL,
        [prima_refinación_mxn_ton_] INT NULL,
        [fletes] VARCHAR(100) NULL,
        [fletes_mxn_ton_] VARCHAR(100) NULL,
        [maniobras] VARCHAR(100) NULL,
        [maquila_cribado_] DECIMAL(10,5) NULL,
        [costo_de_financiamiento] DECIMAL(18,12) NULL,
        [costo_aduanal] DECIMAL(18,12) NULL,
        [costo_aduanal_mxn_ton_] DECIMAL(18,12) NULL,
        [otros_costos] DECIMAL(18,12) NULL,
        [otros_costos_mxn_usd_] DECIMAL(18,12) NULL,
        [origen_logística_] VARCHAR(100) NULL,
        [cliente] VARCHAR(100) NULL,
        [concatenate_dest_sap] VARCHAR(300) NULL,
        [destinatario_sap] INT NULL,
        [destino] VARCHAR(100) NULL,
        [código_postal] INT NULL,
        [región_nielsen] VARCHAR(100) NULL,
        [transporte] VARCHAR(100) NULL,
        [marca] VARCHAR(100) NULL,
        [envase] VARCHAR(100) NULL,
        [calidad] VARCHAR(100) NULL,
        [material_sap] INT NULL,
        [programa_total] DECIMAL(18,12) NULL,
        [retiro_acumulado_total] DECIMAL(18,12) NULL,
        [periodo] VARCHAR(100) NULL,
        [demanda] DECIMAL(18,12) NULL,
        [fecha_entrega] DATETIME NULL
    )
END
GO

-- **********   Creacipon de tablas para el indicador de Plan de distribución   **********
-- Tabla de Flujo entre Clientes (COUPA)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'customersFlow' AND TYPE = 'U')
BEGIN
    DROP TABLE customersFlow
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'customersFlow' AND TYPE = 'U')
BEGIN
    CREATE TABLE customersFlow
    (
        [id_customersFlow] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [idCoupa] int NULL,
        [source_name] VARCHAR(100) NULL,
        [customer_name] VARCHAR(300) NULL,
        [product_name] VARCHAR(100) NULL,
        [organization_name] VARCHAR(100) NULL,
        [mode] VARCHAR(100) NULL,
        [departing_period_name] VARCHAR(100) NULL,
        [departing_period_number] int NULL,
        [total_demand] DECIMAL(25,15) NULL,
        [total_demand_served] DECIMAL(25,15) NULL,
        [flow_units] DECIMAL(25,15) NULL,
        [flow_weight] DECIMAL(25,15) NULL,
        [flow_cubic] DECIMAL(25,15) NULL,
        [flow_revenue] DECIMAL(15,5) NULL,
        [outbound_warehousing_policy_cost] DECIMAL(15,5) NULL,
        [transportation_policy_cost] DECIMAL(15,5) NULL,
        [sourcing_policy_cost] VARCHAR(100) NULL,
        [duty_cost] VARCHAR(100) NULL,
        [intransit_inventory_holding_cost] VARCHAR(100) NULL,
        [service_hours] DECIMAL(15,5) NULL,
        [service_distance] DECIMAL(10,3) NULL,
        [co2] VARCHAR(100) NULL,
        [scenario] VARCHAR(300) NULL,
        [scenario_id] INT NULL,
        [sub_scenario_id] INT NULL,
        [in_transit_inventory] DECIMAL(25,15) NULL,
        [co2_cost] VARCHAR(100) NULL,
        [total_cost] DECIMAL(15,5) NULL,
        [lead_time_cost] VARCHAR(100) NULL,
        [arriving_period_name] VARCHAR(30) NULL,
        [arriving_period_number] INT NULL,
        [sourcing_process_cost] VARCHAR(100) NULL,
        [transportation_process_cost] VARCHAR(100) NULL,
        [outbound_inventory_process_cost] VARCHAR(100) NULL,
        [total_outbound_warehousing_cost] DECIMAL(15,5) NULL,
        [total_sourcing_cost] VARCHAR(100) NULL,
        [total_transportation_cost] DECIMAL(15,5) NULL,
        [shipment_size] DECIMAL(12,5) NULL,
        [shipment_size_basis] VARCHAR(100) NULL,
        [temperature_class] VARCHAR(100) NULL,
        [hazardous_goods] VARCHAR(100) NULL,
        [mode_type] VARCHAR(100) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de Flujo entre Clientes (COUPA)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'customersFlowTVP')
BEGIN
    DROP TYPE customersFlowTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'customersFlowTVP')
BEGIN
    CREATE TYPE customersFlowTVP AS TABLE
    (
        [idCoupa] int NULL,
        [source_name] VARCHAR(100) NULL,
        [customer_name] VARCHAR(300) NULL,
        [product_name] VARCHAR(100) NULL,
        [organization_name] VARCHAR(100) NULL,
        [mode] VARCHAR(100) NULL,
        [departing_period_name] VARCHAR(100) NULL,
        [departing_period_number] int NULL,
        [total_demand] DECIMAL(25,15) NULL,
        [total_demand_served] DECIMAL(25,15) NULL,
        [flow_units] DECIMAL(25,15) NULL,
        [flow_weight] DECIMAL(25,15) NULL,
        [flow_cubic] DECIMAL(25,15) NULL,
        [flow_revenue] DECIMAL(15,5) NULL,
        [outbound_warehousing_policy_cost] DECIMAL(15,5) NULL,
        [transportation_policy_cost] DECIMAL(15,5) NULL,
        [sourcing_policy_cost] VARCHAR(100) NULL,
        [duty_cost] VARCHAR(100) NULL,
        [intransit_inventory_holding_cost] VARCHAR(100) NULL,
        [service_hours] DECIMAL(15,5) NULL,
        [service_distance] DECIMAL(10,3) NULL,
        [co2] VARCHAR(100) NULL,
        [scenario] VARCHAR(300) NULL,
        [scenario_id] INT NULL,
        [sub_scenario_id] INT NULL,
        [in_transit_inventory] DECIMAL(25,15) NULL,
        [co2_cost] VARCHAR(100) NULL,
        [total_cost] DECIMAL(15,5) NULL,
        [lead_time_cost] VARCHAR(100) NULL,
        [arriving_period_name] VARCHAR(30) NULL,
        [arriving_period_number] INT NULL,
        [sourcing_process_cost] VARCHAR(100) NULL,
        [transportation_process_cost] VARCHAR(100) NULL,
        [outbound_inventory_process_cost] VARCHAR(100) NULL,
        [total_outbound_warehousing_cost] DECIMAL(15,5) NULL,
        [total_sourcing_cost] VARCHAR(100) NULL,
        [total_transportation_cost] DECIMAL(15,5) NULL,
        [shipment_size] DECIMAL(12,5) NULL,
        [shipment_size_basis] VARCHAR(100) NULL,
        [temperature_class] VARCHAR(100) NULL,
        [hazardous_goods] VARCHAR(100) NULL,
        [mode_type] VARCHAR(100) NULL
    )
END
GO

-- Tabla de Flujo entre Bodegas (COUPA)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'warehousesFlow' AND TYPE = 'U')
BEGIN
    DROP TABLE warehousesFlow
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'warehousesFlow' AND TYPE = 'U')
BEGIN
    CREATE TABLE warehousesFlow
    (
        [id_warehousesFlow] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [idCoupa] INT,
        [source_name] VARCHAR(30),
        [destination_name] VARCHAR(30),
        [product_name] VARCHAR(30),
        [mode] VARCHAR(100),
        [organization_name] VARCHAR(100),
        [departing_period_name] VARCHAR(30),
        [departing_period_number] INT,
        [flow_units] DECIMAL(25,15),
        [flow_weight] DECIMAL(25,15),
        [flow_cubic] DECIMAL(25,15),
        [inbound_warehousing_policy_cost] DECIMAL(18,8),
        [outbound_warehousing_policy_cost] DECIMAL(18,8),
        [transportation_policy_cost] DECIMAL(18,6),
        [sourcing_policy_cost] VARCHAR(100),
        [duty_cost] VARCHAR(100),
        [intransit_inventory_holding_cost] VARCHAR(100),
        [service_hours] DECIMAL(25,16),
        [service_distance] DECIMAL(10,5),
        [CO2] VARCHAR(100),
        [cycle_stock] VARCHAR(100),
        [replenishment_frequency] VARCHAR(100),
        [in_transit_inventory] DECIMAL(25,20),
        [CO2_cost] VARCHAR(100),
        [total_cost] DECIMAL(18,6),
        [lead_time_cost] DECIMAL(15,6),
        [arriving_period_name] VARCHAR(30),
        [arriving_period_number] INT,
        [scenario] VARCHAR(100),
        [scenario_id] INT,
        [sub_scenario_id] INT,
        [sourcing_process_cost] DECIMAL(15,6),
        [transportation_process_cost] VARCHAR(100),
        [inbound_warehousing_process_cost] VARCHAR(100),
        [outbound_warehousing_process_cost] VARCHAR(100),
        [total_sourcing_cost] VARCHAR(100),
        [total_inbound_warehousing_cost] DECIMAL(15,6),
        [total_outbound_warehousing_cost] DECIMAL(20,10),
        [total_transportation_cost] DECIMAL(15,6),
        [shipment_size] DECIMAL(25,16),
        [shipment_size_basis] VARCHAR(30),
        [temperature_class] VARCHAR(30),
        [hazardous_goods] VARCHAR(30),
        [mode_type] VARCHAR(100)
    ) ON [PRIMARY]
END
GO

-- TVP de Flujo entre Bodegas (COUPA)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'warehousesFlowTVP')
BEGIN
    DROP TYPE warehousesFlowTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'warehousesFlowTVP')
BEGIN
    CREATE TYPE warehousesFlowTVP AS TABLE
    (
        [idCoupa] INT,
        [source_name] VARCHAR(30),
        [destination_name] VARCHAR(30),
        [product_name] VARCHAR(30),
        [mode] VARCHAR(100),
        [organization_name] VARCHAR(100),
        [departing_period_name] VARCHAR(30),
        [departing_period_number] INT,
        [flow_units] DECIMAL(25,15),
        [flow_weight] DECIMAL(25,15),
        [flow_cubic] DECIMAL(25,15),
        [inbound_warehousing_policy_cost] DECIMAL(18,8),
        [outbound_warehousing_policy_cost] DECIMAL(18,8),
        [transportation_policy_cost] DECIMAL(18,6),
        [sourcing_policy_cost] VARCHAR(100),
        [duty_cost] VARCHAR(100),
        [intransit_inventory_holding_cost] VARCHAR(100),
        [service_hours] DECIMAL(25,16),
        [service_distance] DECIMAL(10,5),
        [CO2] VARCHAR(100),
        [cycle_stock] VARCHAR(100),
        [replenishment_frequency] VARCHAR(100),
        [in_transit_inventory] DECIMAL(25,20),
        [CO2_cost] VARCHAR(100),
        [total_cost] DECIMAL(18,6),
        [lead_time_cost] DECIMAL(15,6),
        [arriving_period_name] VARCHAR(30),
        [arriving_period_number] INT,
        [scenario] VARCHAR(100),
        [scenario_id] INT,
        [sub_scenario_id] INT,
        [sourcing_process_cost] DECIMAL(15,6),
        [transportation_process_cost] VARCHAR(100),
        [inbound_warehousing_process_cost] VARCHAR(100),
        [outbound_warehousing_process_cost] VARCHAR(100),
        [total_sourcing_cost] VARCHAR(100),
        [total_inbound_warehousing_cost] DECIMAL(15,6),
        [total_outbound_warehousing_cost] DECIMAL(20,10),
        [total_transportation_cost] DECIMAL(15,6),
        [shipment_size] DECIMAL(25,16),
        [shipment_size_basis] VARCHAR(30),
        [temperature_class] VARCHAR(30),
        [hazardous_goods] VARCHAR(30),
        [mode_type] VARCHAR(100)
    )
END
GO

--  **********  Creación de tablas para el indicador Plan de Producción **********
-- Tabla de Plan de negocios
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'bussinessPlanU' AND TYPE = 'U')
BEGIN
    DROP TABLE bussinessPlanU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'bussinessPlanU' AND TYPE = 'U')
BEGIN
    CREATE TABLE bussinessPlanU
    (
        [id_bussinessPlanU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [dias_zafra] INT,
        [id_semana_produccion] INT,
        [fecha_inicio] DATETIME,
        [fecha_fin] DATETIME,
        [cania_molida_diaria] DECIMAL(18,10),
        [cania_molida_semanal] DECIMAL(18,10),
        [cania_molida_semanal_acumulada] DECIMAL(18,10),
        [Produccción_semanal] DECIMAL(18,10),
        [Produccción_semanal_acumulada] DECIMAL(18,10),
        [rendimiento_semanal] DECIMAL(18,10),
        [rendimiento_semanal_acumulado] DECIMAL(18,10),
        [sitio] CHAR(8),
        [plan_negocio] VARCHAR(30),
        [producto] VARCHAR(30),
        [id_catalogo_producto] INT,
        [id_catalogo_origenes] INT,
        [id_catalogo_calendarios] INT
    ) ON [PRIMARY]
END
GO

-- TVP de plan de negocios
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'bussinessPlanUTVP')
BEGIN
    DROP TYPE bussinessPlanUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'bussinessPlanUTVP')
BEGIN
    CREATE TYPE dbo.bussinessPlanUTVP AS TABLE
    (
        [dias_zafra] INT,
        [id_semana_produccion] INT,
        [fecha_inicio] DATETIME,
        [fecha_fin] DATETIME,
        [cania_molida_diaria] DECIMAL(18,10),
        [cania_molida_semanal] DECIMAL(18,10),
        [cania_molida_semanal_acumulada] DECIMAL(18,10),
        [Produccción_semanal] DECIMAL(18,10),
        [Produccción_semanal_acumulada] DECIMAL(18,10),
        [rendimiento_semanal] DECIMAL(18,10),
        [rendimiento_semanal_acumulado] DECIMAL(18,10),
        [sitio] CHAR(8),
        [plan_negocio] VARCHAR(30),
        [zafra] VARCHAR(10)
    );

END
GO

-- TVP de plan de producción (COUPA)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'planProductionTVP')
BEGIN
    DROP TYPE planProductionTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'planProductionTVP')
BEGIN
    CREATE TYPE planProductionTVP AS TABLE
    (
        [idCoupa] INT NULL,
        [site_name] VARCHAR(100) NULL,
        [product_name] VARCHAR(200) NULL,
        [organization_name] VARCHAR(200) NULL,
        [start_period_name] VARCHAR(50) NULL,
        [start_period_no] INT NULL,
        [gross_production_quantity] DECIMAL(25,17) NULL,
        [total_available_production_weight] DECIMAL(25,15) NULL,
        [total_available_production_cubic] DECIMAL(25,15) NULL,
        [production_policy_cost] DECIMAL(20,8) NULL,
        [co2_cost] VARCHAR(200) NULL,
        [co2] VARCHAR(200) NULL,
        [total_production_cost] DECIMAL(20,8) NULL,
        [scenario] VARCHAR(200) NULL,
        [scenario_id] INT NULL,
        [sub_scenario_id] INT NULL,
        [end_period_name] VARCHAR(50) NULL,
        [end_period_no] INT NULL,
        [net_production_quantity] DECIMAL(25,15) NULL,
        [byproduct_production_quantity] VARCHAR(200) NULL,
        [total_available_production_quantity] DECIMAL(25,15) NULL,
        [bill_of_materials_cost] VARCHAR(200) NULL,
        [production_process_cos] VARCHAR(200) NULL
    )
END
GO

-- Tabla de Plan de producción (COUPA)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'planProduction' AND TYPE = 'U')
BEGIN
    DROP TABLE planProduction
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'planProduction' AND TYPE = 'U')
BEGIN
    CREATE TABLE planProduction
    (
        [id_planProduction] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [idCoupa] INT NULL,
        [site_name] VARCHAR(100) NULL,
        [product_name] VARCHAR(200) NULL,
        [organization_name] VARCHAR(200) NULL,
        [start_period_name] VARCHAR(50) NULL,
        [start_period_no] INT NULL,
        [gross_production_quantity] DECIMAL(25,17) NULL,
        [total_available_production_weight] DECIMAL(25,15) NULL,
        [total_available_production_cubic] DECIMAL(25,15) NULL,
        [production_policy_cost] DECIMAL(20,8) NULL,
        [co2_cost] VARCHAR(200) NULL,
        [co2] VARCHAR(200) NULL,
        [total_production_cost] DECIMAL(20,8) NULL,
        [scenario] VARCHAR(200) NULL,
        [scenario_id] INT NULL,
        [sub_scenario_id] INT NULL,
        [end_period_name] VARCHAR(50) NULL,
        [end_period_no] INT NULL,
        [net_production_quantity] DECIMAL(25,15) NULL,
        [byproduct_production_quantity] VARCHAR(200) NULL,
        [total_available_production_quantity] DECIMAL(25,15) NULL,
        [bill_of_materials_cost] VARCHAR(200) NULL,
        [production_process_cos] VARCHAR(200) NULL
    ) ON [PRIMARY]
END
GO

-- Tabla de Producción real
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'realProductionU' AND TYPE = 'U')
BEGIN
    DROP TABLE realProductionU
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'realProductionU' AND TYPE = 'U')
BEGIN
    CREATE TABLE realProductionU
    (
        [id_realProductionU] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [almacen] INT NULL,
        [fe_contab] DATETIME2 NULL,
        [documento_material] VARCHAR(50) NULL,
        [texto_clase_movimiento] VARCHAR(200) NULL,
        [clase_movimiento] VARCHAR(10) NULL,
        [texto_material] VARCHAR(200) NULL,
        [nombre1] VARCHAR(200) NULL,
        [material] INT NULL,
        [centro] INT NULL,
        [cliente] VARCHAR(50) NULL,
        [cantidad] DECIMAL(15,5) NULL,
        [unidad_medida_base] VARCHAR(10) NULL,
        [cantidad_um_entrada] VARCHAR(50) NULL,
        [proveedor] INT NULL,
        [unidad_medida_entrada] VARCHAR(10) NULL,
        [importe_mon_local] VARCHAR(50) NULL,
        [moneda] VARCHAR(10) NULL,
        [fecha_documento] DATETIME NULL,
        [referencia] BIGINT NULL,
        [usuario] VARCHAR(50) NULL,
        [lote] VARCHAR(100) NULL,
        [texto_cab_documento] VARCHAR(50) NULL,
        [valor_venta] VARCHAR(50) NULL,
        [pedido_cliente] VARCHAR(50) NULL,
        [reparto_pedido_cliente] INT NULL,
        [posicion] INT NULL,
        [orden] BIGINT NULL,
        [centro_coste] VARCHAR(50) NULL,
        [pedido] VARCHAR(50) NULL
    ) ON [PRIMARY]
END
GO

-- TVP de Producción real
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'realProductionUTVP')
BEGIN
    DROP TYPE realProductionUTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'realProductionUTVP')
BEGIN
    CREATE TYPE realProductionUTVP AS TABLE
    (
        [almacen] INT NULL,
        [fe_contab] DATETIME NULL,
        [documento_material] VARCHAR(50) NULL,
        [texto_clase_movimiento] VARCHAR(200) NULL,
        [clase_movimiento] VARCHAR(10) NULL,
        [texto_material] VARCHAR(200) NULL,
        [nombre1] VARCHAR(200) NULL,
        [material] INT NULL,
        [centro] INT NULL,
        [cliente] VARCHAR(50) NULL,
        [cantidad] VARCHAR(50) NULL,
        [unidad_medida_base] VARCHAR(10) NULL,
        [cantidad_um_entrada] VARCHAR(50) NULL,
        [proveedor] INT NULL,
        [unidad_medida_entrada] VARCHAR(10) NULL,
        [importe_mon_local] VARCHAR(50) NULL,
        [moneda] VARCHAR(10) NULL,
        [fecha_documento] DATETIME NULL,
        [referencia] BIGINT NULL,
        [usuario] VARCHAR(50) NULL,
        [lote] VARCHAR(100) NULL,
        [texto_cab_documento] VARCHAR(50) NULL,
        [valor_venta] VARCHAR(50) NULL,
        [pedido_cliente] VARCHAR(50) NULL,
        [reparto_pedido_cliente] INT NULL,
        [posicion] INT NULL,
        [orden] BIGINT NULL,
        [centro_coste] VARCHAR(50) NULL,
        [pedido] VARCHAR(50) NULL
    )
END
GO

--  **********   Tablas para el indicador de Plan de almacenaje (inventarios)    **********
-- TVP de Inventarios acumulados
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'accumulatedInventoriesTVP')
BEGIN
    DROP TYPE accumulatedInventoriesTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'accumulatedInventoriesTVP')
BEGIN
    CREATE TYPE accumulatedInventoriesTVP AS TABLE
    (
        [bodega] VARCHAR(100) NULL,
        [almacen] INT NULL,
        [material] INT NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(100) NULL,
        [fecha_descarga] DATE NULL,
        [tipo_de_inventario] VARCHAR(100) NULL,
        [inventario_ton] DECIMAL(15,5) NULL
    )
END
GO

-- Tabla de Inventarios acumulados
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'accumulatedInventories' AND TYPE = 'U')
BEGIN
    DROP TABLE accumulatedInventories
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'accumulatedInventories' AND TYPE = 'U')
BEGIN
    CREATE TABLE accumulatedInventories
    (
        [id_accumulatedInventories] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [bodega] VARCHAR(100) NULL,
        [almacen] INT NULL,
        [material] INT NULL,
        [presentacion] VARCHAR(200) NULL,
        [lote] VARCHAR(100) NULL,
        [fecha_descarga] DATE NULL,
        [tipo_de_inventario] VARCHAR(100) NULL,
        [inventario_ton] DECIMAL(15,5) NULL
    ) ON [PRIMARY]
END
GO

-- Tabla de Inventarios (COUPA)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'storagePlanTVP')
BEGIN
    DROP TYPE storagePlanTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'storagePlanTVP')
BEGIN
    CREATE TYPE dbo.storagePlanTVP AS TABLE
    (
        [idCoupa] int,
        [site_name] VARCHAR(100),
        [product_name] VARCHAR(100),
        [organization_name] VARCHAR(100),
        [period_name] VARCHAR(100),
        [pre_build_inventory] DECIMAL(38,18),
        [cycle_stock] DECIMAL(10,3),
        [turn_estimated_inventory] DECIMAL(10,3),
        [total_inventory] DECIMAL(38,18),
        [total_inv_holding_cost] DECIMAL(20,9),
        [total_ending_inventory] DECIMAL(38,18),
        [total_ending_inv_holding_cost] DECIMAL(20,9),
        [scenario] VARCHAR(200),
        [scenario_ID] INT,
        [sub_Scenario_ID] INT,
        [work_in_progress_inventory] DECIMAL(10,3),
        [period_no] INT,
        [safety_inventory] DECIMAL(30,15),
        [transportation_safety_stock] DECIMAL(20,9),
        [transportation_safety_stock_cost] DECIMAL(10,3),
        [scheduled_receipt] DECIMAL(35,15),
        [excess_inventory] DECIMAL(10,3)
    );

END
GO

-- TVP de Inventarios (COUPA)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'storagePlan' AND TYPE = 'U')
BEGIN
    DROP TABLE storagePlan
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'storagePlan' AND TYPE = 'U')
BEGIN
    CREATE TABLE storagePlan
    (
        [id_storagePlan] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [idCoupa] int,
        [site_name] VARCHAR(100),
        [product_name] VARCHAR(100),
        [organization_name] VARCHAR(100),
        [period_name] VARCHAR(100),
        [pre_build_inventory] DECIMAL(38,18),
        [cycle_stock] DECIMAL(10,3),
        [turn_estimated_inventory] DECIMAL(10,3),
        [total_inventory] DECIMAL(38,18),
        [total_inv_holding_cost] DECIMAL(20,9),
        [total_ending_inventory] DECIMAL(38,18),
        [total_ending_inv_holding_cost] DECIMAL(20,9),
        [scenario] VARCHAR(200),
        [scenario_ID] INT,
        [sub_Scenario_ID] INT,
        [work_in_progress_inventory] DECIMAL(10,3),
        [period_no] INT,
        [safety_inventory] DECIMAL(30,15),
        [transportation_safety_stock] DECIMAL(20,9),
        [transportation_safety_stock_cost] DECIMAL(10,3),
        [scheduled_receipt] DECIMAL(35,15),
        [excess_inventory] DECIMAL(10,3)
    ) ON [PRIMARY]
END
GO

--  **********  Tablas para el indicador de GDI **********
-- TVP de conversión de moneda (BANXICO)
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'currencyConversionTVP')
BEGIN
    DROP TYPE currencyConversionTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'currencyConversionTVP')
BEGIN
    CREATE TYPE currencyConversionTVP AS TABLE
    (
        [peso] DECIMAL(10,5) NULL,
        [dolar] DECIMAL(10,5) NULL,
        [fecha] DATE NULL
    )
END
GO

-- Tabla de conversión de moneda (BANXICO)
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'currencyConversion' AND TYPE = 'U')
BEGIN
    DROP TABLE currencyConversion
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'currencyConversion' AND TYPE = 'U')
BEGIN
    CREATE TABLE currencyConversion
    (
        [id_currencyConversion] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [peso] DECIMAL(10,5) NULL,
        [dolar] DECIMAL(10,5) NULL,
        [fecha] DATE NULL
    ) ON [PRIMARY]
END
GO

-- Tabla de Gasto Facturado
IF EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'invoicedExpensesTVP')
BEGIN
    DROP TYPE invoicedExpensesTVP
END
GO

IF NOT EXISTS (SELECT * FROM SYS.TYPES WHERE NAME = 'invoicedExpensesTVP')
BEGIN
    CREATE TYPE invoicedExpensesTVP AS TABLE
    (
        [st] VARCHAR(100) NULL,
        [id_hoja_de_entrada] BIGINT NULL,
        [usuario_gasto] VARCHAR(100) NULL,
        [fecha_hoja_de_entrada] DATETIME NULL,
        [texto_breve] VARCHAR(200) NULL,
        [monto] DECIMAL(15,5) NULL,
        [cantidad] DECIMAL(15,5) NULL,
        [um_cantidad] VARCHAR(15) NULL,
        [costo_por_peso] DECIMAL(15,5) NULL,
        [cantidad_solicitada] DECIMAL(15,5) NULL,
        [um_medida] VARCHAR(15) NULL,
        [valor_total] DECIMAL(15,5) NULL,
        [peso] DECIMAL(15,5) NULL,
        [um_peso] VARCHAR(15 )NULL,
        [moneda] VARCHAR(15) NULL,
        [usuario_pedido] VARCHAR(100) NULL,
        [cl_documento_compras] VARCHAR(15) NULL,
        [pedido] BIGINT NULL,
        [posicion] INT NULL,
        [fecha_pedido] DATETIME NULL,
        [grupo_de_compras] VARCHAR(15) NULL,
        [id_proveedor] BIGINT NULL,
        [descripcion_proveedor] VARCHAR(200) NULL,
        [indicador_de_borrado] CHAR(5) NULL,
        [centro] INT NULL,
        [centro_gestor] VARCHAR(100) NULL,
        [centro_de_costos] BIGINT NULL,
        [almacen] VARCHAR(100) NULL,
        [denominacion_almacen] VARCHAR(100) NULL,
        [pospre] VARCHAR(100) NULL,
        [cuenta_mayor] BIGINT NULL,
        [descripcion_cuenta_mayor] VARCHAR(200) NULL,
        [referencia] INT NULL,
        [n_de_transporte] INT NULL
    )
END
GO

-- TVP de Gasto Facturado
IF EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'invoicedExpenses' AND TYPE = 'U')
BEGIN
    DROP TABLE invoicedExpenses
END
GO

IF NOT EXISTS (SELECT * FROM SYS.OBJECTS WHERE NAME = 'invoicedExpenses' AND TYPE = 'U')
BEGIN
    CREATE TABLE invoicedExpenses
    (
        [id_invoicedExpenses] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [st] VARCHAR(100) NULL,
        [id_hoja_de_entrada] BIGINT NULL,
        [usuario_gasto] VARCHAR(100) NULL,
        [fecha_hoja_de_entrada] DATETIME NULL,
        [texto_breve] VARCHAR(200) NULL,
        [monto] DECIMAL(15,5) NULL,
        [cantidad] DECIMAL(15,5) NULL,
        [um_cantidad] VARCHAR(15) NULL,
        [costo_por_peso] DECIMAL(15,5) NULL,
        [cantidad_solicitada] DECIMAL(15,5) NULL,
        [um_medida] VARCHAR(15) NULL,
        [valor_total] DECIMAL(15,5) NULL,
        [peso] DECIMAL(15,5) NULL,
        [um_peso] VARCHAR(15 )NULL,
        [moneda] VARCHAR(15) NULL,
        [usuario_pedido] VARCHAR(100) NULL,
        [cl_documento_compras] VARCHAR(15) NULL,
        [pedido] BIGINT NULL,
        [posicion] INT NULL,
        [fecha_pedido] DATETIME NULL,
        [grupo_de_compras] VARCHAR(15) NULL,
        [id_proveedor] BIGINT NULL,
        [descripcion_proveedor] VARCHAR(200) NULL,
        [indicador_de_borrado] CHAR(5) NULL,
        [centro] INT NULL,
        [centro_gestor] VARCHAR(100) NULL,
        [centro_de_costos] BIGINT NULL,
        [almacen] VARCHAR(100) NULL,
        [denominacion_almacen] VARCHAR(100) NULL,
        [pospre] VARCHAR(100) NULL,
        [cuenta_mayor] BIGINT NULL,
        [descripcion_cuenta_mayor] VARCHAR(200) NULL,
        [referencia] INT NULL,
        [n_de_transporte] INT NULL
    ) ON [PRIMARY]
END
GO