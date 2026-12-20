@echo off
setlocal
cd /d "%~dp0"

echo Starting Hexo blog from:
echo %CD%
echo.

if not exist "package.json" (
    echo ERROR: package.json was not found. Keep this script in the blog project folder.
    pause
    exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
    echo ERROR: npm was not found. Install Node.js LTS, then reopen this script.
    pause
    exit /b 1
)

if not exist "node_modules\hexo\package.json" (
    echo ERROR: Blog dependencies are missing. Open PowerShell in this folder and run:
    echo npm install
    pause
    exit /b 1
)

echo When Hexo is ready, visit http://localhost:4000
echo Press Ctrl+C in this window to stop the server.
echo.
call npm run server
set "EXIT_CODE=%ERRORLEVEL%"

if not "%EXIT_CODE%"=="0" (
    echo.
    echo The blog server exited with an error. Read the message above.
)

pause
exit /b %EXIT_CODE%
