@echo off
set AVD_PATH=%USERPROFILE%\.android\avd\Android9_Ringan.avd
set CONFIG_FILE=%AVD_PATH%\config.ini

echo [1/2] Memperbaiki konfigurasi GPU dan Boot...
:: Mengatur GPU ke 'software' agar tidak crash jika driver GPU bermasalah
echo hw.gpu.enabled=yes >> "%CONFIG_FILE%"
echo hw.gpu.mode=software >> "%CONFIG_FILE%"

:: Mematikan Quick Boot (biar fresh start)
echo fastboot.forceCold=yes >> "%CONFIG_FILE%"

echo [2/2] Membersihkan sisa proses emulator lama...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo.
echo === PERBAIKAN SELESAI ===
echo Silakan coba jalankan lagi emulatornya dari Device Manager.
pause
