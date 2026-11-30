@echo off
rem Lancador da melhor configuracao (L12b). Coloque este arquivo na pasta do seu dump,
rem ao lado de game_scarlett_master.exe, e ajuste VICTORY_EXE se o victory.exe estiver em outro lugar.
setlocal
set "VICTORY_HOME=%~dp0VIctory-NVIDIA-data"
if not defined VICTORY_EXE set "VICTORY_EXE=%~dp0victory.exe"
if not exist "%VICTORY_HOME%\victory-settings.txt" (
  echo Falta "%VICTORY_HOME%\victory-settings.txt". Copie config\victory-settings-recomendado.txt para la com esse nome.
  pause
  exit /b 1
)
"%VICTORY_EXE%" play "%~dp0game_scarlett_master.exe"
set "launch_exit=%ERRORLEVEL%"
if not "%launch_exit%"=="0" pause
exit /b %launch_exit%
