@echo off
cd /d "%~dp0"
if not exist build\web\main.dart.js (
  call flutter build web --release --web-renderer canvaskit --pwa-strategy=none --no-web-resources-cdn
  if errorlevel 1 (
    pause
    exit /b 1
  )
)
python tool\web_fonts.py
python tool\preview_server.py --open
if errorlevel 1 pause
