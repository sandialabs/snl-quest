@echo off
setlocal EnableExtensions

for %%I in ("%~dp0..\..\..\app_envs") do set "APP_ENVS_PATH=%%~fI"
set "VENV_PATH=%APP_ENVS_PATH%\env_data"
set "CHECKOUT_PATH=%VENV_PATH%\snl-quest\snl_libraries\snl_data_manager"
set "REPO_URL=https://github.com/sandialabs/snl-quest.git"
set "BRANCH_NAME=snl_libraries"
set "PYTHON_VERSION=%QUEST_PYTHON_VERSION%"
if not defined PYTHON_VERSION set "PYTHON_VERSION=3.10"

call "%~dp0python_runtime.bat" "%PYTHON_VERSION%" "%VENV_PATH%"
if errorlevel 1 exit /b 1

if not exist "%VENV_PATH%\snl-quest" (
    git clone --no-checkout -b %BRANCH_NAME% %REPO_URL% "%VENV_PATH%\snl-quest"
    if errorlevel 1 exit /b 1
)

pushd "%VENV_PATH%\snl-quest"
git sparse-checkout init
git sparse-checkout set snl_libraries/snl_data_manager
git checkout %BRANCH_NAME%
popd

if not exist "%CHECKOUT_PATH%" (
    echo Sparse checkout failed. Directory snl_libraries\snl_data_manager does not exist.
    exit /b 1
)

"%QUEST_VENV_PYTHON%" -m pip install "%CHECKOUT_PATH%"
if errorlevel 1 exit /b 1

call "%~dp0glpk_runtime.bat" "%VENV_PATH%"
if errorlevel 1 exit /b 1

endlocal & exit /b 0
