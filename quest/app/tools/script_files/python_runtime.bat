@echo off
setlocal EnableExtensions

set "PYTHON_VERSION=%~1"
set "VENV_PATH=%~2"

if "%PYTHON_VERSION%"=="" goto missing_version
if "%VENV_PATH%"=="" goto missing_venv

if not defined LOCALAPPDATA set "LOCALAPPDATA=%USERPROFILE%\AppData\Local"

set "RUNTIME_ROOT=%LOCALAPPDATA%\QuESt\python"
set "UV_EXE=%RUNTIME_ROOT%\uv.exe"

if exist "%RUNTIME_ROOT%" goto runtime_ready
mkdir "%RUNTIME_ROOT%"
if errorlevel 1 goto runtime_error

:runtime_ready
if exist "%UV_EXE%" goto uv_ready

echo Installing uv...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $env:UV_INSTALL_DIR='%RUNTIME_ROOT%'; $env:UV_NO_MODIFY_PATH='1'; irm https://astral.sh/uv/install.ps1 | iex"
if errorlevel 1 goto uv_error

if exist "%UV_EXE%" goto uv_ready
goto uv_missing

:uv_ready
echo Installing Python %PYTHON_VERSION%...
"%UV_EXE%" python install "%PYTHON_VERSION%"
if errorlevel 1 goto python_error

if not exist "%VENV_PATH%" goto create_venv
rmdir /s /q "%VENV_PATH%"
if errorlevel 1 goto remove_venv_error

:create_venv
echo Creating virtual environment...
"%UV_EXE%" venv --seed --python "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 goto venv_error

if exist "%VENV_PATH%\Scripts\python.exe" goto success
goto venv_missing

:success
endlocal & set "QUEST_RUNTIME_PYTHON=%VENV_PATH%\Scripts\python.exe" & set "QUEST_UV=%UV_EXE%" & set "QUEST_VENV_PYTHON=%VENV_PATH%\Scripts\python.exe"
exit /b 0

:missing_version
echo A Python version is required.
exit /b 1

:missing_venv
echo A virtual environment path is required.
exit /b 1

:runtime_error
echo Could not create the runtime directory.
exit /b 1

:uv_error
echo Failed to install uv.
exit /b 1

:uv_missing
echo uv was not found after installation.
exit /b 1

:python_error
echo Failed to install Python %PYTHON_VERSION%.
exit /b 1

:remove_venv_error
echo Could not remove the existing virtual environment.
exit /b 1

:venv_error
echo Failed to create the virtual environment.
exit /b 1

:venv_missing
echo Virtual environment Python was not created.
exit /b 1