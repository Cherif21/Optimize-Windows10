@echo off
REM Lance le script d'optimisation Windows 10 en tant qu'administrateur
REM Double-cliquez sur ce fichier pour demarrer.

cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ""%~dp0Optimize-Windows10.ps1""'"
