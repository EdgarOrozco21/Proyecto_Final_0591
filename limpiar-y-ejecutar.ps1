#!/usr/bin/env pwsh
# ═══════════════════════════════════════════════════════════════════════
#  SCRIPT DE LIMPIEZA Y EJECUCIÓN - SIN ROMPER NADA
#  Compatible con PowerShell 5.1+ en Windows
# ═══════════════════════════════════════════════════════════════════════

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  CRUDFINANZAS - Limpieza de Cache Web                     ║" -ForegroundColor Cyan
Write-Host "║  Flutter: Eliminando versiones cacheadas                  ║" -ForegroundColor Cyan
Write-Host ("║  Fecha: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')                      ║" | Substring -1 80) -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# ════════════════════════════════════════════════════════════════════════
# FUNCIÓN: Verificar si existe comando
# ════════════════════════════════════════════════════════════════════════
function Test-CommandExists {
    param($command)
    $null = Get-Command $command -ErrorAction SilentlyContinue
    return $?
}

# ════════════════════════════════════════════════════════════════════════
# PASO 1: Verificar Flutter
# ════════════════════════════════════════════════════════════════════════
Write-Host "[VERIFICACIÓN] Buscando Flutter..." -ForegroundColor Yellow
if (-not (Test-CommandExists flutter)) {
    Write-Host "✗ ERROR: Flutter no encontrado en PATH" -ForegroundColor Red
    Write-Host "  Por favor, agrega Flutter al PATH" -ForegroundColor Red
    Read-Host "Presiona Enter para salir"
    exit 1
}
Write-Host "✓ Flutter encontrado" -ForegroundColor Green
flutter --version

# ════════════════════════════════════════════════════════════════════════
# PASO 2: Limpiar build anterior
# ════════════════════════════════════════════════════════════════════════
Write-Host ""
Write-Host "[1/5] Limpiando build anterior..." -ForegroundColor Yellow
flutter clean > $null 2>&1
Write-Host "✓ Build limpiado" -ForegroundColor Green

# ════════════════════════════════════════════════════════════════════════
# PASO 3: Eliminar carpetas de caché
# ════════════════════════════════════════════════════════════════════════
Write-Host "[2/5] Eliminando carpetas de caché..." -ForegroundColor Yellow

@(".dart_tool", "build") | ForEach-Object {
    if (Test-Path $_) {
        Remove-Item -Path $_ -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "✓ $_ eliminado" -ForegroundColor Green
    }
}

@(".flutter-plugins", ".flutter-plugins-dependencies") | ForEach-Object {
    if (Test-Path $_) {
        Remove-Item -Path $_ -Force -ErrorAction SilentlyContinue
        Write-Host "✓ $_ eliminado" -ForegroundColor Green
    }
}

# ════════════════════════════════════════════════════════════════════════
# PASO 4: Obtener dependencias
# ════════════════════════════════════════════════════════════════════════
Write-Host "[3/5] Obteniendo dependencias..." -ForegroundColor Yellow
flutter pub get > $null 2>&1
Write-Host "✓ Dependencias obtenidas" -ForegroundColor Green

# ════════════════════════════════════════════════════════════════════════
# PASO 5: Detectar dispositivos
# ════════════════════════════════════════════════════════════════════════
Write-Host "[4/5] Buscando dispositivos disponibles..." -ForegroundColor Yellow
Write-Host ""

$devices = flutter devices 2>&1

Write-Host $devices
Write-Host ""

$device_input = Read-Host "Ingresa el device ID (presiona Enter para Chrome por defecto)"

if ([string]::IsNullOrWhiteSpace($device_input)) {
    $device = "chrome"
} else {
    $device = $device_input.Trim()
}

Write-Host ""
Write-Host "[5/5] Ejecutando app en $device..." -ForegroundColor Yellow
Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  INFORMACIÓN DE DEPURACIÓN:                               ║" -ForegroundColor Cyan
Write-Host "║  Si ves pantallas viejas:                                 ║" -ForegroundColor Cyan
Write-Host "║  - En terminal: Presiona 'R' para hot reload             ║" -ForegroundColor Cyan
Write-Host "║  - En Chrome: F12 > Application > Clear site data         ║" -ForegroundColor Cyan
Write-Host "║  - Luego: Ctrl+Shift+R para hard refresh                ║" -ForegroundColor Cyan
Write-Host "║                                                            ║" -ForegroundColor Cyan
Write-Host "║  Teclas disponibles:                                      ║" -ForegroundColor Cyan
Write-Host "║  r - Hot reload                                           ║" -ForegroundColor Cyan
Write-Host "║  R - Hot restart                                          ║" -ForegroundColor Cyan
Write-Host "║  q - Salir                                                ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# ════════════════════════════════════════════════════════════════════════
# EJECUTAR LA APP
# ════════════════════════════════════════════════════════════════════════
flutter run -d $device --no-fast-start

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✓ App ejecutada correctamente" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "✗ Error al ejecutar la app (Código: $LASTEXITCODE)" -ForegroundColor Red
}

Write-Host ""
Read-Host "Presiona Enter para salir"
