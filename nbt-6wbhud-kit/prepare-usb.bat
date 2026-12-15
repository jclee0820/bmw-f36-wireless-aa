@echo off
setlocal
rem Prepares a USB stick for the nbt-aad v1.9.132-6wbhud test build (PR #468).
rem Needs Windows 10/11 (built-in curl, tar, certutil) and internet.

set TAG=v1.9.132-6wbhud
set BASE=https://github.com/Sq00ky/Supra-iDrive6-Android-Auto/releases/download/%TAG%
set H_AAD=7e97c6708e685516f4bb0fd2a65acb4b437134acd69224ca7c1d5689fb04efa9
set H_KOMBI=fe45ad4af4d03210c656376db3c0c817de1716be98c8455cada8afc7c9f89eea
set H_ZIP=d30947d68561398a323931e18c5345aea430eb095f80bc6c7a82fd567c515858

echo.
echo === nbt-aad %TAG% USB prep ===
set /p DRV=USB drive letter (example: E):
if "%DRV%"=="" goto :fail
set DST=%DRV%:\aa-6wbhud
if not exist %DRV%:\ (echo Drive %DRV%: not found & goto :fail)

set TMPD=%TEMP%\aa-6wbhud-dl
if exist "%TMPD%" rmdir /s /q "%TMPD%"
mkdir "%TMPD%\rel"
mkdir "%DST%\Releases" 2>nul

echo Downloading release files...
curl -fL -o "%TMPD%\nbt-aad" "%BASE%/nbt-aad" || goto :fail
curl -fL -o "%TMPD%\kombi-player" "%BASE%/kombi-player" || goto :fail
curl -fL -o "%TMPD%\Releases.zip" "%BASE%/Releases.zip" || goto :fail

echo Checking SHA-256...
certutil -hashfile "%TMPD%\nbt-aad" SHA256 | findstr /i "%H_AAD%" >nul || (echo nbt-aad hash MISMATCH & goto :fail)
certutil -hashfile "%TMPD%\kombi-player" SHA256 | findstr /i "%H_KOMBI%" >nul || (echo kombi-player hash MISMATCH & goto :fail)
certutil -hashfile "%TMPD%\Releases.zip" SHA256 | findstr /i "%H_ZIP%" >nul || (echo Releases.zip hash MISMATCH & goto :fail)
echo Hashes OK.

tar -xf "%TMPD%\Releases.zip" -C "%TMPD%\rel" || goto :fail
set RELDIR=
for /f "delims=" %%F in ('dir /s /b "%TMPD%\rel\libNbtAad.so"') do set RELDIR=%%~dpF
if "%RELDIR%"=="" (echo libNbtAad.so not found in Releases.zip & goto :fail)

copy /y "%TMPD%\nbt-aad" "%DST%\" >nul || goto :fail
copy /y "%TMPD%\kombi-player" "%DST%\" >nul || goto :fail
copy /y "%RELDIR%*" "%DST%\Releases\" >nul || goto :fail
copy /y "%~dp0aa-6wbhud\*.sh" "%DST%\" >nul || goto :fail

echo.
echo Done. USB contents:
dir /b "%DST%" "%DST%\Releases"
echo.
echo In the car, after SSH login run:
echo   mount -o remount rw /net/hu-omap/fs/sda0
echo   on -f /net/hu-omap/ /bin/sh
echo   sh /mnt/umass*/aa-6wbhud/install.sh
echo.
pause
exit /b 0

:fail
echo.
echo FAILED. Nothing in the car was touched.
pause
exit /b 1
