@echo off
set AVD_NAME=Android9_Ringan
set SDK_PATH=C:\AndroidSDK
set AVD_DIR=D:\AndroidAVD\%AVD_NAME%.avd

echo [1/3] Mematikan semua sisa proses...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo [2/3] Mengatur Konfigurasi Performa Tinggi (ACER NITRO)...
:: Pastikan folder ada
if not exist "%AVD_DIR%" (
    echo [!] Folder emulator tidak ditemukan di D:\AndroidAVD.
    echo Pastikan Anda sudah menjalankan script sebelumnya.
    pause
    exit
)

:: Tulis ulang config.ini dengan setting NVIDIA
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=host
echo hw.ramSize=2048
echo vm.heapSize=512
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
echo hw.lcd.density=440
echo hw.lcd.height=1920
echo hw.lcd.width=1080
) > "%AVD_DIR%\config.ini"

:: Hapus file macet
del /f /q "%AVD_DIR%\*.lock" 2>nul
if exist "%AVD_DIR%\snapshots" rmdir /s /q "%AVD_DIR%\snapshots"

echo [3/3] Menjalankan Emulator (Cold Boot + Wipe Data)...
echo TUNGGU! Setelah logo Google muncul, biasanya butuh 30-60 detik.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load -gpu host -dns-server 8.8.8.8

echo.
echo === PROSES SELESAI ===
echo Jika sudah masuk menu, Flutter Anda siap dijalankan.
pause
