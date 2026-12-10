@echo off
setlocal
title Network Failure Analyzer

cd /d "%~dp0"

echo.
echo ==========================================
echo       Network Failure Analyzer
echo ==========================================
echo.

set "PYTHON_CMD="

where python >nul 2>&1
if not errorlevel 1 set "PYTHON_CMD=python"

if defined PYTHON_CMD (
    %PYTHON_CMD% -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1
    if not errorlevel 1 goto python_ready
    set "PYTHON_CMD="
)

where py >nul 2>&1
if errorlevel 1 goto no_python
set "PYTHON_CMD=py -3"
%PYTHON_CMD% -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1
if errorlevel 1 goto no_python
goto python_ready

:no_python
echo Python 3.10 or newer was not found on this computer.
echo.
echo Install Python 3.10 or newer from:
echo https://www.python.org/downloads/
echo.
echo During installation, select "Add Python to PATH".
echo Then close this window and double-click this file again.
echo.
pause
exit /b 1

:python_ready

if not exist ".venv\Scripts\python.exe" (
    echo First-time setup: creating the application environment...
    %PYTHON_CMD% -m venv .venv
    if errorlevel 1 goto setup_error
)

if not exist ".venv\Scripts\python.exe" (
    echo Could not create the Python environment.
    goto setup_error
)

if not exist ".venv\.setup-complete" (
    echo.
    echo First-time setup: installing required packages.
    echo This may take a few minutes.
    ".venv\Scripts\python.exe" -m pip install -r requirements.txt
    if errorlevel 1 goto setup_error
    > ".venv\.setup-complete" echo complete
)

echo.
echo Starting Network Failure Analyzer...
echo Your browser should open automatically.
echo Keep this window open while using the application.
echo.
".venv\Scripts\python.exe" -m streamlit run application.py

echo.
echo Network Failure Analyzer has stopped.
pause
exit /b 0

:setup_error
echo.
echo Setup could not be completed.
echo Check your internet connection and try running this file again.
echo If the problem continues, see the Troubleshooting section in README.md.
echo.
pause
exit /b 1
