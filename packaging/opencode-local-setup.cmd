@echo off
rem opencode-local-setup - Windows launcher that ships no compiled binary.
rem
rem An unsigned .exe downloaded from the internet is the single most common
rem Microsoft Defender false positive, so the release attaches this file
rem instead of a PyInstaller one-file build. It starts Python on
rem opencode-local-setup.py, which must sit in the same folder.
setlocal
set "HERE=%~dp0"
set "SCRIPT=%HERE%opencode-local-setup.py"

if not exist "%SCRIPT%" goto :missing

rem Prefer the Python launcher: plain `python` can be the Microsoft Store
rem stub, which never runs anything.
py -3 --version >nul 2>&1
if not errorlevel 1 goto :runpy
python --version >nul 2>&1
if not errorlevel 1 goto :runpython
goto :nopython

:runpy
py -3 "%SCRIPT%" %*
exit /b %errorlevel%

:runpython
python "%SCRIPT%" %*
exit /b %errorlevel%

:missing
echo.
echo  opencode-local-setup.py was not found next to this file.
echo  Download opencode-local-setup.py from the same release page, put it in
echo  this folder, then double-click this file again.
echo.
exit /b 1

:nopython
echo.
echo  Python 3.7 or newer is required and is not installed.
echo  Install it with:  winget install Python.Python.3.12
echo  then double-click this file again.
echo.
exit /b 1
