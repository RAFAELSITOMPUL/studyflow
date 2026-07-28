@echo off
set SDK_PATH=C:\AndroidSDK
set AVD_NAME=Android9_Ringan
set AVD_DIR=%USERPROFILE%\.android\avd\%AVD_NAME%.avd

echo [1/4] Mematikan paksa emulator yang macet...
taskkill /F /IM qemu-system-x86_64.exe /T 2>nul
taskkill /F /IM qemu-system-i386.exe /T 2>nul

echo [2/4] Menghapus file sampah dan data macet...
:: Hapus file lock agar tidak "already running"
del /f /q "%AVD_DIR%\*.lock" 2>nul
:: Hapus userdata agar sistem bersih (Wipe Data)
if exist "%AVD_DIR%\userdata-qemu.img" del /f /q "%AVD_DIR%\userdata-qemu.img"
if exist "%AVD_DIR%\snapshots" rmdir /s /q "%AVD_DIR%\snapshots"

echo [3/4] Mengatur Grafis ke mode paling aman (ANGLE)...
:: Mode ini lebih cepat dari software tapi lebih stabil dari hardware murni
powershell -Command "(gc '%AVD_DIR%\config.ini') -replace 'hw.gpu.mode=.*', 'hw.gpu.mode=angle_indirect' | Out-File '%AVD_DIR%\config.ini'"
echo fastboot.forceCold=yes >> "%AVD_DIR%\config.ini"

echo [4/4] Memulai Emulator dengan pembersihan total...
echo TUNGGU! Booting pertama setelah reset data memang agak lama (2-5 menit).
echo Jangan ditutup sampai masuk ke menu Android.
echo.
start %SDK_PATH%\emulator\emulator.exe -avd %AVD_NAME% -wipe-data -no-snapshot-load

echo.
echo === PROSES SELESAI ===
echo Jika muncul pop-up Windows Firewall, klik "Allow Access".
pause
