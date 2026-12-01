@echo off
title KlassTrack - Plateforme Mobile Supabase
echo ========================================================
echo   DEMARRAGE DE L'APPLICATION KLASSTRACK (FLUTTER)
echo ========================================================
echo.
cd /d "%~dp0frontend"
echo Lancement sur Chrome / Web (port 5050)...
flutter run -d chrome --web-port 5050
pause
