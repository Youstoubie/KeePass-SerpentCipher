@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "PLUGIN_NAME=SerpentCipher"
set "VERSION=1.0"
set "STAGE_DIR=%CD%\%PLUGIN_NAME%"
set "DIST_ZIP=%CD%\%PLUGIN_NAME%-%VERSION%.zip"
set "SOURCE_ZIP=%CD%\%PLUGIN_NAME%-%VERSION%-Source.zip"
set "KEEPASS_EXE="
set "ZIP_EXE="
set "SCRIPT_DIR=%CD%"
set "PARENT_DIR=%SCRIPT_DIR%\.."
set "ROOT_DIR=%SCRIPT_DIR%\..\.."

if exist "%SCRIPT_DIR%\KeePass.exe" set "KEEPASS_EXE=%SCRIPT_DIR%\KeePass.exe"
if not defined KEEPASS_EXE if exist "%SCRIPT_DIR%\Build\KeePass.exe" set "KEEPASS_EXE=%SCRIPT_DIR%\Build\KeePass.exe"
if not defined KEEPASS_EXE if exist "%PARENT_DIR%\KeePass.exe" set "KEEPASS_EXE=%PARENT_DIR%\KeePass.exe"
if not defined KEEPASS_EXE if exist "%PARENT_DIR%\Build\KeePass.exe" set "KEEPASS_EXE=%PARENT_DIR%\Build\KeePass.exe"
if not defined KEEPASS_EXE if exist "%ROOT_DIR%\KeePass.exe" set "KEEPASS_EXE=%ROOT_DIR%\KeePass.exe"
if not defined KEEPASS_EXE if exist "%ROOT_DIR%\Build\KeePass.exe" set "KEEPASS_EXE=%ROOT_DIR%\Build\KeePass.exe"
if not defined KEEPASS_EXE for /f "delims=" %%I in ('where KeePass.exe 2^>nul') do (
    set "KEEPASS_EXE=%%I"
    goto found_keepass
)
:found_keepass

if exist "D:\Apps\Core\7-Zip\7z.exe" set "ZIP_EXE=D:\Apps\Core\7-Zip\7z.exe"
if not defined ZIP_EXE if exist "%ProgramFiles%\7-Zip\7z.exe" set "ZIP_EXE=%ProgramFiles%\7-Zip\7z.exe"
if not defined ZIP_EXE if exist "%ProgramFiles(x86)%\7-Zip\7z.exe" set "ZIP_EXE=%ProgramFiles(x86)%\7-Zip\7z.exe"
if not defined ZIP_EXE for /f "delims=" %%I in ('where 7z.exe 2^>nul') do (
    set "ZIP_EXE=%%I"
    goto found_zip
)
:found_zip

if not defined KEEPASS_EXE (
    echo KeePass.exe was not found.
    echo Looked in:
    echo   %SCRIPT_DIR%
    echo   %SCRIPT_DIR%\Build
    echo   %PARENT_DIR%
    echo   %PARENT_DIR%\Build
    echo   %ROOT_DIR%
    echo   %ROOT_DIR%\Build
    echo Place KeePass.exe in one of those folders, or add it to PATH.
    exit /b 1
)

if exist "%STAGE_DIR%" rd /s /q "%STAGE_DIR%"
if exist "%DIST_ZIP%" del /q "%DIST_ZIP%"
if exist "%SOURCE_ZIP%" del /q "%SOURCE_ZIP%"

mkdir "%STAGE_DIR%" || exit /b 1
xcopy "%CD%\*.cs" "%STAGE_DIR%\" /Y >nul || exit /b 1
copy /Y "%CD%\%PLUGIN_NAME%.csproj" "%STAGE_DIR%\" >nul || exit /b 1
xcopy "%CD%\Properties" "%STAGE_DIR%\Properties" /I /E /Y >nul || exit /b 1
xcopy "%CD%\Crypto" "%STAGE_DIR%\Crypto" /I /E /Y >nul || exit /b 1

"%KEEPASS_EXE%" --plgx-create "%STAGE_DIR%"
if errorlevel 1 (
    echo KeePass failed to build the PLGX package.
    rd /s /q "%STAGE_DIR%"
    exit /b 1
)

if exist "%CD%\%PLUGIN_NAME%.dll" del /q "%CD%\%PLUGIN_NAME%.dll"
rd /s /q "%STAGE_DIR%"

if not exist "%CD%\%PLUGIN_NAME%.plgx" (
    echo %PLUGIN_NAME%.plgx was not created.
    exit /b 1
)

call :add_to_zip "%DIST_ZIP%" "%CD%\%PLUGIN_NAME%.plgx" "%CD%\License.txt" "%CD%\Readme.txt"
if errorlevel 1 exit /b 1

call :create_source_zip
if errorlevel 1 exit /b 1

echo Created:
echo   %DIST_ZIP%
echo   %SOURCE_ZIP%
exit /b 0

:add_to_zip
set "TARGET_ZIP=%~1"
shift

if defined ZIP_EXE (
    "%ZIP_EXE%" a "%TARGET_ZIP%" %1 %2 %3 %4 %5 %6 %7 %8 %9
    exit /b %errorlevel%
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$dest = $args[0]; $paths = $args[1..($args.Length - 1)]; Compress-Archive -Path $paths -DestinationPath $dest -CompressionLevel Optimal" ^
    "%TARGET_ZIP%" %1 %2 %3 %4 %5 %6 %7 %8 %9
exit /b %errorlevel%

:create_source_zip
if defined ZIP_EXE (
    "%ZIP_EXE%" a "%SOURCE_ZIP%" "%CD%\*" ^
        -xr!.git -xr!bin -xr!obj -xr!Build -xr!%PLUGIN_NAME% ^
        -x!%PLUGIN_NAME%.plgx -x!%PLUGIN_NAME%.dll ^
        -x!%PLUGIN_NAME%-%VERSION%.zip -x!%PLUGIN_NAME%-%VERSION%-Source.zip
    exit /b %errorlevel%
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$items = Get-ChildItem -Force | Where-Object { $_.Name -notin @('.git','bin','obj','Build','%PLUGIN_NAME%','%PLUGIN_NAME%.plgx','%PLUGIN_NAME%.dll','%PLUGIN_NAME%-%VERSION%.zip','%PLUGIN_NAME%-%VERSION%-Source.zip') } | Select-Object -ExpandProperty FullName;" ^
    "if (-not $items) { throw 'No files found to archive.' };" ^
    "Compress-Archive -Path $items -DestinationPath '%SOURCE_ZIP%' -CompressionLevel Optimal"
exit /b %errorlevel%
