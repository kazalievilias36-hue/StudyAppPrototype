@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not installed. Install the current LTS version, then run this file again.
  pause
  exit /b 1
)
if not exist ".env" (
  copy ".env.example" ".env" >nul
  echo Created backend\.env. Add your Groq API key there, then run this file again.
  notepad ".env"
  pause
  exit /b 0
)
node server.mjs
pause
