@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_micro"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.10"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

"%QUEST_VENV_PYTHON%" -m pip install quest-ssim==1.0.0b3
if errorlevel 1 exit /b 1
"%QUEST_VENV_PYTHON%" -m pip install "kivymd<2" "setuptools<81"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
