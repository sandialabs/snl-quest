@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_planning"
set "SETUP_PATH=%VENV_PATH%\snl_quest_planning"
set "PLANNING_REPO_URL=https://github.com/sandialabs/quest_planning.git"
set "PLANNING_BRANCH=reliability"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.11"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

if exist "%SETUP_PATH%" rmdir /s /q "%SETUP_PATH%"
git clone --branch %PLANNING_BRANCH% --single-branch %PLANNING_REPO_URL% "%SETUP_PATH%"
if errorlevel 1 exit /b 1

"%QUEST_VENV_PYTHON%" -m pip install -e "%SETUP_PATH%" --no-deps
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
