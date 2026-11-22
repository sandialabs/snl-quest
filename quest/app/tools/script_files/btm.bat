@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_btm"
set "BTM_BRANCH=QuESt_BTM"
set "BTM_PACKAGE_URL=https://github.com/sandialabs/snl-quest/archive/refs/heads/%BTM_BRANCH%.zip"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.10"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

"%QUEST_VENV_PYTHON%" -m pip install --upgrade --force-reinstall "%BTM_PACKAGE_URL%"
if errorlevel 1 exit /b 1
"%QUEST_VENV_PYTHON%" -c "import numpy, matplotlib, btm; print('BTM Python imports verified:', numpy.__version__, matplotlib.__version__)"
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
