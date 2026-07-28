@echo off
set AVD_NAME=Android9_Ringan
set AVD_INI=%USERPROFILE%\.android\avd\%AVD_NAME%.avd\config.ini

echo [1/3] Menghapus konfigurasi GPU lama yang bermasalah...
:: Menghapus baris lama agar tidak tumpang tindih
findstr /V "hw.gpu.mode hw.gpu.enabled hw.ramSize vm.heapSize" "%AVD_INI%" > "%AVD_INI%.tmp"
move /Y "%AVD_INI%.tmp" "%AVD_INI%"

echo [2/3] Menerapkan pengaturan "Ultra Light" & Stabil...
:: Menggunakan ANGLE (DirectX) agar tidak crash di Windows
echo hw.gpu.enabled=yes >> "%AVD_INI%"
echo hw.gpu.mode=angle_indirect >> "%AVD_INI%"
:: RAM cukup 1GB untuk Android 9 (Sangat ringan)
echo hw.ramSize=1024 >> "%AVD_INI%"
echo vm.heapSize=128 >> "%AVD_INI%"
:: Mematikan Quick Boot yang sering bikin error
echo fastboot.forceCold=yes >> "%AVD_INI%"

echo [3/3] Membersihkan proses yang menggantung...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo.
echo === PERBAIKAN BERHASIL ===
echo Silakan buka Device Manager dan klik tombol PLAY lagi.
pause
