# =====================================================================
#  Genera un enlace personalizado para cada invitado (no necesita Python)
#
#  Cómo usarlo (desde la carpeta del proyecto):
#     powershell -ExecutionPolicy Bypass -File herramientas\generar_invitados.ps1
#
#  1. Lee la lista de herramientas\invitados.csv  (nombre;cupos)
#  2. Crea la carpeta  i\  con una página por invitado
#  3. Deja todos los enlaces en herramientas\enlaces.txt
# =====================================================================

# Dirección donde está publicada la tarjeta (sin "/" al final).
# Si algún día compran un dominio propio, cámbienlo aquí.
$BASE = "https://jaguiler30.github.io/tarjeta_de_invitacion_boda"

$raiz    = Split-Path -Parent $PSScriptRoot
$lista   = Join-Path $raiz "herramientas\invitados.csv"
$salida  = Join-Path $raiz "i"
$enlaces = Join-Path $raiz "herramientas\enlaces.txt"

# 'José Pérez y Esposa' -> 'jose-perez-y-esposa'
function Convertir-Slug([string]$texto) {
    $sinTildes = ($texto.Normalize([Text.NormalizationForm]::FormD).ToCharArray() |
        Where-Object { [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne 'NonSpacingMark' }) -join ''
    return (($sinTildes.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'))
}

$plantilla = @'
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{NOMBRE} · Boda de Jhon &amp; Tatiana</title>
<meta property="og:title" content="{NOMBRE}, ¡estás invitado a la boda de Jhon &amp; Tatiana!">
<meta property="og:description" content="13 de marzo de 2027 · Finca San Gabriel de las Palmas, Apiay - Villavicencio">
<meta property="og:image" content="{BASE}/img/ilustracion.jpg">
<meta property="og:type" content="website">
<meta property="og:url" content="{BASE}/i/{SLUG}/">
<meta http-equiv="refresh" content="0; url={DESTINO}">
<script>location.replace("{DESTINO}");</script>
</head>
<body style="background:#efe2cf;font-family:sans-serif;text-align:center;padding-top:40vh;color:#4e3324">
Abriendo tu invitación… <a href="{DESTINO}">toca aquí</a> si no abre sola.
</body>
</html>
'@

$utf8 = New-Object System.Text.UTF8Encoding($false)
$usados = @{}
$lineas = @()

# 1) Leer la lista (aunque esté abierta en Excel). Si no se puede, se detiene SIN borrar nada.
try {
    $fs = New-Object IO.FileStream($lista, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    $ms = New-Object IO.MemoryStream
    $fs.CopyTo($ms); $fs.Close()
    $bytes = $ms.ToArray()
} catch {
    Write-Host "No se pudo leer herramientas\invitados.csv." -ForegroundColor Red
    Write-Host "Cierra el archivo en Excel (o en el programa donde esté abierto) y vuelve a ejecutar el comando." -ForegroundColor Yellow
    Write-Host "No se borró ni se cambió nada." -ForegroundColor Yellow
    exit 1
}

# Entiende UTF-8 o el formato de Excel (Windows-1252), para que ñ y tildes salgan bien
try {
    $texto = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes)
} catch {
    $texto = [Text.Encoding]::GetEncoding(1252).GetString($bytes)
}
$texto = $texto.TrimStart([char]0xFEFF)
$filas = @($texto -split "`r?`n" | Where-Object { $_.Trim() } | ConvertFrom-Csv -Delimiter ';')

if ($filas.Count -eq 0) {
    Write-Host "La lista está vacía. No se borró ni se cambió nada." -ForegroundColor Yellow
    exit 1
}

# 2) Ahora sí, regenerar la carpeta i completa
if (Test-Path $salida) { Remove-Item $salida -Recurse -Force }
New-Item -ItemType Directory -Path $salida | Out-Null
foreach ($fila in $filas) {
    $nombre = "$($fila.nombre)".Trim()
    if (-not $nombre) { continue }
    $cupos = "$($fila.cupos)".Trim()
    if (-not $cupos) { $cupos = "1" }

    $slugBase = Convertir-Slug $nombre      # ojo: PowerShell no distingue mayúsculas, no usar $base
    $slug = $slugBase; $n = 2
    while ($usados.ContainsKey($slug)) { $slug = "$slugBase-$n"; $n++ }   # nombres repetidos
    $usados[$slug] = $true

    $nombreHtml = $nombre.Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;')
    $destino = "../../?invitado=" + [Uri]::EscapeDataString($nombre) + "&cupos=" + [Uri]::EscapeDataString($cupos)
    $pagina = $plantilla.Replace('{NOMBRE}', $nombreHtml).
                         Replace('{BASE}', $BASE).Replace('{SLUG}', $slug).Replace('{DESTINO}', $destino)

    $carpeta = Join-Path $salida $slug
    New-Item -ItemType Directory -Path $carpeta | Out-Null
    [IO.File]::WriteAllText((Join-Path $carpeta "index.html"), $pagina, $utf8)

    $lineas += "$nombre ($cupos): $BASE/i/$slug/"
}

[IO.File]::WriteAllLines($enlaces, [string[]]$lineas, $utf8)
$lineas | ForEach-Object { Write-Host $_ }
Write-Host ""
Write-Host "Listo: $($lineas.Count) invitados. Los enlaces quedaron en herramientas\enlaces.txt" -ForegroundColor Green
