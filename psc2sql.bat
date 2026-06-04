@echo off
setlocal

rem Drag one or more .psc files onto this file to convert them to .sql.
rem You can also run it from a terminal: psc2sql.bat backup.psc

if "%~1"=="" (
    echo Drag and drop one or more .psc files onto this file to convert them.
    echo Or run it from a terminal:  psc2sql.bat backup.psc
    echo.
    pause
    exit /b 1
)

set "PY=python"
where python >nul 2>nul || set "PY=py"
where %PY% >nul 2>nul || (
    echo Could not find Python. Install Python 3 from https://www.python.org/ and
    echo tick "Add python.exe to PATH" in the installer, then try again.
    echo.
    pause
    exit /b 1
)

:next
if "%~1"=="" goto end
echo Converting "%~nx1"
%PY% "%~dp0psc2sql.py" "%~1"
echo.
shift
goto next

:end
echo Done.
pause
