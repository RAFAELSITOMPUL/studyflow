@echo off
set SDK_PATH=C:\AndroidSDK
set AVD_NAME=Android9_Lancar
set AVD_DIR=D:\AndroidAVD\%AVD_NAME%.avd

echo [1/4] Mematikan proses emulator lama...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul
taskkill /F /IM qemu-system-i386.exe /T 2>nul

echo [2/4] Mendownload Image Android 9 x86 (Paling Stabil)...
echo y | %SDK_PATH%\cmdline-tools\latest\bin\sdkmanager --sdk_root=%SDK_PATH% "system-images;android-28;google_apis;x86"

echo [3/4] Membuat Emulator Baru "Android9_Lancar"...
:: Menghapus yang lama jika ada
echo no | %SDK_PATH%\cmdline-tools\latest\bin\avmanager delete avd -n %AVD_NAME% 2>nul
:: Membuat yang baru
echo no | %SDK_PATH%\cmdline-tools\latest\bin\avdmanager create avd -n %AVD_NAME% -k "system-images;android-28;google_apis;x86" --device "pixel_2" --force

echo [4/4] Konfigurasi RAM & Grafis (Optimal untuk Acer Nitro)...
:: Pindahkan ke Drive D agar SSD C aman
if not exist "D:\AndroidAVD" mkdir "D:\AndroidAVD"
echo path=D:\AndroidAVD\%AVD_NAME%.avd > "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"
echo target=android-28 >> "%USERPROFILE%\.android\avd\%AVD_NAME%.ini"

(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=angle_indirect
echo hw.ramSize=2048
echo vm.heapSize=512
echo fastboot.forceCold=yes
echo hw.lcd.density=420
echo hw.lcd.height=1920
echo hw.lcd.width=1080
) > "D:\AndroidAVD\%AVD_NAME%.avd\config.ini"

echo.
echo === SELESAI ===
echo Silakan jalankan emulator "Android9_Lancar" dari Device Manager.
echo TUNGGU 2-3 MENIT pada booting pertama (sampai logo Google hilang).
pause
