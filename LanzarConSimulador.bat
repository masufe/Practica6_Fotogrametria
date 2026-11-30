@echo off
setlocal
rem Abre Practica6 en UE 5.8 usando el Meta XR Simulator v81 portable de esta carpeta.
rem No instala nada ni toca el registro: el OpenXR loader usa XR_RUNTIME_JSON antes que el
rem runtime activo del sistema, y la variable solo vive en los procesos lanzados desde aqui.
rem Uso: doble clic. Si UE 5.8 no esta en la ruta por defecto: set UE_ROOT=D:\Ruta\UE_5.8

set "PROJECT=%~dp0Practica6.uproject"
set "XRSIM_DIR=%~dp0meta_xr_simulator_windows_81.0.0.865.254"
set "XR_RUNTIME_JSON=%XRSIM_DIR%\meta_openxr_simulator.json"

if not exist "%XR_RUNTIME_JSON%" (
    echo [ERROR] No se encuentra el simulador: "%XR_RUNTIME_JSON%"
    pause
    exit /b 1
)

echo OpenXR runtime: %XR_RUNTIME_JSON%

rem Habitacion sintetica (Synthetic Environment Server) para el passthrough y la escena de MRUK.
rem Tiene que estar en marcha ANTES de lanzar VR Preview: el plugin Meta XR solo arranca el
rem passthrough al crear la sesion XR. Opciones: LivingRoom (salon, por defecto), Bedroom, GameRoom.
rem Para otra habitacion: set XR_SALA=Bedroom  y despues ejecuta este .bat
if not defined XR_SALA set "XR_SALA=LivingRoom"
set "SES_EXE=%XRSIM_DIR%\synthetic_env_server~\synth_env_server.exe"
if exist "%SES_EXE%" (
    taskkill /IM synth_env_server.exe /F >nul 2>&1
    echo Habitacion sintetica: %XR_SALA%
    start "" /MIN "%SES_EXE%" %XR_SALA%
) else (
    echo [AVISO] No se encuentra el servidor de habitaciones: "%SES_EXE%"
)

if not defined UE_ROOT set "UE_ROOT=C:\Program Files\Epic Games\UE_5.8"
set "UE_EDITOR=%UE_ROOT%\Engine\Binaries\Win64\UnrealEditor.exe"

if exist "%UE_EDITOR%" (
    echo Editor: %UE_EDITOR%
    start "" "%UE_EDITOR%" "%PROJECT%" %*
) else (
    rem Sin ruta conocida: se abre el .uproject con UnrealVersionSelector, que hereda XR_RUNTIME_JSON.
    echo Editor: asociacion de .uproject ^(UnrealVersionSelector^)
    start "" "%PROJECT%"
)
