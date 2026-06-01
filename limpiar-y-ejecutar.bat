@echo off
:: ═══════════════════════════════════════════════════════════════════════
::  SCRIPT DE LIMPIEZA Y EJECUCIÓN - SIN ROMPER NADA
:: ═══════════════════════════════════════════════════════════════════════

setlocal enabledelayedexpansion
color 0A
cls

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║  CRUDFINANZAS - Limpieza de Cache Web                     ║
echo ║  Flutter: Eliminando versiones cacheadas                  ║
echo ║  Fecha: %date% %time%                                      ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

:: ════════════════════════════════════════════════════════════════════════
:: PASO 1: VERIFICAR QUE FLUTTER ESTÁ DISPONIBLE
:: ════════════════════════════════════════════════════════════════════════
echo [VERIFICACIÓN] Buscando Flutter...
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ✗ ERROR: Flutter no encontrado en PATH
    echo   Por favor, agrega Flutter al PATH o ejecuta desde la carpeta del proyecto
    pause
    exit /b 1
)
echo ✓ Flutter encontrado

:: ════════════════════════════════════════════════════════════════════════
:: PASO 2: LIMPIAR BUILD ANTERIOR
:: ════════════════════════════════════════════════════════════════════════
echo.
echo [1/5] Limpiando build anterior...
flutter clean >nul 2>&1
echo ✓ Build limpiado

:: ════════════════════════════════════════════════════════════════════════
:: PASO 3: ELIMINAR CARPETAS DE CACHÉ
:: ════════════════════════════════════════════════════════════════════════
echo [2/5] Eliminando carpetas de caché...

if exist ".dart_tool" (
    rmdir /s /q ".dart_tool" >nul 2>&1
    echo ✓ .dart_tool eliminado
)

if exist "build" (
    rmdir /s /q "build" >nul 2>&1
    echo ✓ build eliminado
)

if exist ".flutter-plugins" (
    del /f /q ".flutter-plugins" >nul 2>&1
    echo ✓ .flutter-plugins eliminado
)

if exist ".flutter-plugins-dependencies" (
    del /f /q ".flutter-plugins-dependencies" >nul 2>&1
    echo ✓ .flutter-plugins-dependencies eliminado
)

:: ════════════════════════════════════════════════════════════════════════
:: PASO 4: OBTENER DEPENDENCIAS
:: ════════════════════════════════════════════════════════════════════════
echo [3/5] Obteniendo dependencias...
flutter pub get >nul 2>&1
echo ✓ Dependencias obtenidas

:: ════════════════════════════════════════════════════════════════════════
:: PASO 5: DETECTAR DISPOSITIVOS
:: ════════════════════════════════════════════════════════════════════════
echo [4/5] Buscando dispositivos disponibles...
echo.

flutter devices
set /p device_input="Ingresa el device ID (presiona Enter para Chrome por defecto): "

if "%device_input%"=="" (
    set "device=chrome"
) else (
    set "device=%device_input%"
)

echo.
echo [5/5] Ejecutando app en %device%...
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║  INFORMACIÓN DE DEPURACIÓN:                               ║
echo ║  Si ves pantallas viejas, presiona R en la terminal       ║
echo ║  para hot reload o Q para salir                           ║
echo ║                                                            ║
echo ║  En Chrome: Abre DevTools (F12) y limpia caché:          ║
echo ║  Application > Storage > Clear site data                  ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

:: ════════════════════════════════════════════════════════════════════════
:: EJECUTAR LA APP
:: ════════════════════════════════════════════════════════════════════════
flutter run -d %device% --no-fast-start

if errorlevel 1 (
    echo.
    echo ✗ Error al ejecutar la app
    echo.
) else (
    echo.
    echo ✓ App ejecutada correctamente
    echo.
)

pause
