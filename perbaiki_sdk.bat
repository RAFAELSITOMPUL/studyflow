@echo off
echo [1/3] Menghubungkan SDK ke jalur tanpa spasi...
:: Membuat link agar jalur C:\Users\ACER NITRO\... bisa diakses via C:\AndroidSDK
cmd /c "mklink /D C:\AndroidSDK "C:\Users\ACER NITRO\AppData\Local\Android\Sdk""

echo [2/3] Mengatur konfigurasi Flutter...
call flutter config --android-sdk C:\AndroidSDK

echo [3/3] Membersihkan cache agar SSD tidak penuh...
call flutter clean

echo.
echo === SELESAI ===
echo Silakan cek kembali dengan perintah: flutter doctor
pause
