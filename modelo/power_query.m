// Consultas de Power Query de proyecto_final.pbix
// Cambia la ruta de File.Contents por la ubicación del CSV en tu equipo.

// ===== DATA_SALES =====
let
    Origen = Csv.Document(File.Contents("C:\ruta\a\tus\datos\sales-orders-10000.csv"),[Delimiter=",", Columns=19, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Encabezados promovidos" = Table.PromoteHeaders(Origen, [PromoteAllScalars=true]),
    #"Tipo cambiado" = Table.TransformColumnTypes(#"Encabezados promovidos",{{"order_id", type text}, {"order_date", type date}, {"ship_date", type date}, {"ship_mode", type text}, {"customer_id", type text}, {"customer_name", type text}, {"segment", type text}, {"region", type text}, {"state", type text}, {"city", type text}, {"category", type text}, {"sub_category", type text}, {"product_name", type text}, {"quantity", Int64.Type}, {"unit_price", type number}, {"discount", type number}, {"sales", type number}, {"cost", type number}, {"profit", type number}}),
    #"Texto limpio" = Table.TransformColumns(#"Tipo cambiado",{{"ship_mode", Text.Clean, type text}, {"customer_name", Text.Clean, type text}, {"segment", Text.Clean, type text}, {"region", Text.Clean, type text}, {"state", Text.Clean, type text}, {"city", Text.Clean, type text}, {"category", Text.Clean, type text}, {"sub_category", Text.Clean, type text}, {"product_name", Text.Clean, type text}}),
    #"Texto recortado" = Table.TransformColumns(#"Texto limpio",{{"ship_mode", Text.Trim, type text}, {"customer_name", Text.Trim, type text}, {"segment", Text.Trim, type text}, {"region", Text.Trim, type text}, {"state", Text.Trim, type text}, {"city", Text.Trim, type text}, {"category", Text.Trim, type text}, {"sub_category", Text.Trim, type text}, {"product_name", Text.Trim, type text}}),
    #"Texto en mayúsculas" = Table.TransformColumns(#"Texto recortado",{{"ship_mode", Text.Upper, type text}, {"customer_name", Text.Upper, type text}, {"segment", Text.Upper, type text}, {"region", Text.Upper, type text}, {"state", Text.Upper, type text}, {"city", Text.Upper, type text}, {"category", Text.Upper, type text}, {"sub_category", Text.Upper, type text}, {"product_name", Text.Upper, type text}}),
    #"Tipo cambiado1" = Table.TransformColumnTypes(#"Texto en mayúsculas",{{"order_id", type text}, {"order_date", type date}, {"ship_mode", type text}, {"customer_id", type text}, {"customer_name", type text}, {"segment", type text}, {"region", type text}, {"state", type text}, {"city", type text}, {"category", type text}, {"sub_category", type text}, {"product_name", type text}, {"unit_price", type number}, {"profit", type number}, {"cost", type number}, {"sales", type number}, {"discount", type number}}),
    #"Personalizada agregada" = Table.AddColumn(#"Tipo cambiado1", "DAYS_TO_SHIP", each [ship_date]-[order_date]),
    #"Tipo cambiado2" = Table.TransformColumnTypes(#"Personalizada agregada",{{"DAYS_TO_SHIP", Int64.Type}}),
    #"Columna condicional agregada" = Table.AddColumn(#"Tipo cambiado2", "PROFIT_STATUS", each if [profit] > 0 then "PROFITABLE" else if [profit] = 0 then "BALANCE" else if [profit] <> 0 then "LOSS" else null),
    #"Tipo cambiado3" = Table.TransformColumnTypes(#"Columna condicional agregada",{{"PROFIT_STATUS", type text}}),
    #"Columna condicional agregada1" = Table.AddColumn(#"Tipo cambiado3", "DISCOUNT_LEVEL", each if [discount] = 0 then "NO DISCOUNT" else if [discount] <= 0.15 then "LOW" else if [discount] <= 0.3 then "MEDIUM" else if [discount] > 0.3 then "HIGH" else null),
    #"Tipo cambiado4" = Table.TransformColumnTypes(#"Columna condicional agregada1",{{"DISCOUNT_LEVEL", type text}}),
    #"Duplicados quitados" = Table.Distinct(#"Tipo cambiado4"),
    #"Valor reemplazado" = Table.ReplaceValue(#"Duplicados quitados","C","COD-",Replacer.ReplaceText,{"customer_id"})
in
    #"Valor reemplazado"

// ===== DIM_CLIENTE =====
let
    Origen = DATA_SALES,
    #"Otras columnas quitadas" = Table.SelectColumns(Origen,{"customer_id", "customer_name", "segment"}),
    #"Duplicados quitados" = Table.Distinct(#"Otras columnas quitadas"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_CLIENTE"}, {"segment", "Segmento"}})
in
    #"Columnas con nombre cambiado"

// ===== DIM_GEO =====
let
    Origen = DATA_SALES,
    #"Otras columnas quitadas" = Table.SelectColumns(Origen,{"region", "state", "city"}),
    #"Duplicados quitados" = Table.Distinct(#"Otras columnas quitadas"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_GEO"}, {"region", "Region"}})
in
    #"Columnas con nombre cambiado"

// ===== DIM_PRODUCTO =====
let
    Origen = DATA_SALES,
    #"Otras columnas quitadas" = Table.SelectColumns(Origen,{"category", "sub_category", "product_name"}),
    #"Duplicados quitados" = Table.Distinct(#"Otras columnas quitadas"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_PRODUCTO"}})
in
    #"Columnas con nombre cambiado"

// ===== DIM_TIEMPO =====
let
    Origen = DATA_SALES,
    #"Otras columnas quitadas" = Table.SelectColumns(Origen,{"order_date", "ship_date"}),
    #"Duplicados quitados" = Table.Distinct(#"Otras columnas quitadas"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_TIEMPO"}})
in
    #"Columnas con nombre cambiado"

// ===== DIM_ENVIO =====
let
    Origen = DATA_SALES,
    #"Otras columnas quitadas" = Table.SelectColumns(Origen,{"ship_mode", "DISCOUNT_LEVEL"}),
    #"Duplicados quitados" = Table.Distinct(#"Otras columnas quitadas"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_ENVIO"}})
in
    #"Columnas con nombre cambiado"

// ===== FACT_HECHOS =====
let
    Origen = DATA_SALES,
    #"Consultas combinadas" = Table.NestedJoin(Origen, {"customer_id", "customer_name", "segment"}, DIM_CLIENTE, {"customer_id", "customer_name", "segment"}, "DIM_CLIENTE", JoinKind.LeftOuter),
    #"Columnas quitadas" = Table.RemoveColumns(#"Consultas combinadas",{"customer_id", "customer_name", "segment"}),
    #"Se expandió DIM_CLIENTE" = Table.ExpandTableColumn(#"Columnas quitadas", "DIM_CLIENTE", {"ID_CLIENTE"}, {"DIM_CLIENTE.ID_CLIENTE"}),
    #"Consultas combinadas1" = Table.NestedJoin(#"Se expandió DIM_CLIENTE", {"region", "state", "city"}, DIM_GEO, {"region", "state", "city"}, "DIM_GEO", JoinKind.LeftOuter),
    #"Se expandió DIM_GEO" = Table.ExpandTableColumn(#"Consultas combinadas1", "DIM_GEO", {"ID_GEO"}, {"DIM_GEO.ID_GEO"}),
    #"Columnas quitadas1" = Table.RemoveColumns(#"Se expandió DIM_GEO",{"region", "state", "city"}),
    #"Consultas combinadas2" = Table.NestedJoin(#"Columnas quitadas1", {"category", "sub_category", "product_name"}, DIM_PRODUCTO, {"category", "sub_category", "product_name"}, "DIM_PRODUCTO", JoinKind.LeftOuter),
    #"Se expandió DIM_PRODUCTO" = Table.ExpandTableColumn(#"Consultas combinadas2", "DIM_PRODUCTO", {"ID_PRODUCTO"}, {"DIM_PRODUCTO.ID_PRODUCTO"}),
    #"Columnas quitadas2" = Table.RemoveColumns(#"Se expandió DIM_PRODUCTO",{"category", "sub_category", "product_name"}),
    #"Consultas combinadas3" = Table.NestedJoin(#"Columnas quitadas2", {"order_date", "ship_date"}, DIM_TIEMPO, {"order_date", "ship_date"}, "DIM_TIEMPO", JoinKind.LeftOuter),
    #"Se expandió DIM_TIEMPO" = Table.ExpandTableColumn(#"Consultas combinadas3", "DIM_TIEMPO", {"ID_TIEMPO"}, {"DIM_TIEMPO.ID_TIEMPO"}),
    #"Columnas quitadas3" = Table.RemoveColumns(#"Se expandió DIM_TIEMPO",{"order_date", "ship_date"}),
    #"Consultas combinadas4" = Table.NestedJoin(#"Columnas quitadas3", {"ship_mode", "DISCOUNT_LEVEL"}, DIM_ENVIO, {"ship_mode", "DISCOUNT_LEVEL"}, "DIM_ENVIO", JoinKind.LeftOuter),
    #"Se expandió DIM_ENVIO" = Table.ExpandTableColumn(#"Consultas combinadas4", "DIM_ENVIO", {"ID_ENVIO"}, {"DIM_ENVIO.ID_ENVIO"}),
    #"Columnas quitadas4" = Table.RemoveColumns(#"Se expandió DIM_ENVIO",{"ship_mode", "DISCOUNT_LEVEL"}),
    #"Duplicados quitados" = Table.Distinct(#"Columnas quitadas4"),
    #"Índice agregado" = Table.AddIndexColumn(#"Duplicados quitados", "Índice", 1, 1, Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(#"Índice agregado",{{"Índice", "ID_HECHOS"}})
in
    #"Columnas con nombre cambiado"

// ===== DIM_CALENDARIO =====
let
    // FechaInicio = #date(2020, 1, 1),
    FechaInicio = List.Min(DATA_SALES[order_date]),
    // FechaFin = #date(2027, 12, 31),
    FechaFin = List.Max(DATA_SALES[order_date]),
    //
    NumeroDias = Duration.Days(FechaFin - FechaInicio) + 1,
    ListaFechas = List.Dates(FechaInicio, NumeroDias, #duration(1,0,0,0)),
    TablaBase = Table.FromList(ListaFechas, Splitter.SplitByNothing(), {"Fecha"}),
    TipoFecha = Table.TransformColumnTypes(TablaBase, {{"Fecha", type date}}),
    AñoCol = Table.AddColumn(TipoFecha, "Año", each Date.Year([Fecha]), Int64.Type),
    NumMesCol = Table.AddColumn(AñoCol, "NúmeroMes", each Date.Month([Fecha]), Int64.Type),
    MesCol = Table.AddColumn(NumMesCol, "Mes", each Date.MonthName([Fecha], "es-ES"), type text),
    TrimCol = Table.AddColumn(MesCol, "Trimestre", each "T" & Number.ToText(Date.QuarterOfYear([Fecha])), type text),
    AñoTrimCol = Table.AddColumn(TrimCol, "AñoTrimestre", each Number.ToText(Date.Year([Fecha])) & "-T" & Number.ToText(Date.QuarterOfYear([Fecha])), type text),
    AñoMesCol = Table.AddColumn(AñoTrimCol, "AñoMes", each Date.ToText([Fecha], "yyyy-MM"), type text),
    NumDiaSemCol = Table.AddColumn(AñoMesCol, "NúmeroDíaSemana", each Date.DayOfWeek([Fecha], Day.Monday) + 1, Int64.Type),
    DiaSemCol = Table.AddColumn(NumDiaSemCol, "DíaSemana", each Date.DayOfWeekName([Fecha], "es-ES"), type text),
    DiaMesCol = Table.AddColumn(DiaSemCol, "NúmeroDíaMes", each Date.Day([Fecha]), Int64.Type),
    FinSemanaCol = Table.AddColumn(DiaMesCol, "EsFinDeSemana", each Date.DayOfWeek([Fecha], Day.Monday) >= 5, type logical),
    SemanaCol = Table.AddColumn(FinSemanaCol, "NúmeroSemana", each Date.WeekOfYear([Fecha]), Int64.Type),
    #"Columnas con nombre cambiado" = Table.RenameColumns(SemanaCol,{{"AñoMes", "Año-Mes"}})
in
    #"Columnas con nombre cambiado"

