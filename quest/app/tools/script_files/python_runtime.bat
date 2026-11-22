@echo off
setlocal EnableExtensions EnableDelayedExpansion

set "PYTHON_VERSION=%~1"
set "VENV_PATH=%~2"
if not defined PYTHON_VERSION (
    echo A Python version is required.
    exit /b 1
)
if not defined VENV_PATH (
    echo A virtual environment path is required.
    exit /b 1
)

if not defined LOCALAPPDATA set "LOCALAPPDATA=%USERPROFILE%\AppData\Local"
set "RUNTIME_ROOT=%LOCALAPPDATA%\QuESt\python"
set "UV_EXE=%RUNTIME_ROOT%\uv.exe"
if not exist "%RUNTIME_ROOT%" mkdir "%RUNTIME_ROOT%"

if not exist "%UV_EXE%" (
    echo Installing the user Python manager (uv)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $env:UV_INSTALL_DIR='%RUNTIME_ROOT%'; $env:UV_NO_MODIFY_PATH='1'; irm https://astral.sh/uv/install.ps1 | iex"
    if errorlevel 1 (
        echo Failed to install uv.
        exit /b 1
    )
)

if not exist "%UV_EXE%" (
    echo uv was installed, but "%UV_EXE%" was not found.
    exit /b 1
)

"%UV_EXE%" python install "%PYTHON_VERSION%"
if errorlevel 1 (
    echo Failed to install managed Python %PYTHON_VERSION%.
    exit /b 1
)

set "RUNTIME_PYTHON="
for /f "usebackq delims=" %%P in (`"%UV_EXE%" python find "%PYTHON_VERSION%"`) do (
    if not defined RUNTIME_PYTHON set "RUNTIME_PYTHON=%%P"
)
if not defined RUNTIME_PYTHON (
    echo Could not locate managed Python %PYTHON_VERSION%.
    exit /b 1
)

set "VENV_PYTHON=%VENV_PATH%\Scripts\python.exe"
set "EXISTING_VERSION="
if exist "%VENV_PYTHON%" (
    for /f "delims=" %%V in ('"%VENV_PYTHON%" -c "import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")" 2^>nul') do (
        set "EXISTING_VERSION=%%V"
    )
    if not "!EXISTING_VERSION!"=="%PYTHON_VERSION%" (
        echo Existing environment uses Python !EXISTING_VERSION!; recreating it with Python %PYTHON_VERSION%...
        rmdir /s /q "%VENV_PATH%"
    )
)

if not exist "%VENV_PYTHON%" (
    "%UV_EXE%" venv --seed --python "%RUNTIME_PYTHON%" "%VENV_PATH%"
    if errorlevel 1 (
        echo Failed to create the virtual environment.
        exit /b 1
    )
)

if not exist "%VENV_PYTHON%" (
    echo Virtual environment creation completed, but its Python executable was not found.
    exit /b 1
)

endlocal & set "QUEST_RUNTIME_PYTHON=%RUNTIME_PYTHON%" & set "QUEST_UV=%UV_EXE%" & set "QUEST_VENV_PYTHON=%VENV_PYTHON%"
exit /b 0
