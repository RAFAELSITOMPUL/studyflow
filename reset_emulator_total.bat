@echo off
set AVD_NAME=Android9_Ringan
set OLD_AVD_DIR=%USERPROFILE%\.android\avd\%AVD_NAME%.avd
set NEW_AVD_DIR=D:\AndroidAVD\%AVD_NAME%.avd

echo [1/4] Menyiapkan lokasi di Drive D (Hemat SSD C)...
if not exist "D:\AndroidAVD" mkdir "D:\AndroidAVD"

echo [2/4] Membersihkan data macet dan memindahkan file...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul
:: Hapus file yang bikin stuck
if exist "%OLD_AVD_DIR%" (
    del /f /q "%OLD_AVD_DIR%\*.lock" 2>nul
    del /f /q "%OLD_AVD_DIR%\userdata-qemu.img" 2>nul
    if exist "%OLD_AVD_DIR%\snapshots" rmdir /s /q "%OLD_AVD_DIR%\snapshots"
)

echo [3/4] Mengoptimalkan Konfigurasi Grafis...
:: Menggunakan setting paling stabil untuk laptop
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=angle_indirect
echo hw.ramSize=2048
echo vm.heapSize=256
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "%OLD_AVD_DIR%\config.ini"

echo [4/4] Memulai Emulator...
echo Tekan sembarang tombol, lalu TUNGGU 2-3 MENIT (Booting Pertama).
pause
:: Menjalankan emulator langsung dari terminal untuk melihat error jika ada
start C:\AndroidSDK\emulator\emulator.exe -avd %AVD_NAME% -no-snapshot-load -no-boot-anim
echo.
echo === SELESAI ===
echo Jika masih stuck, hapus emulator di Device Manager dan buat ulang.
