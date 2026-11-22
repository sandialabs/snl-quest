@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_progress"
set "PROGRESS_REPO_PATH=%VENV_PATH%\snl_quest_progress"
set "PROGRESS_REPO_URL=https://github.com/sandialabs/snl-progress.git"
set "PROGRESS_BRANCH=main"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.11"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

if exist "%PROGRESS_REPO_PATH%\.git" (
    git -C "%PROGRESS_REPO_PATH%" fetch --all --tags --prune
    if errorlevel 1 exit /b 1
    git -C "%PROGRESS_REPO_PATH%" reset --hard origin/%PROGRESS_BRANCH%
    if errorlevel 1 exit /b 1
) else (
    if exist "%PROGRESS_REPO_PATH%" rmdir /s /q "%PROGRESS_REPO_PATH%"
    git clone --branch %PROGRESS_BRANCH% "%PROGRESS_REPO_URL%" "%PROGRESS_REPO_PATH%"
    if errorlevel 1 exit /b 1
)

if not exist "%PROGRESS_REPO_PATH%\setup.py" (
    echo Failed to locate Progress sources.
    exit /b 1
)

"%QUEST_VENV_PYTHON%" -m pip install "%PROGRESS_REPO_PATH%"
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
