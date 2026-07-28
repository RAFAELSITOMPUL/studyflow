@echo off
set AVD_NAME=Android9_Ringan
set SDK_PATH=C:\AndroidSDK
set OLD_AVD_DIR=%USERPROFILE%\.android\avd\%AVD_NAME%.avd

echo [1/4] Mematikan emulator...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo [2/4] Mengalihkan penyimpanan ke Drive D (Hemat SSD C)...
if not exist "D:\AndroidAVD" mkdir "D:\AndroidAVD"
:: Memindahkan folder data jika ada
if exist "%OLD_AVD_DIR%" (
    echo Memindahkan data ke D:...
    move /Y "%OLD_AVD_DIR%" "D:\AndroidAVD\"
)

echo [3/4] Optimasi Konfigurasi (Hardware Mode - Lebih Cepat)...
:: Membuat file config baru yang mengarah ke Hardware GPU (NVIDIA)
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=host
echo hw.ramSize=2048
echo vm.heapSize=256
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "D:\AndroidAVD\%AVD_NAME%.avd\config.ini"

:: Update file .ini utama agar menunjuk ke Drive D
echo path=D:\AndroidAVD\%AVD_NAME%.avd > "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"
echo target=android-28 >> "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"

echo [4/4] Menjalankan dengan Pembersihan Data...
echo Booting ini akan terasa JAUH LEBIH CEPAT karena menggunakan GPU.
echo Mohon tunggu sebentar sampai masuk ke menu utama.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load -gpu host

echo.
echo === SELESAI ===
echo SSD C Anda sekarang aman, dan emulator seharusnya tidak stuck lagi.
pause
