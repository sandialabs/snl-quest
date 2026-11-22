@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_energy"
set "REQ_PATH=%~dp0..\reqs\energy_reqs.txt"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.10"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

"%QUEST_VENV_PYTHON%" -m pip install -r "%REQ_PATH%"
if errorlevel 1 exit /b 1

if not exist "%VENV_PATH%\equity\.git" (
    git clone https://github.com/sandialabs/snl-quest-equity.git "%VENV_PATH%\equity"
    if errorlevel 1 exit /b 1
)

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
