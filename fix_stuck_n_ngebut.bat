@echo off
set AVD_NAME=Android9_Ringan
set SDK_PATH=C:\AndroidSDK
set AVD_DIR=D:\AndroidAVD\%AVD_NAME%.avd

echo [1/3] Mematikan paksa emulator yang macet...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul

echo [2/3] Mengatur GPU ke NVIDIA (Host Mode) agar ngebut...
:: Pastikan file config ada
if not exist "%AVD_DIR%\config.ini" (
    echo [!] Folder emulator tidak ditemukan di D:\AndroidAVD.
    echo Silakan jalankan fix_total_emulator.bat dulu.
    pause
    exit
)

:: Tulis ulang config dengan setting paling ngebut untuk Acer Nitro
(
echo hw.gpu.enabled=yes
echo hw.gpu.mode=host
echo hw.ramSize=2048
echo vm.heapSize=512
echo fastboot.forceCold=yes
echo hw.mainKeys=no
echo hw.keyboard=yes
) > "%AVD_DIR%\config.ini"

:: Hapus file macet
del /f /q "%AVD_DIR%\*.lock" 2>nul
if exist "%AVD_DIR%\snapshots" rmdir /s /q "%AVD_DIR%\snapshots"

echo [3/3] Menjalankan dengan WIPE DATA (Pembersihan Total)...
echo TUNGGU 1-2 MENIT. Jika muncul logo Google, biarkan saja, kali ini akan JAUH lebih cepat.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load -gpu host

echo.
echo === SELESAI ===
echo Jika sudah masuk ke menu Android, jangan lupa klik "Allow" jika ada pop-up.
pause
