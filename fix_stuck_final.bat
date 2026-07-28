@echo off
set AVD_NAME=Android9_Ringan
set SDK_PATH=C:\AndroidSDK
set AVD_DIR=D:\AndroidAVD\%AVD_NAME%.avd

echo [1/3] Mematikan paksa emulator...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul
taskkill /F /IM qemu-system-i386.exe /T 2>nul

echo [2/3] Mengatur Konfigurasi "Safe & Fast"...
:: Menggunakan setting yang mematikan fitur berat/penyebab hang
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=angle_indirect
echo hw.ramSize=2048
echo vm.heapSize=512
echo fastboot.forceCold=yes
echo hw.audioInput=no
echo hw.audioOutput=no
echo hw.camera.back=none
echo hw.camera.front=none
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "%AVD_DIR%\config.ini"

:: Hapus file macet
del /f /q "%AVD_DIR%\*.lock" 2>nul
if exist "%AVD_DIR%\snapshots" rmdir /s /q "%AVD_DIR%\snapshots"

echo [3/3] Menjalankan dengan WIPE DATA...
echo TUNGGU! Logo Google mungkin muncul agak lama (1-2 menit).
echo Kali ini Audio & Kamera dimatikan agar TIDAK MACET.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load -no-audio

echo.
echo === SELESAI ===
echo Biarkan jendela emulator terbuka sampai muncul menu utama Android.
pause
