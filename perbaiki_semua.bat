@echo off
echo [1/4] Memperbaiki Jalur SDK (Jika Muncul Pop-up Klik YES)...
powershell -Command "Start-Process cmd -ArgumentList '/c mklink /D C:\AndroidSDK \"C:\Users\ACER NITRO\AppData\Local\Android\Sdk\"' -Verb RunAs"
timeout /t 3

echo [2/4] Mengatur Konfigurasi Flutter...
call flutter config --android-sdk C:\AndroidSDK

echo [3/4] Memperbaiki Konfigurasi Emulator "Android9_Ringan"...
set AVD_DIR=%USERPROFILE%\.android\avd\Android9_Ringan.avd
if exist "%AVD_DIR%" (
    :: Hapus file lock yang bikin macet
    del /f /q "%AVD_DIR%\*.lock" 2>nul

    :: Tambahkan setting grafis paling stabil
    echo hw.gpu.mode=software >> "%AVD_DIR%\config.ini"
    echo hw.gpu.enabled=yes >> "%AVD_DIR%\config.ini"
    echo fastboot.forceCold=yes >> "%AVD_DIR%\config.ini"
    echo [OK] Emulator diperbarui.
) else (
    echo [!] Emulator tidak ditemukan, silakan jalankan buat_emulator.bat dulu.
)

echo [4/4] Membersihkan Cache (Hemat SSD)...
call flutter clean

echo.
echo === PERBAIKAN SELESAI ===
echo Silakan RESTART Android Studio, lalu jalankan emulator kembali.
pause
