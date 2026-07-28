@echo off
set AVD_NAME=Android9_Ringan
set SDK_PATH=C:\AndroidSDK
set OLD_AVD_DIR=%USERPROFILE%\.android\avd\%AVD_NAME%.avd
set NEW_AVD_BASE=D:\AndroidAVD
set NEW_AVD_DIR=%NEW_AVD_BASE%\%AVD_NAME%.avd

echo [1/4] Mematikan semua proses emulator...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo [2/4] Memindahkan penyimpanan ke Drive D (Hemat SSD C)...
if not exist "%NEW_AVD_BASE%" mkdir "%NEW_AVD_BASE%"
if exist "%OLD_AVD_DIR%" (
    echo Memindahkan data...
    xcopy /E /I /Y "%OLD_AVD_DIR%" "%NEW_AVD_DIR%" >nul
    rmdir /S /Q "%OLD_AVD_DIR%"
)

echo [3/4] Mengoptimalkan Konfigurasi (Mode Stabil & Cepat)...
:: Update file .ini di folder profil Windows agar menunjuk ke Drive D
echo path=%NEW_AVD_DIR% > "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"
echo target=android-28 >> "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"

:: Mengatur config.ini untuk performa terbaik di ACER NITRO
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=angle_indirect
echo hw.ramSize=2048
echo vm.heapSize=512
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "%NEW_AVD_DIR%\config.ini"

:: Hapus file lock yang bikin macet
del /f /q "%NEW_AVD_DIR%\*.lock" 2>nul

echo [4/4] Menjalankan Emulator (Cold Boot)...
echo TUNGGU! Sedang melakukan Wipe Data agar tidak stuck lagi.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load

echo.
echo === SELESAI ===
echo SSD C Anda sekarang lega, dan emulator seharusnya masuk ke menu dalam 1 menit.
pause
