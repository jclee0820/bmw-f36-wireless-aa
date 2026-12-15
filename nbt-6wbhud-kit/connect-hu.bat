@echo off
setlocal
rem NBT Evo head unit SSH helper (ENET cable, Bavarian SSH enabled first).
rem Password (from updating.md): ts^&SK412  - typed each time, nothing is shown while typing.

set HU=root@169.254.199.99
set OPTS=-o HostKeyAlgorithms=+ssh-rsa -m hmac-sha1 -o StrictHostKeyChecking=accept-new -o ConnectTimeout=8
set RW=mount -o remount rw /net/hu-omap/fs/sda0
set OMAP=on -f /net/hu-omap/ /bin/sh

:menu
echo.
echo ===== NBT Evo head unit (%HU%) =====
echo  1. Shell (rw mounted, on hu-omap)
echo  2. Show log summary (Build / KombiNav / HUD)
echo  3. Download nbt-aad.log to this PC
echo  4. Save logs to USB (collect-logs.sh)
echo  5. HUD output ON  (hud-on.sh, then reboot iDrive)
echo  6. ROLLBACK to previous version (rollback.sh, then reboot iDrive)
echo  0. Exit
echo Password: ts^&SK412
set /p SEL=Select:

if "%SEL%"=="1" ssh -t %OPTS% %HU% "%RW%; %OMAP% -i"
if "%SEL%"=="2" ssh %OPTS% %HU% "%OMAP% -c 'for L in /mnt/umass*/nbt-aad.log; do :; done; [ -f $L ] || L=/dev/shmem/nbt-aad.log; echo == $L; grep Build $L | tail -1; echo == KombiNav; grep -i kombinav $L | tail -20; echo == HUD; grep -i hud $L | tail -40'"
if "%SEL%"=="3" (
  ssh %OPTS% %HU% "%OMAP% -c 'for L in /mnt/umass*/nbt-aad.log; do :; done; [ -f $L ] || L=/dev/shmem/nbt-aad.log; cat $L'" > "%~dp0nbt-aad.log"
  echo Saved: %~dp0nbt-aad.log
  echo Remove Wi-Fi password / VIN lines before sharing it.
)
if "%SEL%"=="4" ssh %OPTS% %HU% "%OMAP% -c 'sh /mnt/umass*/aa-6wbhud/collect-logs.sh'"
if "%SEL%"=="5" ssh %OPTS% %HU% "%RW%; %OMAP% -c 'sh /mnt/umass*/aa-6wbhud/hud-on.sh'"
if "%SEL%"=="6" (
  set /p OK=Type YES to roll back:
  call :rb
)
if "%SEL%"=="0" exit /b 0
goto menu

:rb
if /i "%OK%"=="YES" ssh %OPTS% %HU% "%RW%; %OMAP% -c 'sh /mnt/umass*/aa-6wbhud/rollback.sh'"
exit /b 0
