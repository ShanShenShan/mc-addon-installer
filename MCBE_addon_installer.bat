@echo off
title Minecraft Addon Extractor and Mover
setlocal enabledelayedexpansion

:: ==== CONFIGURATION ====
if exist "C:\Program Files\7-Zip\7zG.exe" (
    set "ZIP=C:\Program Files\7-Zip\7zG.exe"
) else if exist "C:\Program Files (x86)\7-Zip\7zG.exe" (
    set "ZIP=C:\Program Files (x86)\7-Zip\7zG.exe"
) else (
    echo 7-Zip not found!
    echo Please install 7-Zip or set the correct path manually in this script.
    pause
    exit /b
)

:: ==== ASK USER ====
echo ==========================================
echo   Minecraft Addon Extractor and Mover
echo ==========================================
echo.
set /p PACKFOLDER=Paste the full path to the folder containing .mcaddon/.mcpack files: 
echo.

if not exist "%PACKFOLDER%" (
    echo Error: Folder not found at "%PACKFOLDER%"
    pause
    exit /b
)

:: ==== DEFINE OUTPUT AND MINECRAFT PATHS ====
set "OUTPUT_DIR=%PACKFOLDER%\Extracted_Addons"
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

set "USERNAME=%USERNAME%"
set "RESOURCE_PATH=C:\Users\%USERNAME%\AppData\Roaming\Minecraft Bedrock\Users\Shared\games\com.mojang\resource_packs"
set "BEHAVIOR_PATH=C:\Users\%USERNAME%\AppData\Roaming\Minecraft Bedrock\Users\Shared\games\com.mojang\behavior_packs"

if not exist "%RESOURCE_PATH%" mkdir "%RESOURCE_PATH%"
if not exist "%BEHAVIOR_PATH%" mkdir "%BEHAVIOR_PATH%"

:: Temp folder
set "TEMP_DIR=%TEMP%\mc_extract_temp"
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%"
mkdir "%TEMP_DIR%"

echo Starting extraction...
echo.

:: ==== PROCESS .MCADDON FILES ====
for %%F in ("%PACKFOLDER%\*.mcaddon") do (
    echo Processing addon: %%~nxF
    "%ZIP%" x "%%F" -o"%TEMP_DIR%\%%~nF" -y >nul
    set "moved=0"

    for /d %%D in ("%TEMP_DIR%\%%~nF\*") do (
        set "FOLDER=%%~nxD"
        setlocal enabledelayedexpansion
        set "LOWER=!FOLDER!"
        call :ToLower LOWER

        set "DEST="
        echo !LOWER! | find /i "ppack0" >nul && set "DEST=%OUTPUT_DIR%\%%~nF_b"
        echo !LOWER! | find /i "ppack1" >nul && set "DEST=%OUTPUT_DIR%\%%~nF_r"
        echo !LOWER! | find /i "behavior" >nul && set "DEST=%OUTPUT_DIR%\%%~nF_b"
        echo !LOWER! | find /i "resource" >nul && set "DEST=%OUTPUT_DIR%\%%~nF_r"

        if defined DEST (
            move "%%D" "!DEST!" >nul
            echo   Moved: %%~nxD -> !DEST!
            endlocal
            set "moved=1"
        ) else (
            endlocal
        )
    )

    if !moved!==0 (
        echo   No valid folders detected - skipped.
    )

    echo.
)

:: ==== PROCESS .MCPACK FILES ====
for %%F in ("%PACKFOLDER%\*.mcpack") do (
    echo Processing mcpack: %%~nxF
    "%ZIP%" x "%%F" -o"%TEMP_DIR%\%%~nF" -y >nul
    set "DEST=%OUTPUT_DIR%\%%~nF_r"
    mkdir "!DEST!" >nul 2>&1
    move "%TEMP_DIR%\%%~nF\*" "!DEST!\" >nul 2>&1
    echo   Extracted as resource pack -> !DEST!
    echo.
)

:: ==== CLEANUP TEMP ====
rmdir /s /q "%TEMP_DIR%" >nul 2>&1

:: ==== MOVE TO COM.MOJANG PATH ====
echo ==========================================
echo Moving extracted folders to Minecraft directories...
echo ==========================================
echo.

for /d %%X in ("%OUTPUT_DIR%\*") do (
    set "FOLDERNAME=%%~nxX"
    echo Processing: !FOLDERNAME!
    echo !FOLDERNAME! | find /i "_b" >nul
    if !errorlevel! == 0 (
        move "%%X" "%BEHAVIOR_PATH%" >nul
        echo   Moved to Behavior Packs
    ) else (
        echo !FOLDERNAME! | find /i "_r" >nul
        if !errorlevel! == 0 (
            move "%%X" "%RESOURCE_PATH%" >nul
            echo   Moved to Resource Packs
        ) else (
            echo   Skipped (no matching postfix)
        )
    )
    echo.
)

echo ==========================================
echo Extraction and transfer complete!
echo Files moved to:
echo   Resource Packs: %RESOURCE_PATH%
echo   Behavior Packs: %BEHAVIOR_PATH%
echo ==========================================
echo.
echo Press any key to exit...
pause >nul
exit /b

:ToLower
:: Converts variable content to lowercase
for %%Z in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    set "%~1=!%~1:%%Z=%%Z!"
)
exit /b
