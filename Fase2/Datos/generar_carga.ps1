$outFile = "..\Scripts\02_carga.sql"
New-Item -ItemType Directory -Force -Path "..\Scripts" | Out-Null

function Esc($val) {
    if ([string]::IsNullOrWhiteSpace($val)) { return "NULL" }
    return "'" + ($val.Trim() -replace "'", "''") + "'"
}
function EscDate($val) {
    if ([string]::IsNullOrWhiteSpace($val)) { return "NULL" }
    return "DATE '" + $val.Trim() + "'"
}
function EscNum($val) {
    if ([string]::IsNullOrWhiteSpace($val)) { return "NULL" }
    return $val.Trim()
}

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine("-- ============================================================================")
[void]$sb.AppendLine("-- PROYECTO MAQUIRENT GT - FASE 2")
[void]$sb.AppendLine("-- Script: 02_carga.sql (Generado a partir de los 15 CSV históricos)")
[void]$sb.AppendLine("-- ============================================================================")
[void]$sb.AppendLine("SET DEFINE OFF;")
[void]$sb.AppendLine("")

# 01. DEPARTAMENTO
[void]$sb.AppendLine("-- 01. DEPARTAMENTO")
foreach ($r in Import-Csv "01_departamento.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO DEPARTAMENTO (id_departamento, nombre) VALUES ($(Esc $r.codigo_departamento), $(Esc $r.nombre));")
}

# 02. MUNICIPIO
[void]$sb.AppendLine("`n-- 02. MUNICIPIO")
foreach ($r in Import-Csv "02_municipio.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO MUNICIPIO (id_municipio, nombre, DEPARTAMENTO_id_departamento) VALUES ($(Esc $r.codigo_municipio), $(Esc $r.nombre), $(Esc $r.codigo_departamento));")
}

# 03. SUCURSAL
[void]$sb.AppendLine("`n-- 03. SUCURSAL")
foreach ($r in Import-Csv "03_sucursal.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO SUCURSAL (id_sucursal, nombre, direccion, telefono, MUNICIPIO_id_municipio) VALUES ($(Esc $r.codigo_sucursal), $(Esc $r.nombre), $(Esc $r.direccion), $(Esc $r.telefono), $(Esc $r.codigo_municipio));")
}

# 04. EMPLEADO
[void]$sb.AppendLine("`n-- 04. EMPLEADO")
foreach ($r in Import-Csv "04_empleado.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO EMPLEADO (id_empleado, nombre, correo, telefono, fecha_contratacion, cargo, SUCURSAL_id_sucursal) VALUES ($(Esc $r.codigo_empleado), $(Esc $r.nombre), $(Esc $r.correo_electronico), $(Esc $r.telefono), $(EscDate $r.fecha_contratacion), $(Esc $r.cargo), $(Esc $r.codigo_sucursal));")
}

# 05. CLIENTE
[void]$sb.AppendLine("`n-- 05. CLIENTE")
foreach ($r in Import-Csv "05_cliente.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO CLIENTE (id_cliente, tipo_cliente, tipo_documento, numero_documento, nombre_razon_social, direccion, telefono, correo) VALUES ($(Esc $r.codigo_cliente), $(Esc $r.tipo_cliente), $(Esc $r.tipo_documento), $(Esc $r.numero_documento), $(Esc $r.nombre), $(Esc $r.direccion), $(Esc $r.telefono), $(Esc $r.correo_electronico));")
}

# 06. CATEGORIA
[void]$sb.AppendLine("`n-- 06. CATEGORIA")
foreach ($r in Import-Csv "06_categoria.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO CATEGORIA (id_categoria, nombre) VALUES ($(Esc $r.codigo_categoria), $(Esc $r.nombre));")
}

# 07. MARCA
[void]$sb.AppendLine("`n-- 07. MARCA")
foreach ($r in Import-Csv "07_marca.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO MARCA (id_marca, nombre) VALUES ($(Esc $r.codigo_marca), $(Esc $r.nombre));")
}

# 08. MODELO
[void]$sb.AppendLine("`n-- 08. MODELO")
foreach ($r in Import-Csv "08_modelo.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO MODELO (id_modelo, nombre, descripcion, tarifa_diaria, CATEGORIA_id_categoria, MARCA_id_marca) VALUES ($(Esc $r.codigo_modelo), $(Esc $r.nombre), $(Esc $r.descripcion), $(EscNum $r.tarifa_diaria), $(Esc $r.codigo_categoria), $(Esc $r.codigo_marca));")
}

# 09. UNIDAD
[void]$sb.AppendLine("`n-- 09. UNIDAD")
foreach ($r in Import-Csv "09_unidad_maquinaria.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO UNIDAD (id_unidad, numero_serie, fecha_adquisicion, estado_operativo, MODELO_id_modelo, SUCURSAL_id_sucursal) VALUES ($(Esc $r.codigo_unidad), $(Esc $r.numero_serie), $(EscDate $r.fecha_adquisicion), $(Esc $r.estado_operativo), $(Esc $r.codigo_modelo), $(Esc $r.codigo_sucursal));")
}

# 10. CONTRATO
[void]$sb.AppendLine("`n-- 10. CONTRATO")
foreach ($r in Import-Csv "10_contrato.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO CONTRATO (id_contrato, fecha_inicio, fecha_prevista_devolucion, estado, CLIENTE_id_cliente, SUCURSAL_id_sucursal, EMPLEADO_id_empleado) VALUES ($(Esc $r.numero_contrato), $(EscDate $r.fecha_inicio), $(EscDate $r.fecha_prevista_devolucion), $(Esc $r.estado), $(Esc $r.codigo_cliente), $(Esc $r.codigo_sucursal), $(Esc $r.codigo_empleado));")
}

# 11. PAGO
[void]$sb.AppendLine("`n-- 11. PAGO")
foreach ($r in Import-Csv "11_pago.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO PAGO (id_pago, fecha_pago, monto, metodo_pago, CONTRATO_id_contrato) VALUES ($(Esc $r.codigo_pago), $(EscDate $r.fecha), $(EscNum $r.monto), $(Esc $r.metodo_pago), $(Esc $r.numero_contrato));")
}

# 12. DEVOLUCION
[void]$sb.AppendLine("`n-- 12. DEVOLUCION")
foreach ($r in Import-Csv "12_devolucion.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO DEVOLUCION (id_devolucion, fecha_real_devolucion, EMPLEADO_id_empleado, CONTRATO_id_contrato) VALUES ($(Esc $r.codigo_devolucion), $(EscDate $r.fecha_real_devolucion), $(Esc $r.codigo_empleado), $(Esc $r.numero_contrato));")
}

# 13. DETALLE_CONTRATO (resuelve numero_serie -> id_unidad)
[void]$sb.AppendLine("`n-- 13. DETALLE_CONTRATO")
foreach ($r in Import-Csv "13_contrato_unidad.csv" -Encoding UTF8) {
    [void]$sb.AppendLine("INSERT INTO DETALLE_CONTRATO (tarifa_aplicada, CONTRATO_id_contrato, UNIDAD_id_unidad) SELECT $(EscNum $r.tarifa_aplicada), $(Esc $r.numero_contrato), u.id_unidad FROM UNIDAD u WHERE u.numero_serie = $(Esc $r.numero_serie);")
}

# 14. INSPECCION (genera id_inspeccion y resuelve numero_serie -> id_unidad)
[void]$sb.AppendLine("`n-- 14. INSPECCION")
$i = 1
foreach ($r in Import-Csv "14_devolucion_unidad.csv" -Encoding UTF8) {
    $idIns = "INS-" + $i.ToString("D4")
    [void]$sb.AppendLine("INSERT INTO INSPECCION (id_inspeccion, condicion, observaciones, DEVOLUCION_id_devolucion, UNIDAD_id_unidad) SELECT '$idIns', $(Esc $r.condicion), $(Esc $r.observaciones), $(Esc $r.codigo_devolucion), u.id_unidad FROM UNIDAD u WHERE u.numero_serie = $(Esc $r.numero_serie);")
    $i++
}

# 15. MANTENIMIENTO (resuelve INSPECCION_id_inspeccion si codigo_devolucion no es nulo)
[void]$sb.AppendLine("`n-- 15. MANTENIMIENTO")
foreach ($r in Import-Csv "15_mantenimiento.csv" -Encoding UTF8) {
    $insExpr = if ([string]::IsNullOrWhiteSpace($r.codigo_devolucion)) {
        "NULL"
    } else {
        "(SELECT id_inspeccion FROM INSPECCION WHERE DEVOLUCION_id_devolucion = $(Esc $r.codigo_devolucion) AND UNIDAD_id_unidad = $(Esc $r.codigo_unidad))"
    }
    [void]$sb.AppendLine("INSERT INTO MANTENIMIENTO (id_mantenimiento, tipo, fecha_inicio, fecha_fin, descripcion, costo, estado, UNIDAD_id_unidad, EMPLEADO_id_empleado, INSPECCION_id_inspeccion) VALUES ($(Esc $r.codigo_mantenimiento), $(Esc $r.tipo), $(EscDate $r.fecha_inicio), $(EscDate $r.fecha_finalizacion), $(Esc $r.descripcion), $(EscNum $r.costo), $(Esc $r.estado), $(Esc $r.codigo_unidad), $(Esc $r.codigo_empleado), $insExpr);")
}

[void]$sb.AppendLine("`nCOMMIT;")
[System.IO.File]::WriteAllText((Join-Path (Get-Location) $outFile), $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Output "Listo: $outFile generado correctamente."