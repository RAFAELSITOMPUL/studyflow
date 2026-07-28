@echo off
set AVD_NAME=Android9_Ringan
set AVD_DIR=%USERPROFILE%\.android\avd\%AVD_NAME%.avd

echo [1/3] Membersihkan sisa-sisa booting yang macet...
:: Menghapus file lock dan snapshot lama (Cold Boot)
del /f /q "%AVD_DIR%\*.lock" 2>nul
if exist "%AVD_DIR%\snapshots" rmdir /s /q "%AVD_DIR%\snapshots"

echo [2/3] Mengoptimalkan konfigurasi (DirectX Mode)...
:: Menggunakan ANGLE agar lebih cepat dari Software rendering tapi tetap stabil di Windows
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=angle_indirect
echo hw.ramSize=2048
echo vm.heapSize=256
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "%AVD_DIR%\config.ini"

echo [3/3] Membunuh proses emulator yang menggantung...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo.
echo === PERBAIKAN SELESAI ===
echo 1. Di Device Manager, klik titik tiga (menu) pada emulator "Android9_Ringan".
echo 2. Pilih "Wipe Data" (Sangat Penting!).
echo 3. Jalankan kembali. Booting pertama mungkin agak lama, tunggu 1-2 menit.
pause
