@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_perf"
set "PERF_BRANCH=QuESt_Performance"
set "PERF_PACKAGE_URL=https://github.com/sandialabs/snl-quest/archive/refs/heads/%PERF_BRANCH%.zip"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.10"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

"%QUEST_VENV_PYTHON%" -m pip install --upgrade --force-reinstall "%PERF_PACKAGE_URL%"
if errorlevel 1 exit /b 1
"%QUEST_VENV_PYTHON%" -c "import numpy, matplotlib, performance; print('Performance Python imports verified:', numpy.__version__, matplotlib.__version__)"
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
