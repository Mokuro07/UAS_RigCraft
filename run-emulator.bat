@echo off
title RigCraft - Jalankan di Emulator Android
cd /d "%~dp0"
echo ================================================
echo  RigCraft - menjalankan di emulator Android
echo ================================================
echo.
echo Langkah yang akan terjadi:
echo  1. Memasang dependensi paket (flutter pub get)
echo  2. Menyalakan emulator Medium_Phone (perlu waktu 1-2 menit)
echo  3. Memasang dan menjalankan aplikasi RigCraft
echo.
echo Jendela emulator akan terbuka sendiri. Tunggu sampai aplikasi muncul.
echo Untuk menghentikan: tekan q di jendela ini.
echo.
set PATH=C:\flutter\bin;%PATH%
call flutter pub get
echo.
echo Menyalakan emulator Medium_Phone...
start "" /min cmd /c "flutter emulators --launch Medium_Phone"
echo Menunggu emulator siap (60 detik)...
timeout /t 60 /nobreak >nul
call flutter run -d emulator-5554
echo.
echo Aplikasi dihentikan.
pause
