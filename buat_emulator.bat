@echo off
set SDK_PATH=C:\AndroidSDK
set PATH=%SDK_PATH%\cmdline-tools\latest\bin;%SDK_PATH%\platform-tools;%PATH%

echo [1/3] Mendownload System Image (Android 9 - API 28 - Ringan)...
:: Menggunakan x86 agar lebih cepat dan ringan di PC
echo y | sdkmanager --sdk_root=%SDK_PATH% "system-images;android-28;google_apis;x86_64"

echo [2/3] Membuat Emulator "Android9_Ringan" (1080p)...
:: Menggunakan profil Pixel agar tetap 1080p tapi OS Android 9
echo no | avdmanager create avd -n "Android9_Ringan" -k "system-images;android-28;google_apis;x86_64" --device "pixel" --force

echo [3/3] Optimasi RAM Emulator...
:: RAM 1.5GB sudah sangat cukup untuk Android 9, jauh lebih ringan
echo hw.ramSize=1536 >> %USERPROFILE%\.android\avd\Android9_Ringan.avd\config.ini

echo.
echo === SELESAI ===
echo Emulator "Android9_Ringan" (Android 9) berhasil dibuat.
echo Silakan jalankan melalui Device Manager di Android Studio.
pause
