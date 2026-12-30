@echo off
cd /d "%~dp0"
if not exist rojo.exe (
  echo rojo.exe is missing. See step 3 in README.md, then run this again.
  pause
  exit /b 1
)
rojo.exe plugin install
if not exist Passengers.rbxl rojo.exe build -o Passengers.rbxl
if not exist Passengers.rbxl (
  echo The game file could not be built. Copy the red text above and send it to Claude.
  pause
  exit /b 1
)
start "" Passengers.rbxl
echo.
echo Leave this window open while you work in Studio.
rojo.exe serve
pause
