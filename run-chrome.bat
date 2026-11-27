@echo off
title RigCraft - Jalankan di Chrome
cd /d "%~dp0"
echo ================================================
echo  RigCraft - menjalankan aplikasi di Chrome
echo ================================================
echo.
echo Langkah yang akan terjadi:
echo  1. Memasang dependensi paket (flutter pub get)
echo  2. Membuka Chrome dengan aplikasi RigCraft
echo.
echo Untuk menghentikan aplikasi: tekan q di jendela ini, atau tutup jendela.
echo.
set PATH=C:\flutter\bin;%PATH%
call flutter pub get
echo.
call flutter run -d chrome
echo.
echo Aplikasi dihentikan.
pause
