@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "VENV_PATH=%~1"
set "GLPK_DEST=%VENV_PATH%\glpk"
set "URL=https://sourceforge.net/projects/winglpk/files/winglpk/GLPK-4.65/winglpk-4.65.zip/download"
set "OUTPUT=%VENV_PATH%\glpk.zip"

if exist "%GLPK_DEST%\GLPK-4.65\w64\glpsol.exe" (
    endlocal & exit /b 0
)

curl -fL --retry 3 --retry-delay 2 --insecure -o "%OUTPUT%" "%URL%"
if errorlevel 1 (
    echo Failed to download GLPK.
    if exist "%OUTPUT%" del "%OUTPUT%"
    endlocal & exit /b 1
)

if exist "%GLPK_DEST%" rmdir /s /q "%GLPK_DEST%"
powershell -NoProfile -Command "try { Expand-Archive -LiteralPath '%OUTPUT%' -DestinationPath '%GLPK_DEST%' -Force -ErrorAction Stop } catch { Write-Error $_; exit 1 }"
if errorlevel 1 (
    echo Failed to extract GLPK.
    if exist "%OUTPUT%" del "%OUTPUT%"
    endlocal & exit /b 1
)

del "%OUTPUT%"
set "GLPSOL_EXE="
for /r "%GLPK_DEST%" %%F in (glpsol.exe) do (
    set "GLPSOL_EXE=%%F"
    goto found
)

:found
if not defined GLPSOL_EXE (
    echo GLPK extraction completed, but glpsol.exe was not found.
    endlocal & exit /b 1
)

echo GLPK installation successful: %GLPSOL_EXE%
endlocal & exit /b 0
