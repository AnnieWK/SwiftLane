@echo off
title SwiftLane Backend
cd /d "%~dp0swiftlane_backend"

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is not available yet.
  echo Restart the computer once, then double-click this file again.
  pause
  exit /b 1
)

if not exist node_modules (
  echo Preparing SwiftLane for the first time...
  call npm install
)

echo.
echo SwiftLane backend is starting.
echo Keep this window open while using the customer and rider apps.
echo When you see "Ready", open SwiftLane in your browser.
echo.
call npm run dev
pause
