@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_pcm"
set "REPO_PATH=%VENV_PATH%\snl_quest_pcm"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.12"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

if not exist "%REPO_PATH%\.git" (
    git clone --branch quest_integration --single-branch https://github.com/sandialabs/quest_PCM "%REPO_PATH%"
    if errorlevel 1 exit /b 1
)

"%QUEST_VENV_PYTHON%" -m pip install "%REPO_PATH%"
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
