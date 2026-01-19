@echo off
REM Script to dynamically create zip files for all folders in examples directory
REM Calls PowerShell script for better handling

powershell -ExecutionPolicy Bypass -File "%~dp0create_lesson_zips.ps1"

pause
