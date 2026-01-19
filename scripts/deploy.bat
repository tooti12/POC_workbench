@echo off
REM Universal deployment script for Posit Workbench (Windows)
REM Handles: single projects, batch deployments, lesson zip creation
REM Auto-detects: Shiny apps vs simple R/Python projects

setlocal enabledelayedexpansion

set IMAGE_NAME=posit-workbench
set REGISTRY=registry.digitalocean.com/posit-poc
set DEPLOYMENT_CACHE=.deployment-cache.json

if "%1"=="" goto :show_usage
if "%1"=="single" goto :single
if "%1"=="batch" goto :batch
if "%1"=="create-zips" goto :create_zips
goto :show_usage

:show_usage
echo Usage: deploy.bat ^<command^> [options]
echo.
echo Commands:
echo   single ^<zip-file^> [--force]  Deploy a single project
echo   batch ^<directory^>            Deploy all zips in a directory
echo   create-zips                  Create lesson zips from examples\
echo.
echo Options:
echo   --force                      Force new deployment (skip cache check)
echo.
echo Examples:
echo   deploy.bat single examples\hello-world.zip
echo   deploy.bat single lesson-zips\3.9_ModularizingJSCode.zip
echo   deploy.bat single lesson-zips\3.9_ModularizingJSCode.zip --force
echo   deploy.bat create-zips
echo   deploy.bat batch lesson-zips
echo.
echo Deployment Reuse:
echo   The system automatically caches deployments based on project content.
echo   If you deploy the same zip file again, it will reuse the existing
echo   deployment URL instead of creating a new one. Use --force to override.
echo.
exit /b 1

:single
if "%2"=="" (
    echo Error: Zip file required
    goto :show_usage
)
if "%3"=="--force" (
    call :build_and_deploy_single "%2" true
) else (
    call :build_and_deploy_single "%2" false
)
exit /b %errorlevel%

:batch
if "%2"=="" (
    echo Error: Directory required
    goto :show_usage
)
call :batch_deploy "%2"
exit /b %errorlevel%

:create_zips
call :create_lesson_zips
exit /b %errorlevel%

:build_and_deploy_single
set PROJECT_ZIP=%~1
set FORCE_DEPLOY=%~2

if not exist "%PROJECT_ZIP%" (
    echo Error: Zip file not found: %PROJECT_ZIP%
    exit /b 1
)

REM Generate unique tag
for %%f in ("%PROJECT_ZIP%") do set ZIP_BASENAME=%%~nf

echo ===== Building and Deploying =====
echo Project: %PROJECT_ZIP%
echo.

REM Check for existing deployment
echo Computing content hash...
call :compute_zip_hash "%PROJECT_ZIP%" CONTENT_HASH
echo Content hash: %CONTENT_HASH:~0,16%...
echo.

if not "%FORCE_DEPLOY%"=="true" (
    call :get_cached_deployment "%CONTENT_HASH%" CACHED_URL
    if defined CACHED_URL (
        echo =====================================
        echo Deployment Already Exists!
        echo =====================================
        echo This project has already been deployed.
        echo URL: !CACHED_URL!
        echo.
        echo Reusing existing deployment ^(no rebuild needed^).
        echo.
        
        REM Save to last-deployment files
        echo !CACHED_URL! > .last-deployment
        echo %ZIP_BASENAME% > .last-lesson
        
        echo =====================================
        echo Deployment Reused!
        echo =====================================
        echo URL: !CACHED_URL!
        echo.
        echo Embed code:
        echo ^<iframe src="!CACHED_URL!" width="100%%" height="800"^>^</iframe^>
        echo.
        echo To force a new deployment, use: --force
        echo.
        exit /b 0
    )
)

echo No existing deployment found. Creating new deployment...
echo.

for /f "tokens=*" %%a in ('powershell -Command "Get-Date -Format 'yyyyMMdd-HHmmss'"') do set TIMESTAMP=%%a
set TAG=%ZIP_BASENAME%-%TIMESTAMP%
set FULL_IMAGE_NAME=%REGISTRY%/%IMAGE_NAME%:%TAG%

echo Image: %FULL_IMAGE_NAME%
echo.

REM Detect project type
echo Detecting project type...
powershell -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; $zip = [System.IO.Compression.ZipFile]::OpenRead('%PROJECT_ZIP%'); $hasShiny = $zip.Entries | Where-Object { $_.FullName -match 'app\.R|ui\.R|server\.R|DESCRIPTION' }; $zip.Dispose(); if ($hasShiny) { exit 0 } else { exit 1 }"

if errorlevel 1 (
    set "PROJECT_TYPE=simple"
    echo Type: Simple R/Python project
) else (
    set "PROJECT_TYPE=shiny"
    echo Type: Shiny application
)
echo.

REM Use single unified Dockerfile for all projects
set "DOCKERFILE=docker\Dockerfile"
set "HTTP_PORT=8787"

REM Create temporary build directory
set BUILD_DIR=%TEMP%\posit-build-%RANDOM%
mkdir "%BUILD_DIR%"

REM Copy necessary files
copy "%PROJECT_ZIP%" "%BUILD_DIR%\project.zip" > nul
copy "%DOCKERFILE%" "%BUILD_DIR%\Dockerfile" > nul

REM Copy authentication configuration if exists
if exist "auth\basic-auth.conf" (
    copy "auth\basic-auth.conf" "%BUILD_DIR%\basic-auth.conf" > nul
    echo Authentication config copied
)

REM Copy license if exists (check multiple locations)
if exist "licenses\2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA .lic" (
    copy "licenses\2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA .lic" "%BUILD_DIR%\2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA.lic" > nul
    echo License file copied
) else if exist "2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA" (
    copy "2026-03-13_pwb-advanced_athlyticz_EQF7-E6IQ-4KNS-3HYH-JSQS-Q6V4-YITA" "%BUILD_DIR%\" > nul
    echo License file copied
) else (
    echo Warning: No license file found
)

REM Copy renv.lock if exists
if "%PROJECT_TYPE%"=="shiny" (
    if exist "examples\renv.lock" (
        copy "examples\renv.lock" "%BUILD_DIR%\" > nul
    )
)

REM Build image
echo Building Docker image...
docker build -t "%FULL_IMAGE_NAME%" "%BUILD_DIR%"

if errorlevel 1 (
    echo Build failed!
    rmdir /s /q "%BUILD_DIR%"
    exit /b 1
)

REM Cleanup build directory
rmdir /s /q "%BUILD_DIR%"

REM Save image info
echo %FULL_IMAGE_NAME% > .last-image
echo %ZIP_BASENAME% > .last-lesson

echo.
echo Build complete!
echo.

REM Deploy to DigitalOcean
echo Pushing to registry...
docker push "%FULL_IMAGE_NAME%"

if errorlevel 1 (
    echo Push failed! Check: doctl registry login
    exit /b 1
)

echo.
echo Push complete! Waiting 30 seconds for registry to update...
timeout /t 30 /nobreak > nul
echo.

REM Get the image digest from the push output
for /f "tokens=2 delims=: " %%a in ('docker inspect "%FULL_IMAGE_NAME%" --format "{{index .RepoDigests 0}}"') do set IMAGE_DIGEST=%%a
echo Image digest: %IMAGE_DIGEST%
echo.

REM Create app name (max 32 chars, lowercase alphanumeric + hyphens only)
REM Use fixed name so deployments update the same app instead of creating duplicates
set APP_NAME=posit-wb-main

REM Extract registry and tag for app spec
REM DigitalOcean DOCR format: registry = "posit-poc", repository = "posit-workbench"
for /f "tokens=1,2 delims=:" %%a in ("%FULL_IMAGE_NAME%") do (
    set "IMAGE_WITH_REGISTRY=%%a"
    set "IMAGE_TAG=%%b"
)
REM Remove registry prefix to get "posit-poc/posit-workbench"
set "FULL_REPO=%IMAGE_WITH_REGISTRY:registry.digitalocean.com/=%"
REM Split into registry and repository
for /f "tokens=1,2 delims=/" %%a in ("%FULL_REPO%") do (
    set "REGISTRY_NAME=%%a"
    set "IMAGE_REPO=%%b"
)

REM Create app spec
echo Creating DigitalOcean App...
echo Debug: REGISTRY_NAME=%REGISTRY_NAME%
echo Debug: IMAGE_REPO=%IMAGE_REPO%
echo Debug: IMAGE_TAG=%IMAGE_TAG%
echo Debug: APP_NAME=%APP_NAME%
echo.
(
echo {
echo   "name": "%APP_NAME%",
echo   "region": "nyc",
echo   "services": [{
echo     "name": "workbench",
echo     "image": {
echo       "registry_type": "DOCR",
echo       "registry": "%REGISTRY_NAME%",
echo       "repository": "%IMAGE_REPO%",
echo       "tag": "%IMAGE_TAG%"
echo     },
echo     "instance_count": 1,
echo     "instance_size_slug": "professional-xs",
echo     "http_port": %HTTP_PORT%,
echo     "routes": [{"path": "/"}]
echo   }]
echo }
) > "%TEMP%\app-spec.json"

echo App spec content:
type "%TEMP%\app-spec.json"
echo.

REM Check if app already exists and update instead of create
doctl apps list --format Spec.Name 2>nul | findstr /C:"%APP_NAME%" > nul 2>&1
set APP_EXISTS=!errorlevel!

if !APP_EXISTS! equ 0 (
    echo App %APP_NAME% already exists, updating...
    for /f "tokens=1" %%a in ('doctl apps list --format ID^,Spec.Name 2^>nul ^| findstr /C:"%APP_NAME%"') do set EXISTING_APP_ID=%%a
    doctl apps update !EXISTING_APP_ID! --spec "%TEMP%\app-spec.json"
    set DEPLOY_RESULT=!errorlevel!
) else (
    doctl apps create --spec "%TEMP%\app-spec.json"
    set DEPLOY_RESULT=!errorlevel!
)

if !DEPLOY_RESULT! neq 0 (
    echo Deployment failed!
    del "%TEMP%\app-spec.json"
    exit /b 1
)

del "%TEMP%\app-spec.json"

REM Wait for deployment to complete
echo.
echo Waiting for app to deploy (this may take 2-3 minutes)...
timeout /t 60 /nobreak > nul

REM Get app URL - try multiple times as it takes time to provision
set RETRY_COUNT=0
:retry_url
set /a RETRY_COUNT+=1
echo Attempt %RETRY_COUNT%: Checking for app URL...

for /f "tokens=*" %%a in ('doctl apps list --format ID^,DefaultIngress ^| findstr /C:"%APP_NAME%"') do (
    for /f "tokens=2" %%b in ("%%a") do set APP_URL=%%b
)

if not defined APP_URL (
    if %RETRY_COUNT% LSS 5 (
        echo URL not ready yet, waiting 30 seconds...
        timeout /t 30 /nobreak > nul
        goto :retry_url
    )
)

if defined APP_URL (
    REM Check if APP_URL already has https:// prefix
    echo %APP_URL% | findstr /C:"https://" > nul
    if !errorlevel! equ 0 (
        set DEPLOYMENT_URL=%APP_URL%
    ) else (
        set DEPLOYMENT_URL=https://%APP_URL%
    )
    echo !DEPLOYMENT_URL! > .last-deployment
    
    REM Cache the deployment
    echo Caching deployment for future reuse...
    call :cache_deployment "%CONTENT_HASH%" "!DEPLOYMENT_URL!" "%FULL_IMAGE_NAME%" "%ZIP_BASENAME%" "%PROJECT_TYPE%"
    
    echo.
    echo =====================================
    echo Deployment Complete!
    echo =====================================
    echo App Name: %APP_NAME%
    echo URL: !DEPLOYMENT_URL!
    echo Type: %PROJECT_TYPE%
    echo Content Hash: %CONTENT_HASH:~0,16%...
    echo.
    echo Embed code:
    echo ^<iframe src="!DEPLOYMENT_URL!" width="100%%" height="800"^>^</iframe^>
    echo.
    echo This deployment is cached. Future deployments of identical
    echo project content will reuse this URL automatically.
    echo.
    exit /b 0
) else (
    echo Warning: Could not retrieve app URL
    echo Check: doctl apps list
    exit /b 1
)

:batch_deploy
set SOURCE_DIR=%~1
set DEPLOYMENTS_FILE=deployments.csv

if not exist "%SOURCE_DIR%" (
    echo Error: Directory not found: %SOURCE_DIR%
    exit /b 1
)

echo ===== Batch Deployment =====
echo Source: %SOURCE_DIR%
echo.
echo This will deploy all zip files in %SOURCE_DIR%
echo WARNING: This may take a long time and incur costs!
echo.
set /p confirm="Continue? (y/n): "
if /i not "%confirm%"=="y" (
    echo Cancelled
    exit /b 1
)

REM Create CSV header
echo project_name,deployment_url,image_tag,project_type,deployed_at > "%DEPLOYMENTS_FILE%"

set count=0
set success=0
set failed=0

REM Process each zip file
for %%f in ("%SOURCE_DIR%\*.zip") do (
    set "zip_file=%%f"
    set "project_name=%%~nf"
    
    echo.
    echo ==========================================
    echo [!count!] Processing: !project_name!
    echo ==========================================
    
    call :build_and_deploy_single "!zip_file!"
    
    if exist ".last-deployment" (
        set /p deployment_url=<.last-deployment
        set /p image_tag=<.last-image
        
        REM Detect project type
        powershell -Command "$zip = [System.IO.Compression.ZipFile]::OpenRead('!zip_file!'); $hasShiny = $zip.Entries | Where-Object { $_.FullName -match 'app\.R|ui\.R|server\.R|DESCRIPTION' }; $zip.Dispose(); if ($hasShiny) { exit 0 } else { exit 1 }"
        if errorlevel 1 (
            set "project_type=simple"
        ) else (
            set "project_type=shiny"
        )
        
        for /f "tokens=*" %%a in ('powershell -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss UTC'"') do set deployed_at=%%a
        
        echo !project_name!,!deployment_url!,!image_tag!,!project_type!,!deployed_at! >> "%DEPLOYMENTS_FILE%"
        
        echo √ Deployed: !deployment_url!
        set /a success+=1
    ) else (
        echo × Deployment failed for !project_name!
        for /f "tokens=*" %%a in ('powershell -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss UTC'"') do set deployed_at=%%a
        echo !project_name!,FAILED,N/A,unknown,!deployed_at! >> "%DEPLOYMENTS_FILE%"
        set /a failed+=1
    )
    
    set /a count+=1
    
    echo Waiting 30 seconds before next deployment...
    timeout /t 30 /nobreak > nul
)

echo.
echo =====================================
echo Batch Deployment Complete!
echo =====================================
echo Total processed: %count%
echo Successful: %success%
echo Failed: %failed%
echo.
echo Deployment mapping: %DEPLOYMENTS_FILE%
echo.
exit /b 0

:create_lesson_zips
set EXAMPLES_DIR=examples
set OUTPUT_DIR=lesson-zips

if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

echo ===== Creating Lesson Zips =====
echo.

set count=0

REM Process all _problem and _solution folders
for /r "%EXAMPLES_DIR%" %%d in (*_problem *_solution) do (
    if exist "%%d" (
        set "lesson_dir=%%d"
        
        for %%p in ("%%~dpd.") do set "parent_name=%%~nxp"
        
        set "zip_name=!parent_name!.zip"
        set "zip_path=%OUTPUT_DIR%\!zip_name!"
        
        echo Processing: %%d
        echo   -^> Creating: !zip_name!
        
        powershell -Command "Compress-Archive -Path '%%d\*' -DestinationPath '!zip_path!' -Force"
        
        set /a count+=1
        echo   √ Created
        echo.
    )
)

echo =====================================
echo Created lesson zips in %OUTPUT_DIR%\
echo =====================================
exit /b 0

:compute_zip_hash
set "zip_file=%~1"
for /f "tokens=*" %%a in ('powershell -Command "(Get-FileHash -Algorithm SHA256 '%zip_file%').Hash"') do set "%~2=%%a"
exit /b 0

:init_deployment_cache
if not exist "%DEPLOYMENT_CACHE%" (
    echo {} > "%DEPLOYMENT_CACHE%"
)
exit /b 0

:get_cached_deployment
set "content_hash=%~1"
if exist "%DEPLOYMENT_CACHE%" (
    for /f "tokens=*" %%a in ('powershell -Command "$cache = Get-Content '%DEPLOYMENT_CACHE%' | ConvertFrom-Json; if ($cache.'%content_hash%') { $cache.'%content_hash%'.url } else { '' }"') do set "%~2=%%a"
) else (
    set "%~2="
)
exit /b 0

:cache_deployment
set "content_hash=%~1"
set "deployment_url=%~2"
set "image_tag=%~3"
set "project_name=%~4"
set "project_type=%~5"

call :init_deployment_cache

powershell -Command "$cache = @{}; if (Test-Path '%DEPLOYMENT_CACHE%') { $cache = Get-Content '%DEPLOYMENT_CACHE%' | ConvertFrom-Json -AsHashtable }; $cache['%content_hash%'] = @{ url='%deployment_url%'; image_tag='%image_tag%'; project_name='%project_name%'; project_type='%project_type%'; deployed_at=(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') }; $cache | ConvertTo-Json -Depth 10 | Set-Content '%DEPLOYMENT_CACHE%'"

exit /b 0
