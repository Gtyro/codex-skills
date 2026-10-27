@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\copy_skills.ps1" -Mode Install %*
exit /b %errorlevel%
