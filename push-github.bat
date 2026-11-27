@echo off
title RigCraft - Unggah ke GitHub
cd /d "%~dp0"
set PATH=C:\Tools\Git\Git\cmd;%PATH%

echo ================================================
echo  RigCraft - unggah proyek ke GitHub
echo ================================================
echo.
echo Berkas ini melakukan tiga hal:
echo  1. Mengetes apakah kunci SSH kamu sudah dikenali GitHub
echo  2. Kalau sudah: mengunggah commit ke repositori
echo  3. Kalau belum: menyalin kunci publik ke papan klip
echo.
echo Tidak ada kata sandi yang diminta di sini.
echo.

echo --- Tahap 1: mengetes kunci SSH ---
set HASIL=
for /f "delims=" %%i in ('ssh -o BatchMode=yes -T git@github.com 2^>^&1') do set HASIL=%%i
echo %HASIL%

echo %HASIL% | findstr /C:"successfully authenticated" >nul
if errorlevel 1 goto belum

:push
echo.
echo Kunci dikenali GitHub. Mulai mengunggah...
echo.
git push -u origin main
if errorlevel 1 (
  echo.
  echo Unggahan gagal. Baca pesan galat di atas.
  echo Kemungkinan penyebab: repositori di GitHub sudah punya commit
  echo yang tidak ada di komputer ini.
) else (
  echo.
  echo Selesai. Buka: https://github.com/Mokuro07/UAS_RigCraft
)
echo.
pause
exit /b 0

:belum
echo.
echo ----------------------------------------------------------------
echo  Kunci SSH belum terpasang di akun GitHub kamu.
echo ----------------------------------------------------------------
echo.
echo Kunci publik sudah disalin ke papan klip.
echo Ikuti langkah ini sekali saja:
echo.
echo   1. Buka  https://github.com/settings/ssh/new
echo   2. Title : Laptop Seva
echo   3. Key   : tekan Ctrl+V  (sudah tersalin)
echo   4. Klik  Add SSH key
echo   5. Jalankan berkas ini lagi
echo.
echo Isi kunci yang disalin:
type "%USERPROFILE%\.ssh\id_ed25519.pub"
echo.
pause
exit /b 1
