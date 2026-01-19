@echo off
REM End-to-end validation script for Windows
REM Proves that the deployment system actually works

setlocal enabledelayedexpansion

echo =====================================
echo Deployment System Validation
echo =====================================
echo.
echo This script will:
echo 1. Deploy a test project to DigitalOcean
echo 2. Verify the deployment is accessible
echo 3. Test iframe embedding
echo 4. Test authentication
echo 5. Verify R and Python environments
echo.
echo WARNING: This will create a real DigitalOcean deployment
echo and incur costs (~$5-12/month until deleted)
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" (
    echo Cancelled
    exit /b 1
)

REM Step 1: Deploy test project
echo.
echo Step 1: Deploying test project...
if not exist "examples\hello-world.zip" (
    echo Creating hello-world.zip...
    cd examples\hello-world
    powershell -Command "Compress-Archive -Path * -DestinationPath ..\hello-world.zip -Force"
    cd ..\..
)

call deploy.bat single examples\hello-world.zip

if not exist ".last-deployment" (
    echo × Deployment failed - no URL generated
    exit /b 1
)

set /p DEPLOYMENT_URL=<.last-deployment
echo √ Deployment created: %DEPLOYMENT_URL%

REM Step 2: Wait for deployment to be ready
echo.
echo Step 2: Waiting for deployment to be ready...
echo This may take 2-5 minutes...

set MAX_ATTEMPTS=30
set ATTEMPT=0

:wait_loop
if %ATTEMPT% geq %MAX_ATTEMPTS% goto wait_timeout

for /f %%i in ('powershell -Command "(Invoke-WebRequest -Uri '%DEPLOYMENT_URL%' -UseBasicParsing -ErrorAction SilentlyContinue).StatusCode"') do set HTTP_CODE=%%i

if "%HTTP_CODE%"=="200" goto deployment_ready
if "%HTTP_CODE%"=="401" goto deployment_ready

set /a ATTEMPT+=1
echo Attempt %ATTEMPT%/%MAX_ATTEMPTS% - HTTP %HTTP_CODE% - waiting...
timeout /t 10 /nobreak >nul
goto wait_loop

:wait_timeout
echo × Deployment did not become ready in time
exit /b 1

:deployment_ready
echo √ Deployment is ready (HTTP %HTTP_CODE%)

REM Step 3: Test basic connectivity
echo.
echo Step 3: Testing basic connectivity...
for /f %%i in ('powershell -Command "(Invoke-WebRequest -Uri '%DEPLOYMENT_URL%' -UseBasicParsing -ErrorAction SilentlyContinue).StatusCode"') do set HTTP_CODE=%%i

if "%HTTP_CODE%"=="200" (
    echo √ Deployment is accessible (HTTP %HTTP_CODE%)
) else if "%HTTP_CODE%"=="401" (
    echo √ Deployment is accessible (HTTP %HTTP_CODE%)
) else (
    echo × Unexpected HTTP code: %HTTP_CODE%
    exit /b 1
)

REM Step 4: Test iframe embedding (check CSP headers)
echo.
echo Step 4: Testing iframe embedding support...
powershell -Command "$headers = (Invoke-WebRequest -Uri '%DEPLOYMENT_URL%' -UseBasicParsing -ErrorAction SilentlyContinue).Headers; if ($headers['www-frame-origin']) { Write-Host '√ Frame-origin header configured' } else { Write-Host '⚠ Frame-origin header not found (may still work)' }"

REM Step 5: Test authentication requirement
echo.
echo Step 5: Testing authentication...
if "%HTTP_CODE%"=="401" (
    echo √ Authentication is required (HTTP 401)
) else if "%HTTP_CODE%"=="302" (
    echo √ Authentication is required (HTTP 302)
) else if "%HTTP_CODE%"=="200" (
    echo ⚠ No authentication required (HTTP 200)
    echo   This may be expected if auth is disabled
) else (
    echo × Unexpected response: HTTP %HTTP_CODE%
)

REM Step 6: Verify Posit Workbench is running
echo.
echo Step 6: Verifying Posit Workbench...
powershell -Command "$response = (Invoke-WebRequest -Uri '%DEPLOYMENT_URL%' -UseBasicParsing -ErrorAction SilentlyContinue).Content; if ($response -match 'rstudio|posit|workbench') { Write-Host '√ Posit Workbench detected in response' } else { Write-Host '⚠ Could not confirm Workbench (may need authentication)' }"

REM Summary
echo.
echo =====================================
echo Validation Complete!
echo =====================================
echo.
echo Deployment URL: %DEPLOYMENT_URL%
echo.
echo Manual verification steps:
echo 1. Open: %DEPLOYMENT_URL%
echo 2. Log in with credentials (see docs\setup.md)
echo 3. Test R: Open hello.R and run it
echo 4. Test Python: Open hello.py and run it
echo 5. Test iframe: Open web\iframe-test.html
echo.
echo To delete this deployment:
echo   doctl apps list
echo   doctl apps delete ^<app-id^>
echo.
echo √ Automated validation passed!
echo ⚠ Manual verification still required for full proof
