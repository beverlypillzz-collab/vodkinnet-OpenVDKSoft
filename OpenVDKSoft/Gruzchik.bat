@echo off
chcp 866 >nul
setlocal EnableExtensions EnableDelayedExpansion
title ГРУЗЧИК
color 0A
set "ROOT=%~dp0"
set "LOG=%ROOT%gruzchik.log"
set "VER=1.2.0"
set "PF86=%ProgramFiles(x86)%"
>>"%LOG%" echo [%date% %time%] start v%VER%, user %USERNAME%

:menu
cls
call :admincheck
echo.
echo   ╔══════════════════════════════════════════════════════════════════╗
echo   ║  ░▒▓█  Г Р У З Ч И К  █▓▒░                                       ║
echo   ╠══════════════════════════════════════════════════════════════════╣
echo   ║                                                                  ║
echo   ║    1   Снять настройки, списки, сертификаты и установщики        ║
echo   ║    2   Копирование: профиль, папки, диски          [юзер/админ]  ║
echo   ║    3   Программы: установщики и установка          [юзер/админ]  ║
echo   ║    4   Восстановить настройки                      [юзер]        ║
echo   ║    5   Подключить сетевые диски                    [юзер]        ║
echo   ║    6   Сертификаты и КриптоПро                     [юзер/админ]  ║
echo   ║                                                                  ║
echo   ║    0   Выход                                                     ║
echo   ╚══════════════════════════════════════════════════════════════════╝
echo.
echo   Пользователь: %USERNAME%      Администратор: %ADMT%
echo.
set "CH="
set /p "CH=  Ваш выбор: "
if "!CH!"=="1" goto :do_export
if "!CH!"=="2" goto :do_copymenu
if "!CH!"=="3" goto :do_programs
if "!CH!"=="4" goto :do_restore
if "!CH!"=="5" goto :do_netdrives
if "!CH!"=="6" goto :do_certs
if "!CH!"=="0" goto :end
goto :menu

:end
exit /b 0

rem ===================== вспомогательные подпрограммы =====================
:admincheck
set "ADM=0"
set "ADMT=НЕТ"
net session >nul 2>&1
if errorlevel 1 fltmc >nul 2>&1
if not errorlevel 1 (
  set "ADM=1"
  set "ADMT=ДА"
)
exit /b 0

:need_admin
if "%ADM%"=="1" exit /b 0
echo.
echo   Для этого пункта нужны права администратора.
echo   Закройте окно и запустите Gruzchik.bat от имени администратора:
echo   правый клик по файлу, Запуск от имени администратора.
echo   Либо войдите в учётную запись администратора.
exit /b 1

:back
echo.
pause
goto :menu

:back_prog
echo.
pause
goto :do_programs

:title
echo.
echo   ══════════════════════════════════════════════════════════════════
echo     %~1
echo   ══════════════════════════════════════════════════════════════════
echo.
exit /b 0

:yn
rem возвращает 1 = да, 2 = нет; при любой ошибке считается, что нет
echo.
choice /c 12 /n /m "  %~1 [1 = да, 2 = нет]: "
if errorlevel 2 exit /b 2
if errorlevel 1 exit /b 1
exit /b 2

:confuser
if /i "%USERNAME%"=="root" goto :confuser_warn
if /i "%USERNAME%"=="Administrator" goto :confuser_warn
if /i "%USERNAME%"=="Администратор" goto :confuser_warn
exit /b 0
:confuser_warn
echo.
echo   Внимание: вы вошли как %USERNAME%. Этот пункт работает с настройками текущего
echo   пользователя, а не основного. Если нужен основной пользователь, выйдите и войдите под ним.
call :yn "Всё равно продолжить"
if errorlevel 2 exit /b 1
exit /b 0

:inst_copy
rem CS = откуда, CD = куда, CXD = исключаемые папки вместе с ключом /XD, CBK = /B или пусто, CLOG = лог
echo.
echo   ----------------------------------------------------------------
echo   Источник: !CS!
echo   Предварительный подсчёт установщиков, ничего пока не копируется...
robocopy "!CS!" "!CD!" *.exe *.msi /S !CBK! /XJ /R:0 /W:0 /NP /MT:8 %MINOPT% !CXD! /L /NJH /NFL /NDL
call :yn "Копировать это в !CD!"
if errorlevel 2 exit /b 0
robocopy "!CS!" "!CD!" *.exe *.msi /S !CBK! /XJ /R:0 /W:0 /NP /MT:8 %MINOPT% !CXD! /LOG+:"!CLOG!" /TEE
exit /b 0

:findcpc
set "CPC="
if exist "%ProgramFiles%\Crypto Pro\CSP\cpconfig.exe" set "CPC=%ProgramFiles%\Crypto Pro\CSP\cpconfig.exe"
if exist "%PF86%\Crypto Pro\CSP\cpconfig.exe" set "CPC=%PF86%\Crypto Pro\CSP\cpconfig.exe"
exit /b 0

:collectexports
rem ищет папки export_* рядом с программой и в корнях всех дисков, результат EX1..EXn, число EN
set /a EN=0
for /d %%D in ("%ROOT%export_*") do call :addexp "%%~fD"
for %%L in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if exist "%%L:\" for /d %%D in ("%%L:\export_*") do call :addexp "%%~fD"
)
exit /b 0

:addexp
set "AE=%~1"
for /l %%I in (1,1,!EN!) do if /i "!EX%%I!"=="!AE!" exit /b 0
set /a EN+=1
set "EX!EN!=!AE!"
exit /b 0

:findexport
set "EXP="
call :collectexports
if !EN!==0 (
  echo   Папка выгрузки рядом не найдена.
  goto :findexport_manual
)
if !EN!==1 (
  set "EXP=!EX1!"
  echo   Найдена выгрузка: !EX1!
  exit /b 0
)
echo   Найдено несколько выгрузок:
echo.
for /l %%I in (1,1,!EN!) do (
  echo     [%%I] !EX%%I!
  echo.
)
echo     [M] ввести путь к папке выгрузки самому
echo.
set "PK="
set /p "PK=  Номер или M, Enter = отмена: "
if not defined PK exit /b 1
if /i "!PK!"=="M" goto :findexport_manual
for %%I in (!PK!) do set "EXP=!EX%%I!"
if not defined EXP exit /b 1
exit /b 0
:findexport_manual
set "EXP="
set /p "EXP=  Путь к папке выгрузки, Enter = отмена: "
if not defined EXP exit /b 1
set "EXP=!EXP:"=!"
if "!EXP:~-1!"=="\" set "EXP=!EXP:~0,-1!"
if not exist "!EXP!\" (
  echo   Такой папки нет: !EXP!
  set "EXP="
  exit /b 1
)
exit /b 0

:listdrives
rem нумерованный список дисков: DRV1..DRVn, число DRN
set /a DRN=0
for %%D in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if exist "%%D:\" (
    set /a DRN+=1
    set "DRV!DRN!=%%D"
    set "DT="
    for /f "delims=" %%T in ('fsutil fsinfo drivetype %%D: 2^>nul') do set "DT=%%T"
    echo     [!DRN!] диск %%D: !DT!
    echo.
  )
)
exit /b 0

:isnum
rem DP состоит только из цифр: ISNUM = 1, иначе 0
set "ISNUM=1"
for /f "delims=0123456789" %%X in ("!DP!") do set "ISNUM=0"
exit /b 0

:drvparse
rem DP: номер из списка дисков или буква, результат в DL, пусто если не вышло
set "DL="
call :isnum
if "!ISNUM!"=="1" (
  for %%K in (!DP!) do set "DL=!DRV%%K!"
  exit /b 0
)
set "DL=!DP:~0,1!"
exit /b 0

:pickdest
rem выбор места, где будет лежать папка с грузом, результат в BASE
rem до вызова задать PDT (заголовок) и SRCDRV (диск, с которого копируем)
set "BASE=%ROOT%"
if "!BASE:~-1!"=="\" set "BASE=!BASE:~0,-1!"
echo.
echo   !PDT!:
echo.
echo     [1] на этом носителе, рядом с Gruzchik.bat
echo         !BASE!
echo.
echo     [2] на носителе, с которого копируем
echo         !SRCDRV!\
echo.
echo     [3] выборочно, любой диск или папка
echo.
set "DP="
set /p "DP=  Ваш выбор, Enter = 1: "
if not defined DP exit /b 0
if "!DP!"=="1" exit /b 0
if "!DP!"=="2" goto :pickdest_src
if "!DP!"=="3" goto :pickdest_any
echo   Введите 1, 2 или 3.
goto :pickdest
:pickdest_src
set "BASE=!SRCDRV!"
exit /b 0

:pickdest_any
set "PD_MK=!PD_NEW!"
set "PD_NEW="
echo.
echo   Доступные диски:
echo.
call :listdrives
echo   Введите номер диска из списка или полный путь к папке.
echo   Путь можно вставить: правый клик в окне или Ctrl+V. Кавычки не мешают.
echo.
set "DP="
set /p "DP=  Ваш выбор: "
call :cleanpath
if not defined DP exit /b 1
call :isnum
if "!ISNUM!"=="0" goto :pickdest_any_path
call :drvparse
if not defined DL (
  echo   Нет такого номера.
  exit /b 1
)
set "BASE=!DL!:"
goto :pickdest_any_chk
:pickdest_any_path
if "!DP:~1!"=="" (
  set "BASE=!DP!:"
  goto :pickdest_any_chk
)
if "!DP:~1!"==":" goto :pickdest_any_abs
if "!DP:~1,2!"==":\" goto :pickdest_any_abs
if "!DP:~0,2!"=="\\" goto :pickdest_any_abs
echo.
echo   Нужен полный путь, например D:\Папка или \\сервер\папка.
echo   Прочитано как: [!DP!]
exit /b 1
:pickdest_any_abs
set "BASE=!DP!"
:pickdest_any_chk
if "!BASE:~-1!"=="\" set "BASE=!BASE:~0,-1!"
if exist "!BASE!\" exit /b 0
if not "!PD_MK!"=="1" (
  echo.
  echo   Такого диска или папки нет. Прочитано как: [!BASE!]
  if not "!BASE:?=!"=="!BASE!" echo   В пути есть знак вопроса: окно не поддерживает какой-то символ из имени.
  exit /b 1
)
call :yn "Такой папки нет, создать"
if errorlevel 2 exit /b 1
md "!BASE!" >nul 2>&1
if not exist "!BASE!\" (
  echo   Не удалось создать папку.
  exit /b 1
)
exit /b 0

:cleanpath
rem из DP убираются кавычки и пробелы по краям
set "DP=!DP:"=!"
:cleanpath_l
if not defined DP exit /b 0
if not "!DP:~0,1!"==" " goto :cleanpath_r
set "DP=!DP:~1!"
goto :cleanpath_l
:cleanpath_r
if not defined DP exit /b 0
if not "!DP:~-1!"==" " exit /b 0
set "DP=!DP:~0,-1!"
goto :cleanpath_r

:pick_xsrc
rem выбор источника выгрузки: XS = диск, XOFF = 1 если это не работающая система
echo.
echo   Откуда копируем. Доступные диски:
echo.
call :listdrives
set "XS=!SystemDrive!"
set "SD="
set /p "SD=  Номер диска из списка, Enter = !SystemDrive! этот ПК: "
if defined SD (
  set "DP=!SD!"
  call :drvparse
  if not defined DL (
    echo   Нет такого номера.
    exit /b 1
  )
  set "XS=!DL!:"
)
if not exist "!XS!\" (
  echo   Такого диска нет: !XS!
  exit /b 1
)
set "XOFF=0"
if /i not "!XS!"=="!SystemDrive!" set "XOFF=1"
if "!XOFF!"=="0" (
  set "XPROF=!USERPROFILE!"
  set "LAD=!LOCALAPPDATA!"
  exit /b 0
)
echo.
echo   Диск !XS! не работающая система, с него нельзя снять настройки, сертификаты,
echo   сетевые диски и лицензию. Будут взяты только файлы: закладки и установщики.
call :pickuser "!XS!\Users" "Чей профиль на диске !XS! брать:"
if errorlevel 1 exit /b 1
set "XPROF=!PICKED!"
set "LAD=!XPROF!\AppData\Local"
exit /b 0

:exp_sources
echo.
echo   Откуда собирать установщики. Источники можно выбирать по очереди, сколько нужно:
echo.
echo     [1] профиль пользователя
echo         !XPROF!
echo.
echo     [2] профиль другого пользователя на этом ПК
echo.
echo     [3] выборочно: диск или папка
echo.
echo     [4] все диски по очереди, по каждому диску отдельный вопрос
echo.
echo     [5] Program Files выбранного диска, exe установленных программ
echo.
echo     [0] хватит, дальше
echo.
set "SC="
set /p "SC=  Ваш выбор, Enter = 1: "
if not defined SC set "SC=1"
if "!SC!"=="0" exit /b 0
if "!SC!"=="1" goto :exp_src1
if "!SC!"=="2" goto :exp_src2
if "!SC!"=="3" goto :exp_src3
if "!SC!"=="4" goto :exp_src4
if "!SC!"=="5" goto :exp_src5
echo   Введите число от 0 до 5.
goto :exp_sources
:exp_src1
set "CS=!XPROF!"
set "CD=!IDEST!\Profile"
set "CBK="
set CXD=/XD AppData "!IDEST!"
set "CLOG=!OUT!\installers_copy.log"
call :inst_copy
goto :exp_sources
:exp_src2
call :pickuser "!XS!\Users" "Чей профиль обработать:"
if errorlevel 1 goto :exp_sources
for %%I in ("!PICKED!") do set "SNM=%%~nxI"
set "CS=!PICKED!"
set "CD=!IDEST!\Profile_!SNM!"
set "CBK="
set CXD=/XD AppData "!IDEST!"
set "CLOG=!OUT!\installers_copy.log"
call :inst_copy
goto :exp_sources
:exp_src3
echo.
echo   Доступные диски:
echo.
call :listdrives
set "DP="
set /p "DP=  Номер диска из списка или полный путь к папке, Enter = назад: "
if not defined DP goto :exp_sources
set "DP=!DP:"=!"
call :isnum
if "!ISNUM!"=="0" goto :exp_src3_path
call :drvparse
if not defined DL (
  echo   Нет такого номера.
  goto :exp_sources
)
set "DP=!DL!"
goto :exp_src3_drive
:exp_src3_path
if "!DP:~-1!"=="\" set "DP=!DP:~0,-1!"
if "!DP:~1!"==":" set "DP=!DP:~0,1!"
if "!DP:~1!"=="" goto :exp_src3_drive
if not exist "!DP!\" (
  echo   Такой папки нет: !DP!
  goto :exp_sources
)
for %%I in ("!DP!") do set "SNM=%%~nxI"
set "CS=!DP!"
set "CD=!IDEST!\Folder_!SNM!"
set "CBK="
set CXD=/XD "!IDEST!"
set "CLOG=!OUT!\installers_copy.log"
call :inst_copy
goto :exp_sources
:exp_src3_drive
if not exist "!DP!:\" (
  echo   Такого диска нет: !DP!:
  goto :exp_sources
)
call :collect_one !DP!
goto :exp_sources
:exp_src4
call :collect_other
goto :exp_sources
:exp_src5
call :exp_pf "Program Files"
call :exp_pf "Program Files (x86)"
goto :exp_sources
:exp_pf
if not exist "!XS!\%~1\" exit /b 0
set "CS=!XS!\%~1"
set "CD=!IDEST!\%~1"
set "CBK="
set CXD=/XD "!IDEST!"
set "CLOG=!OUT!\installers_copy.log"
call :inst_copy
exit /b 0

:collect_other
set "SKIPDRV="
if /i not "!OUTDRV!"=="!SystemDrive!" set "SKIPDRV=!OUTDRV!"
for %%D in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if /i not "%%D:"=="!SKIPDRV!" if exist "%%D:\" (
    set "DT="
    for /f "delims=" %%T in ('fsutil fsinfo drivetype %%D: 2^>nul') do set "DT=%%T"
    echo.
    echo   Найден диск %%D: !DT!
    call :yn "Искать установщики на диске %%D:"
    if not errorlevel 2 call :collect_one %%D
  )
)
exit /b 0

:collect_one
set "CS=%~1:\."
set "CD=!IDEST!\Disk_%~1"
set "CBK="
set CXD=/XD "%~1:\Windows" "%~1:\ProgramData" "%~1:\Users" "%~1:\$Recycle.Bin" "%~1:\System Volume Information" "%~1:\Recovery" "%~1:\PerfLogs" "%~1:\MSOCache" "%~1:\Config.Msi" "!IDEST!"
call :yn "Искать также в Program Files, там много служебных файлов, объём может быть большим"
if errorlevel 2 set CXD=!CXD! "%~1:\Program Files" "%~1:\Program Files (x86)"
set "CLOG=!OUT!\installers_copy.log"
call :inst_copy
exit /b 0

:pickdisk
set "OLD="
set /a DN=0
echo   Диски со старой системой, где найдена папка Users:
for %%D in (A B D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if /i not "%%D:"=="!SystemDrive!" if exist "%%D:\Users\" (
    set /a DN+=1
    set "DK!DN!=%%D:"
    echo     [!DN!] диск %%D:
    echo.
  )
)
if !DN!==0 (
  echo   Старый диск не найден. Подключите его через переходник и проверьте, что он виден в проводнике.
  exit /b 1
)
if !DN!==1 (
  set "OLD=!DK1!"
  echo   Выбран автоматически: !OLD!
  exit /b 0
)
set "PK="
set /p "PK=  Номер диска: "
if not defined PK exit /b 1
for %%I in (!PK!) do set "OLD=!DK%%I!"
if not defined OLD exit /b 1
exit /b 0

:pickuser
rem %1 - папка Users, %2 - заголовок. Результат в PICKED
set "PICKED="
set /a PN=0
echo.
echo   %~2
for /d %%U in ("%~1\*") do (
  set "UN=%%~nxU"
  set "SKIP=0"
  if /i "!UN!"=="Public" set "SKIP=1"
  if /i "!UN!"=="Default" set "SKIP=1"
  if /i "!UN!"=="Default User" set "SKIP=1"
  if /i "!UN!"=="All Users" set "SKIP=1"
  if "!SKIP!"=="0" (
    set /a PN+=1
    set "PU!PN!=%%~fU"
    echo     [!PN!] %%~nxU
    echo.
  )
)
if !PN!==0 (
  echo   Папок пользователей не найдено.
  exit /b 1
)
set "PK="
set /p "PK=  Номер: "
if not defined PK exit /b 1
for %%I in (!PK!) do set "PICKED=!PU%%I!"
if not defined PICKED exit /b 1
exit /b 0

rem ===================== 1. ВЫГРУЗКА (старый ПК) =====================
:do_export
cls
call :title "1. ВЫГРУЗКА НАСТРОЕК СО СТАРОГО ПК"
call :admincheck
call :pick_xsrc
if errorlevel 1 goto :back
if "!XOFF!"=="1" goto :exp_afterconf
call :confuser
if errorlevel 1 goto :back
:exp_afterconf
set "PDT=Где будет папка с выгрузкой"
set "SRCDRV=!XS!"
call :pickdest
if errorlevel 1 goto :back
set "OUT=!BASE!\export_%COMPUTERNAME%"
if "!XOFF!"=="1" set "OUT=!OUT!_disk_!XS:~0,1!"
if "!XOFF!"=="1" if /i "!BASE:~0,2!"=="!XS!" echo   Внимание: выгрузка будет записана на диск-источник !XS!.
if exist "!OUT!\" (
  echo.
  echo   Папка выгрузки уже есть: !OUT!
  call :yn "Обновить файлы в ней, одноимённые будут заменены"
  if errorlevel 2 goto :back
)
if not exist "!OUT!\" mkdir "!OUT!"
if not exist "!OUT!\" (
  echo   Не удалось создать папку выгрузки.
  goto :back
)
echo.
echo   Папка выгрузки: %OUT%
echo   Источник копирования: !XS!
if "!XOFF!"=="0" echo   Запущено под пользователем: %USERNAME%
if "!XOFF!"=="0" echo   Настройки, сертификаты, надёжные сайты и сетевые диски снимаются именно с него.
echo.
if "!XOFF!"=="1" goto :exp_s9

echo   [1/10] Информация о системе
>"%OUT%\00_system_info.txt" echo Компьютер: %COMPUTERNAME%
>>"%OUT%\00_system_info.txt" echo Пользователь: %USERNAME%
>>"%OUT%\00_system_info.txt" echo Профиль: %USERPROFILE%
>>"%OUT%\00_system_info.txt" ver

echo.
echo   [2/10] Список программ
type nul > "%OUT%\_tmp.txt"
for %%K in ("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall") do (
  for /f "tokens=2,*" %%A in ('reg query %%K /s /v DisplayName 2^>nul ^| findstr /i /c:"DisplayName"') do >>"!OUT!\_tmp.txt" echo %%B
)
sort "%OUT%\_tmp.txt" > "%OUT%\02_soft_list.txt"
del "%OUT%\_tmp.txt" >nul 2>&1

echo.
echo   [3/10] Wi-Fi профили
if "%ADM%"=="1" (
  if not exist "!OUT!\03_wifi\" mkdir "!OUT!\03_wifi"
  netsh wlan export profile key=clear folder="!OUT!\03_wifi" >nul 2>&1
  echo         готово, пароли лежат открытым текстом, потом удалите папку 03_wifi
) else (
  echo         пропущено: нужен запуск от администратора
)

echo.
echo   [4/10] Сертификаты, только открытая часть
if not exist "%OUT%\04_certs\" mkdir "%OUT%\04_certs"
certutil -user -store My > "%OUT%\04_certs_list.txt" 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem Cert:\CurrentUser\My | ForEach-Object { Export-Certificate -Cert $_ -FilePath ('%OUT%\04_certs\' + $_.Thumbprint + '.cer') | Out-Null }" >nul 2>&1

echo.
echo   [5/10] Надёжные сайты
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ZoneMap\Domains" "%OUT%\05_trusted_domains.reg" /y >nul 2>&1
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings\ZoneMap\Ranges" "%OUT%\05_trusted_ranges.reg" /y >nul 2>&1

echo.
echo   [6/10] Принтеры
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Print\Printers" /s /v Port > "%OUT%\06_printers.txt" 2>nul

echo.
echo   [7/10] Сетевые диски
type nul > "%OUT%\07_network_drives.txt"
for /f "delims=" %%K in ('reg query "HKCU\Network" 2^>nul') do (
  for /f "tokens=2,*" %%A in ('reg query "%%K" /v RemotePath 2^>nul ^| findstr /i /c:"RemotePath"') do >>"!OUT!\07_network_drives.txt" echo %%~nxK: %%B
)

echo.
echo   [8/10] Лицензия КриптоПро
call :findcpc
if defined CPC (
  "!CPC!" -license -view > "!OUT!\08_cryptopro_license.txt" 2>&1
  echo         готово
) else (
  echo         КриптоПро не найден, посмотрите номер вручную: КриптоПро CSP, вкладка Общие
)

:exp_s9
echo.
echo   [9/10] Закладки браузеров, копия файлов
if not exist "%OUT%\09_browsers\" mkdir "%OUT%\09_browsers"
copy /y "!LAD!\Google\Chrome\User Data\Default\Bookmarks" "%OUT%\09_browsers\Chrome_Bookmarks" >nul 2>&1
copy /y "!LAD!\Microsoft\Edge\User Data\Default\Bookmarks" "%OUT%\09_browsers\Edge_Bookmarks" >nul 2>&1
copy /y "!LAD!\Yandex\YandexBrowser\User Data\Default\Bookmarks" "%OUT%\09_browsers\Yandex_Bookmarks" >nul 2>&1

echo.
echo   [10/10] Установщики .exe и .msi
call :yn "Собрать установщики с !XS!: рабочий стол, загрузки, документы и т.д."
if errorlevel 2 goto :exp_done
set "IDEST=%OUT%\installers_from_this_pc"
set "OUTDRV=%OUT:~0,2%"
set "MINOPT=/MIN:1000000"
call :yn "Брать только файлы крупнее 1 МБ, так меньше мусора"
if errorlevel 2 set "MINOPT="
call :exp_sources
:exp_done
set "FOUND=0"
for /f %%C in ('dir /s /b "%OUT%\installers_from_this_pc\*.exe" "%OUT%\installers_from_this_pc\*.msi" 2^>nul ^| find /c /v ""') do set "FOUND=%%C"
echo.
echo   ГОТОВО. Выгрузка лежит в: %OUT%
echo   Установщиков собрано: !FOUND!, они в подпапке installers_from_this_pc
echo   Перенесите всю выгрузку на новый ПК вместе с Gruzchik.bat.
echo   Пароли браузера выгружайте вручную: Chrome, адрес chrome://password-manager/settings
>>"%LOG%" echo [%date% %time%] export done
goto :back

rem ===================== 2. ПЕРЕНОС ПРОФИЛЯ (новый ПК) =====================
rem ===================== 2. КОПИРОВАНИЕ, подменю сценариев =====================
:do_copymenu
cls
echo.
echo   ╔══════════════════════════════════════════════════════════════════╗
echo   ║  КОПИРОВАНИЕ                                                     ║
echo   ╠══════════════════════════════════════════════════════════════════╣
echo   ║                                                                  ║
echo   ║    1   Перенос профиля со старого диска            [админ]       ║
echo   ║        профиль пользователя целиком на этот ПК                   ║
echo   ║                                                                  ║
echo   ║    2   Копия папки или диска целиком                             ║
echo   ║        новое и изменённое, ничего не удаляется                   ║
echo   ║                                                                  ║
echo   ║    3   Докопировать только недостающее                           ║
echo   ║        существующие в копии файлы не трогаются                   ║
echo   ║                                                                  ║
echo   ║    4   Обновить копию                                            ║
echo   ║        перезаписать, только если файл в источнике новее          ║
echo   ║                                                                  ║
echo   ║    5   Зеркало, точная копия                                     ║
echo   ║        УДАЛЯЕТ в копии лишнее, нужно подтверждение               ║
echo   ║                                                                  ║
echo   ║    6   Свои настройки                                            ║
echo   ║        все опции открыты, ничего не выбрано заранее              ║
echo   ║                                                                  ║
echo   ║    0   Назад                                                     ║
echo   ╚══════════════════════════════════════════════════════════════════╝
echo.
set "KC="
set /p "KC=  Ваш выбор: "
if "!KC!"=="1" goto :do_profile
if "!KC!"=="2" goto :cs_copy
if "!KC!"=="3" goto :cs_add
if "!KC!"=="4" goto :cs_upd
if "!KC!"=="5" goto :cs_mir
if "!KC!"=="6" goto :cs_own
if "!KC!"=="0" goto :menu
goto :do_copymenu

:cs_copy
if not defined CP_INIT call :cp_defaults
set "CP_MODE=1"
set "CP_TTL=КОПИЯ ПАПКИ ИЛИ ДИСКА"
goto :do_copy
:cs_add
if not defined CP_INIT call :cp_defaults
set "CP_MODE=2"
set "CP_TTL=ДОКОПИРОВАТЬ ТОЛЬКО НЕДОСТАЮЩЕЕ"
goto :do_copy
:cs_upd
if not defined CP_INIT call :cp_defaults
set "CP_MODE=3"
set "CP_TTL=ОБНОВИТЬ КОПИЮ"
goto :do_copy
:cs_mir
if not defined CP_INIT call :cp_defaults
set "CP_MODE=4"
set "CP_TTL=ЗЕРКАЛО, ТОЧНАЯ КОПИЯ"
goto :do_copy
:cs_own
if not defined CP_INIT call :cp_defaults
set "CP_TTL=СВОИ НАСТРОЙКИ"
goto :do_copy

:back_copy
echo.
pause
goto :do_copymenu

:do_profile
cls
call :title "2. КОПИРОВАНИЕ: ПЕРЕНОС ПРОФИЛЯ СО СТАРОГО ДИСКА"
call :admincheck
call :need_admin
if errorlevel 1 goto :back_copy
call :pickdisk
if errorlevel 1 goto :back_copy
call :pickuser "%OLD%\Users" "Откуда копировать, профиль на старом диске:"
if errorlevel 1 goto :back_copy
set "SRC=%PICKED%"
call :pickuser "%SystemDrive%\Users" "Куда копировать, профиль пользователя на этом ПК, если нужного нет в списке, войдите под ним один раз:"
if errorlevel 1 goto :back_copy
set "DST=%PICKED%"
echo.
set "XD="
call :yn "Копировать также AppData, данные программ, обычно не нужно"
if errorlevel 2 set "XD=/XD AppData"
echo.
echo   Источник:   !SRC!
echo   Назначение: !DST!
echo   Старое накладывается на новое, ничего не удаляется.
echo.
call :yn "Сначала пробный прогон, ничего не копирует, только показывает список"
if errorlevel 2 goto :prof_real
robocopy "!SRC!" "!DST!" /E /B /COPY:DAT /DCOPY:DAT /XJ /XO /R:1 /W:1 /MT:8 %XD% /XF NTUSER.DAT* ntuser.ini ntuser.pol /NP /L
echo.
call :yn "Выглядит правильно, копировать по-настоящему"
if errorlevel 2 goto :back_copy
:prof_real
robocopy "!SRC!" "!DST!" /E /B /COPY:DAT /DCOPY:DAT /XJ /XO /R:1 /W:1 /MT:8 %XD% /XF NTUSER.DAT* ntuser.ini ntuser.pol /NP /LOG+:"%ROOT%robocopy.log" /TEE
if errorlevel 8 (
  echo.
  echo   ОШИБКИ при копировании. Откройте robocopy.log и найдите слово ERROR.
) else (
  echo.
  echo   ГОТОВО. Профиль перенесён. Лог: robocopy.log
)
:prof_extra
echo.
call :yn "Скопировать ещё что-нибудь, например рабочие данные с другого диска"
if errorlevel 2 goto :back_copy
goto :cs_copy

rem ===================== 3. ПРОГРАММЫ, подменю =====================
:do_programs
cls
echo.
echo   ╔══════════════════════════════════════════════════════════════════╗
echo   ║  ПРОГРАММЫ                                                       ║
echo   ╠══════════════════════════════════════════════════════════════════╣
echo   ║    1   Установить программы из папки на выбор                    ║
echo   ║    2   Достать установщики со старого диска        [админ]       ║
echo   ║        нужно, если старый ПК не включается                       ║
echo   ║    3   Открыть папку с установщиками                             ║
echo   ║                                                                  ║
echo   ║    0   Назад                                                     ║
echo   ╚══════════════════════════════════════════════════════════════════╝
echo.
set "PC="
set /p "PC=  Ваш выбор: "
if "!PC!"=="1" goto :do_install
if "!PC!"=="2" goto :do_harvest
if "!PC!"=="3" goto :do_openinst
if "!PC!"=="0" goto :menu
goto :do_programs

rem ===================== 3.2 ДОСТАТЬ УСТАНОВЩИКИ СО СТАРОГО ДИСКА =====================
:do_harvest
cls
call :title "3. ПРОГРАММЫ: УСТАНОВЩИКИ .exe И .msi СО СТАРОГО ДИСКА"
call :admincheck
call :need_admin
if errorlevel 1 goto :back_prog
call :pickdisk
if errorlevel 1 goto :back_prog
echo.
set "PDT=Где будет папка с найденными установщиками"
set "SRCDRV=!OLD!"
call :pickdest
if errorlevel 1 goto :back_prog
set "DEST=!BASE!\installers_from_old_disk"
if /i "!BASE:~0,2!"=="!OLD!" (
  echo.
  echo   Внимание: папка будет создана на старом диске !OLD!, откуда вы копируете.
  echo   Лишних данных на нём не изменится, но запись идёт на этот диск.
)
echo.
echo   Откуда: !OLD!
echo   Куда:   !DEST!
call :yn "Всё верно, продолжаем"
if errorlevel 2 goto :back_prog
set "MINOPT=/MIN:1000000"
echo.
call :yn "Брать только файлы крупнее 1 МБ, так меньше мусора"
if errorlevel 2 set "MINOPT="
set "DEEP=0"
call :yn "Искать также по всему диску, кроме Windows, а не только в профилях"
if errorlevel 1 if not errorlevel 2 set "DEEP=1"
echo.
set "CS=!OLD!\Users"
set "CD=!DEST!\Users"
set "CBK=/B"
set CXD=/XD AppData "!DEST!"
set "CLOG=%ROOT%harvest.log"
call :inst_copy
call :yn "Искать также в Program Files и Program Files (x86) старого диска, то есть exe установленных программ"
if errorlevel 2 goto :harv_pf_done
call :harv_pf "Program Files"
call :harv_pf "Program Files (x86)"
:harv_pf_done
if not "%DEEP%"=="1" goto :harv_done
set "CS=!OLD!\."
set "CD=!DEST!\Disk"
set "CBK=/B"
set CXD=/XD "!OLD!\Windows" "!OLD!\ProgramData" "!OLD!\Users" "!OLD!\$Recycle.Bin" "!OLD!\System Volume Information" "!OLD!\Recovery" "!OLD!\PerfLogs" "!OLD!\MSOCache" "!OLD!\Config.Msi" "!OLD!\Program Files" "!OLD!\Program Files (x86)" "!DEST!"
set "CLOG=%ROOT%harvest.log"
call :inst_copy
:harv_done
set "FOUND=0"
for /f %%C in ('dir /s /b "!DEST!\*.exe" "!DEST!\*.msi" 2^>nul ^| find /c /v ""') do set "FOUND=%%C"
echo.
if "!FOUND!"=="0" echo   Ничего не найдено. Повторите: на вопрос про размер файлов ответьте 2, на вопрос про поиск по всему диску ответьте 1.
echo   ГОТОВО. Скопировано установщиков: !FOUND!
echo   Лежат здесь: !DEST!, структура папок сохранена.
echo   Перед установкой просмотрите список и удалите лишнее. Установка: пункт 3, затем 1.
start "" explorer "!DEST!"
goto :back_prog

rem ===================== 4. УСТАНОВКА ПРОГРАММ =====================
:harv_pf
if not exist "!OLD!\%~1\" exit /b 0
set "CS=!OLD!\%~1"
set "CD=!DEST!\%~1"
set "CBK=/B"
set CXD=/XD "!DEST!"
set "CLOG=%ROOT%harvest.log"
call :inst_copy
exit /b 0

:do_install
cls
call :title "3. ПРОГРАММЫ: УСТАНОВКА ИЗ ПАПКИ С УСТАНОВЩИКАМИ"
call :admincheck
if "%ADM%"=="1" (
  echo   Запущено от администратора. Программы только для пользователя встанут в профиль %USERNAME%.
  echo   Для таких программ запускайте Gruzchik.bat под основным пользователем, права администратора не нужны.
) else (
  echo   Запущено без прав администратора. Подходит для программ только для пользователя.
  echo   Остальные установщики сами запросят подтверждение.
)
set "DROP=0"
if "%ADM%"=="1" (
  echo.
  echo   Если установщик запущен с правами администратора, то и программа, которую он
  echo   откроет в конце, получит эти права. Чтобы этого не было, права можно понизить.
  echo   Для программ на весь компьютер понижение не подойдёт, они не встанут.
  call :yn "Запускать установщики без прав администратора"
  if not errorlevel 2 set "DROP=1"
)
set "PIP=Откуда брать установщики"
call :pickinst
if errorlevel 1 goto :back_prog
echo.
echo   Источник: !ISRC!
set /a IN=0
for /f "delims=" %%F in ('dir /s /b /a-d "!ISRC!\*.exe" "!ISRC!\*.msi" 2^>nul') do (
  if /i "%%~xF"==".exe" call :addinst "%%F"
  if /i "%%~xF"==".msi" call :addinst "%%F"
)
if !IN!==0 (
  set "TOTAL=0"
  for /f %%C in ('dir /s /b /a-d "!ISRC!" 2^>nul ^| find /c /v ""') do set "TOTAL=%%C"
  echo   В этой папке нет установщиков .exe и .msi. Всего файлов в ней: !TOTAL!
  echo   Если установщики лежат в архивах .zip, .rar, .7z или в образах .iso, их нужно сначала распаковать.
  goto :back_prog
)
echo.
echo   Найдено установщиков: !IN!
echo   Внимание: установщики запускаются с правами текущего окна. Ставьте только то, что знаете и ждёте.
set "SEL="
set /p "SEL=  Номера через пробел, A = все, Enter = назад: "
if not defined SEL goto :do_programs
if /i "!SEL!"=="A" (
  call :yn "Установить ВСЕ !IN! найденных файлов, включая старые и неизвестные"
  if errorlevel 2 goto :do_programs
  for /l %%N in (1,1,!IN!) do call :inst1 %%N
) else (
  for %%N in (!SEL!) do call :inst1 %%N
)
echo.
echo   Установка завершена. Лицензия КриптоПро CSP вводится так: пункт 6, затем 1.
goto :back_prog

:pickinst
rem выбор папки с установщиками, результат в ISRC; errorlevel 1 если отмена
set "ISRC="
set /a CN=0
call :addcand "%ROOT%installers"
call :addcand "%ROOT%installers_from_old_disk"
for /d %%E in ("%ROOT%export_*") do call :addcand "%%~fE\installers_from_this_pc"
for %%D in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
  if exist "%%D:\" (
    call :addcand "%%D:\installers"
    call :addcand "%%D:\installers_from_old_disk"
    for /d %%E in ("%%D:\export_*") do call :addcand "%%~fE\installers_from_this_pc"
  )
)
echo.
if !CN!==0 (
  echo   Папок с установщиками не найдено.
) else (
  echo   Найдены папки с установщиками:
  echo.
  for /l %%K in (1,1,!CN!) do (
    echo     [%%K] !CL%%K!
    echo         файлов: !CC%%K!
    echo.
  )
)
echo     [M] ввести путь к папке самому
echo.
set "PSEL="
set /p "PSEL=  !PIP!, номер, M или Enter = назад: "
if not defined PSEL exit /b 1
if /i "!PSEL!"=="M" goto :pickinst_manual
for %%K in (!PSEL!) do set "ISRC=!CL%%K!"
if not defined ISRC (
  echo   Нет такого номера.
  exit /b 1
)
exit /b 0
:pickinst_manual
set "ISRC="
set /p "ISRC=  Полный путь к папке: "
if not defined ISRC exit /b 1
set "ISRC=!ISRC:"=!"
if "!ISRC:~-1!"=="\" set "ISRC=!ISRC:~0,-1!"
if not exist "!ISRC!\" (
  echo   Такой папки нет: !ISRC!
  exit /b 1
)
exit /b 0

:addcand
set "CP=%~1"
if not exist "!CP!\" exit /b 0
for /l %%K in (1,1,!CN!) do if /i "!CL%%K!"=="!CP!" exit /b 0
set /a FC=0
for /f "delims=" %%F in ('dir /s /b /a-d "!CP!\*.exe" "!CP!\*.msi" 2^>nul') do (
  if /i "%%~xF"==".exe" set /a FC+=1
  if /i "%%~xF"==".msi" set /a FC+=1
)
if !FC!==0 exit /b 0
set /a CN+=1
set "CL!CN!=!CP!"
set "CC!CN!=!FC!"
exit /b 0

:addinst
set /a IN+=1
set "IX!IN!=%~1"
for %%I in ("%~1") do (
  echo     [!IN!] %%~nxI
  echo         %%~dpI
)
echo.
exit /b 0

:inst1
set "F="
set "F=!IX%1!"
if not defined F exit /b 0
echo.
echo   Установка: !F!
if "!DROP!"=="1" goto :inst1_drop
if /i "!F:~-4!"==".msi" (
  start "" /wait msiexec /i "!F!" /qb /norestart
) else (
  echo   Откроется окно установщика, пройдите его и дождитесь завершения.
  start "" /wait "!F!"
)
echo   Код возврата: !errorlevel!
exit /b 0
:inst1_drop
if /i "!F:~-4!"==".msi" (
  runas /trustlevel:0x20000 "msiexec /i \"!F!\" /norestart"
) else (
  runas /trustlevel:0x20000 "\"!F!\""
)
echo   Установщик запущен без прав администратора. Пройдите установку и дождитесь её завершения.
pause
exit /b 0

rem ===================== 5. ВОССТАНОВЛЕНИЕ НАСТРОЕК =====================
:do_restore
cls
call :title "4. ВОССТАНОВЛЕНИЕ НАСТРОЕК, под основным пользователем"
echo   Текущий пользователь: %USERNAME%
call :confuser
if errorlevel 1 goto :back
call :findexport
if errorlevel 1 (
  echo   Папка выгрузки не найдена. Положите export_ИМЯ-ПК рядом с Gruzchik.bat.
  goto :back
)
echo   Папка выгрузки: !EXP!
echo.
echo   Надёжные сайты
if exist "!EXP!\05_trusted_domains.reg" reg import "!EXP!\05_trusted_domains.reg"
if exist "!EXP!\05_trusted_ranges.reg" reg import "!EXP!\05_trusted_ranges.reg"
echo.
echo   Wi-Fi профили
if exist "!EXP!\03_wifi\*.xml" (
  for %%F in ("!EXP!\03_wifi\*.xml") do netsh wlan add profile filename="%%~fF" user=current
) else (
  echo   Профилей Wi-Fi нет, пропущено.
)
echo.
echo   Справочные файлы: список программ 02_soft_list.txt, принтеры 06_printers.txt,
echo   лицензия 08_cryptopro_license.txt, сертификаты 04_certs_list.txt.
echo   Закрытые ключи ставятся с токена: КриптоПро, Сервис, Просмотреть сертификаты в контейнере.
echo   Открытые .cer можно загрузить в хранилище: пункт 6, затем 3.
echo.
call :yn "Открыть папку выгрузки в проводнике"
if errorlevel 1 if not errorlevel 2 start "" explorer "!EXP!"
goto :back

rem ===================== 6. СЕТЕВЫЕ ДИСКИ =====================
:do_netdrives
cls
call :title "5. СЕТЕВЫЕ ДИСКИ, под основным пользователем"
call :admincheck
call :confuser
if errorlevel 1 goto :back
if "%ADM%"=="1" (
  echo   Внимание: окно запущено от администратора. Диски, подключённые отсюда,
  echo   могут не показываться в обычном проводнике. Лучше запустить без прав администратора.
  echo.
)
call :findexport
if not errorlevel 1 if exist "!EXP!\07_network_drives.txt" (
  echo   Подключение дисков из выгрузки...
  for /f "usebackq tokens=1,*" %%A in ("!EXP!\07_network_drives.txt") do call :mount "%%A" "%%B"
)
:nd_more
echo.
call :yn "Подключить ещё один сетевой диск вручную"
if errorlevel 2 goto :back
set "NL="
set "NP1="
set /p "NL=  Буква диска, например Z: "
set /p "NP1=  Путь, например \\сервер\папка: "
if not defined NL goto :nd_more
if not defined NP1 goto :nd_more
call :mount "!NL!" "!NP1!"
goto :nd_more

:mount
set "ML=%~1"
set "MP=%~2"
if not "!ML:~-1!"==":" set "ML=!ML!:"
if exist "!ML!\" (
  echo   Буква !ML! уже занята, пропущено: !MP!
  exit /b 0
)
net use !ML! "!MP!" /persistent:yes
if errorlevel 1 (
  echo   Не удалось подключить. Если нужен логин, введите его ниже, пароль спросит система.
  set "MU="
  set /p "MU=  Логин, например ДОМЕН\пользователь, Enter = пропустить: "
  if defined MU net use !ML! "!MP!" /user:!MU! * /persistent:yes
)
exit /b 0

rem ===================== 6. СЕРТИФИКАТЫ И КРИПТОПРО, подменю =====================
:do_certs
cls
echo.
echo   ╔══════════════════════════════════════════════════════════════════╗
echo   ║  СЕРТИФИКАТЫ И КРИПТОПРО                                         ║
echo   ╠══════════════════════════════════════════════════════════════════╣
echo   ║  КриптоПро                                                       ║
echo   ║    1   Ввести лицензию КриптоПро                   [админ]       ║
echo   ║    2   Показать лицензию на этом ПК                              ║
echo   ║                                                                  ║
echo   ║  Другие сертификаты                                              ║
echo   ║    3   Загрузить .cer из выгрузки в хранилище      [юзер]        ║
echo   ║    4   Открыть хранилище сертификатов пользователя               ║
echo   ║    5   Открыть список сертификатов из выгрузки                   ║
echo   ║                                                                  ║
echo   ║    0   Назад                                                     ║
echo   ╚══════════════════════════════════════════════════════════════════╝
echo.
set "CT="
set /p "CT=  Ваш выбор: "
if "!CT!"=="1" goto :do_license
if "!CT!"=="2" goto :do_licview
if "!CT!"=="3" goto :do_certimport
if "!CT!"=="4" goto :do_certmgr
if "!CT!"=="5" goto :do_certlist
if "!CT!"=="0" goto :menu
goto :do_certs

:back_cert
echo.
pause
goto :do_certs

:do_license
cls
call :title "6. КРИПТОПРО: ВВОД ЛИЦЕНЗИИ"
call :admincheck
call :need_admin
if errorlevel 1 goto :back_cert
call :findcpc
if not defined CPC (
  echo   КриптоПро CSP не найден. Сначала установите его: пункт 3, затем 1. Возможно, нужна перезагрузка.
  goto :back_cert
)
echo   Серийный номер подходит только к той версии CSP, для которой он куплен.
echo.
set "SER="
set /p "SER=  Серийный номер XXXXX-XXXXX-XXXXX-XXXXX-XXXXX: "
if not defined SER goto :back_cert
"!CPC!" -license -set "!SER!"
echo.
echo   Проверьте результат: пункт 6, затем 2, либо КриптоПро CSP, вкладка Общие.
goto :back_cert

:do_licview
cls
call :title "6. КРИПТОПРО: ЛИЦЕНЗИЯ НА ЭТОМ ПК"
call :findcpc
if not defined CPC (
  echo   КриптоПро CSP не найден на этом ПК.
  goto :back_cert
)
"!CPC!" -license -view
goto :back_cert

:do_certimport
cls
call :title "6. СЕРТИФИКАТЫ: ЗАГРУЗКА .cer ИЗ ВЫГРУЗКИ В ХРАНИЛИЩЕ"
call :confuser
if errorlevel 1 goto :back_cert
call :findexport
if errorlevel 1 (
  echo   Папка выгрузки не найдена. Положите export_ИМЯ-ПК рядом с Gruzchik.bat.
  goto :back_cert
)
if not exist "!EXP!\04_certs\*.cer" (
  echo   В выгрузке нет файлов .cer: !EXP!\04_certs
  goto :back_cert
)
echo   Выгрузка: !EXP!
echo   Это только открытые части. Закрытые ключи остаются на токене или флешке.
echo.
echo   В какое хранилище пользователя загрузить:
echo     [1] Личные
echo     [2] Доверенные лица
echo     [3] Промежуточные центры сертификации
set "ST="
set "STN="
set /p "STN=  Номер, Enter = назад: "
if not defined STN goto :back_cert
if "!STN!"=="1" set "ST=My"
if "!STN!"=="2" set "ST=TrustedPeople"
if "!STN!"=="3" set "ST=CA"
if not defined ST (
  echo   Нет такого номера.
  goto :back_cert
)
echo.
for %%F in ("!EXP!\04_certs\*.cer") do (
  echo   Загрузка: %%~nxF
  certutil -user -addstore !ST! "%%~fF" >nul 2>&1
  if errorlevel 1 (
    echo   Не удалось: %%~nxF
  ) else (
    echo   Готово
  )
)
echo.
echo   Проверить результат: пункт 6, затем 4.
goto :back_cert

:do_certmgr
start "" certmgr.msc
goto :do_certs

:do_certlist
call :findexport
if errorlevel 1 (
  echo   Папка выгрузки не найдена.
  goto :back_cert
)
if not exist "!EXP!\04_certs_list.txt" (
  echo   Файла 04_certs_list.txt в выгрузке нет.
  goto :back_cert
)
start "" notepad "!EXP!\04_certs_list.txt"
goto :do_certs

:do_openinst
set "PIP=Какую папку открыть"
call :pickinst
if errorlevel 1 goto :do_programs
start "" explorer "!ISRC!"
goto :do_programs

rem ===================== 2. КОПИРОВАНИЕ: ПАПКИ И ДИСКИ, общий движок =====================
:do_copy
cls
if not defined CP_TTL set "CP_TTL=КОПИЯ ПАПКИ ИЛИ ДИСКА"
call :title "2. КОПИРОВАНИЕ: !CP_TTL!"
call :admincheck
if not defined CP_INIT call :cp_defaults
echo   Режим и остальные опции можно изменить на следующем шаге.
echo   В копии что-либо удаляется только в режиме ЗЕРКАЛО и после подтверждения.
echo.
echo   ОТКУДА копировать, папка или диск целиком:
call :pickdest_any
if errorlevel 1 goto :back_copy
set "CP_SRC=!BASE!"
echo.
echo   КУДА копировать, лучше другой носитель. Новую папку можно создать:
set "PD_NEW=1"
call :pickdest_any
if errorlevel 1 goto :back_copy
set "CP_DST=!BASE!"
if /i "!CP_SRC!"=="!CP_DST!" (
  echo.
  echo   Источник и назначение совпадают, укажите другое место.
  goto :back_copy
)
rem ---- запрет копировать внутрь самого себя ----
set "CP_S=!CP_SRC!\"
set "CP_T=!CP_DST!\"
set /a CP_N=0
:cp_len
if "!CP_S:~%CP_N%,1!"=="" goto :cp_lend
set /a CP_N+=1
goto :cp_len
:cp_lend
if /i "!CP_T:~0,%CP_N%!"=="!CP_S!" (
  echo.
  echo   Место назначения находится внутри источника, так копировать нельзя.
  goto :back_copy
)
rem ---- имя папки в копии и аргументы robocopy ----
set "CP_ROOT=0"
if "!CP_SRC:~-1!"==":" set "CP_ROOT=1"
set "CP_NAME="
if "!CP_ROOT!"=="1" (
  set "CP_NAME=Disk_!CP_SRC:~0,1!"
  set CP_SRCA="!CP_SRC!\."
) else (
  for %%I in ("!CP_SRC!") do set "CP_NAME=%%~nxI"
  set CP_SRCA="!CP_SRC!"
)

:cp_menu
cls
call :title "2. КОПИРОВАНИЕ: ОПЦИИ"
set "CL1=все подпапки, включая пустые"
if "!CP_SUB!"=="2" set "CL1=без пустых подпапок"
set "CL2=копировать новое и изменённое, по умолчанию"
if "!CP_MODE!"=="2" set "CL2=не трогать уже существующие файлы"
if "!CP_MODE!"=="3" set "CL2=только если файл в источнике новее"
if "!CP_MODE!"=="4" set "CL2=ЗЕРКАЛО, УДАЛИТ в копии лишнее"
set "CL3=0 повторов, сразу пропускать, быстро"
if "!CP_RET!"=="1" set "CL3=3 повтора с паузой 5 сек, для плохих дисков"
set "CL4=1 поток, щадяще для плохого диска"
if not "!CP_MT!"=="1" set "CL4=!CP_MT! потоков, быстрее на исправных дисках"
set "CL5=нет"
if "!CP_APP!"=="Y" set "CL5=ДА"
set "CL6=нет"
if "!CP_JUNK!"=="Y" set "CL6=ДА"
set "CL7=нет, только содержимое и даты"
if "!CP_ACL!"=="Y" set "CL7=ДА, владелец и права доступа"
set "CL8=нет"
if "!CP_BK!"=="Y" set "CL8=ДА, нужны права администратора"
set "CL9=нет"
if "!CP_REST!"=="Y" set "CL9=ДА, медленнее, для сети"
set "CL10=ДА"
if "!CP_DRY!"=="N" set "CL10=нет"
set "CL11=ДА"
if "!CP_VER!"=="N" set "CL11=нет"
set "CL12=ДА"
if "!CP_MKDIR!"=="N" set "CL12=нет, содержимое прямо в указанное место"
if "!CP_MKDIR!"=="Y" (set "CP_FULL=!CP_DST!\!CP_NAME!") else (set "CP_FULL=!CP_DST!")
if "!CP_FULL:~-1!"==":" set "CP_FULL=!CP_FULL!\."
echo   Откуда : !CP_SRC!
echo   Куда   : !CP_FULL!
echo.
echo     1   Подпапки ................................ !CL1!
echo     2   Режим ................................... !CL2!
echo     3   Повторы при ошибках чтения .............. !CL3!
echo     4   Потоки .................................. !CL4!
echo     5   Исключить AppData ....................... !CL5!
echo     6   Пропускать мусор, tmp и Thumbs.db ....... !CL6!
echo     7   Копировать права NTFS ................... !CL7!
echo     8   Режим /B, файлы без доступа ............. !CL8!
echo     9   Перезапускаемый режим /Z ................ !CL9!
echo    10   Пробный прогон перед копированием ....... !CL10!
echo    11   Сверка после копирования ................ !CL11!
echo    12   Создать папку с именем источника ........ !CL12!
echo.
echo   Номер опции, чтобы изменить. ?  справка по опциям.
echo   Enter, начать.   0, выбрать другие папки.
echo.
set "CP_C="
set /p "CP_C=  : "
if not defined CP_C goto :cp_go
if "!CP_C!"=="0" goto :do_copy
if "!CP_C!"=="?" goto :cp_help
if "!CP_C!"=="1" call :cp_flip12 CP_SUB
if "!CP_C!"=="2" set /a CP_MODE=CP_MODE%%4+1
if "!CP_C!"=="3" call :cp_flip01 CP_RET
if "!CP_C!"=="4" call :cp_cycmt
if "!CP_C!"=="5" call :cp_flipyn CP_APP
if "!CP_C!"=="6" call :cp_flipyn CP_JUNK
if "!CP_C!"=="7" call :cp_flipyn CP_ACL
if "!CP_C!"=="8" call :cp_flipyn CP_BK
if "!CP_C!"=="9" call :cp_flipyn CP_REST
if "!CP_C!"=="10" call :cp_flipyn CP_DRY
if "!CP_C!"=="11" call :cp_flipyn CP_VER
if "!CP_C!"=="12" call :cp_flipyn CP_MKDIR
goto :cp_menu

:cp_defaults
set "CP_INIT=1"
set "CP_SUB=1"
set "CP_MODE=1"
set "CP_RET=0"
set "CP_MT=1"
set "CP_APP=N"
set "CP_JUNK=N"
set "CP_ACL=N"
set "CP_BK=N"
set "CP_REST=N"
set "CP_DRY=Y"
set "CP_VER=Y"
set "CP_MKDIR=Y"
exit /b 0

:cp_flipyn
if "!%~1!"=="Y" (set "%~1=N") else (set "%~1=Y")
exit /b 0

:cp_flip12
if "!%~1!"=="1" (set "%~1=2") else (set "%~1=1")
exit /b 0

:cp_flip01
if "!%~1!"=="0" (set "%~1=1") else (set "%~1=0")
exit /b 0

:cp_cycmt
if "!CP_MT!"=="1" (
  set "CP_MT=8"
) else if "!CP_MT!"=="8" (
  set "CP_MT=16"
) else (
  set "CP_MT=1"
)
exit /b 0

:cp_help
cls
call :title "ОПИСАНИЕ ОПЦИЙ КОПИРОВАНИЯ, страница 1 из 2"
echo   1. Подпапки
echo      Все подпапки, даже пустые, или только те, где есть файлы.
echo      Для бекапа лучше все: структура останется такой же.
echo.
echo   2. Режим
echo      новое и изменённое: копирует то, чего нет в копии, и файлы,
echo      которые отличаются по размеру или дате. Ничего не удаляет.
echo      не трогать существующие: добавляет только отсутствующие файлы,
echo      уже лежащие в копии не перезаписываются. Удобно для докопирования.
echo      только если источник новее: перезаписывает лишь более старые
echo      файлы в копии.
echo      ЗЕРКАЛО: копия становится точной копией источника, всё лишнее
echo      в копии УДАЛЯЕТСЯ. Опасно, нужно вручную вписать слово DELETE.
echo.
echo   3. Повторы при ошибках чтения
echo      0 повторов: нечитаемый файл пропускается сразу, копирование идёт
echo      дальше, это быстро. 3 повтора с паузой 5 сек: даёт диску шанс
echo      прочитать сбойный файл, но может сильно замедлить копирование.
echo.
echo   4. Потоки
echo      1 поток самый щадящий вариант, лучше для диска с ошибками.
echo      8 или 16 потоков быстрее на множестве мелких файлов исправного
echo      диска, но нагружают диск сильнее.
echo.
echo   5. Исключить AppData
echo      Пропускает папки AppData, кэши и настройки программ. Для личных
echo      файлов обычно не нужны, а места занимают много. Если нужна почта
echo      или профиль браузера, оставьте выключенным.
echo.
echo   6. Пропускать мусор
echo      Не копирует файлы tmp, Thumbs.db и временные файлы Office.
echo.
pause
cls
call :title "ОПИСАНИЕ ОПЦИЙ КОПИРОВАНИЯ, страница 2 из 2"
echo   7. Копировать права NTFS
echo      Переносит владельца и права доступа. Нужны права администратора.
echo      Для обычного бекапа не требуется.
echo.
echo   8. Режим /B
echo      Позволяет читать файлы, к которым нет доступа по правам, если
echo      запущено от администратора. Включайте при ошибках Access denied.
echo.
echo   9. Перезапускаемый режим /Z
echo      Продолжает копирование большого файла после обрыва связи.
echo      Нужен для сетевых папок, на локальных дисках только замедляет.
echo.
echo  10. Пробный прогон
echo      Перед настоящим копированием показывает список того, что будет
echo      скопировано, и ничего не копирует. Потом спросит, продолжать ли.
echo.
echo  11. Сверка после копирования
echo      Ещё раз сравнивает источник и копию по размеру и дате. Пустой
echo      список значит, что все файлы на месте. В режимах 2 и 3 различия
echo      ожидаемы, там нарочно не перезаписываются часть файлов.
echo.
echo  12. Создать папку с именем источника
echo      ДА: копия ляжет в Куда\ИмяИсточника. Нет: содержимое источника
echo      копируется прямо в указанное место.
echo.
echo   Всегда включено:
echo      не заходит в ссылки junction, чтобы не зациклиться; даты и атрибуты
echo      сохраняются; служебная System Volume Information и корзина
echo      пропускаются; pagefile.sys, hiberfil.sys, swapfile.sys не
echo      копируются; лог пишется в robocopy.log рядом со скриптом.
echo.
pause
goto :cp_menu

:cp_go
if /i "!CP_FULL!"=="!CP_SRC!" goto :cp_same
if not "!CP_MODE!"=="4" goto :cp_build
set "CP_Y=!CP_FULL!\"
if "!CP_FULL:~-2!"=="\." set "CP_Y=!CP_FULL:~0,-1!"
set "CP_X=!CP_S!"
call :cp_under
if not errorlevel 1 goto :cp_mirbad
echo.
echo   ВНИМАНИЕ: режим ЗЕРКАЛО удаляет в месте назначения всё, чего нет в источнике.
echo   Место назначения: !CP_FULL!
set "CP_MIRC="
set /p "CP_MIRC=  Для подтверждения впишите слово DELETE, иначе вернёмся в меню: "
if /i not "!CP_MIRC!"=="DELETE" goto :cp_menu

:cp_build
if "!CP_BK!"=="Y" if "!ADM!"=="0" goto :cp_needadm
if "!CP_ACL!"=="Y" if "!ADM!"=="0" goto :cp_needadm
set "CP_SUBF=/E"
if "!CP_SUB!"=="2" set "CP_SUBF=/S"
if "!CP_MODE!"=="4" set "CP_SUBF=/E"
set "CP_O=/XJ !CP_SUBF!"
if "!CP_MODE!"=="2" set "CP_O=!CP_O! /XC /XN /XO"
if "!CP_MODE!"=="3" set "CP_O=!CP_O! /XO"
if "!CP_MODE!"=="4" set "CP_O=!CP_O! /MIR"
if "!CP_RET!"=="1" (set "CP_O=!CP_O! /R:3 /W:5") else (set "CP_O=!CP_O! /R:0 /W:0")
if not "!CP_MT!"=="1" set "CP_O=!CP_O! /MT:!CP_MT!"
if "!CP_ACL!"=="Y" (set "CP_O=!CP_O! /COPYALL /DCOPY:DAT") else (set "CP_O=!CP_O! /COPY:DAT /DCOPY:DAT")
if "!CP_BK!"=="Y" set "CP_O=!CP_O! /B"
if "!CP_REST!"=="Y" set "CP_O=!CP_O! /Z"
set CP_XD=/XD "System Volume Information" "$RECYCLE.BIN"
if "!CP_APP!"=="Y" set CP_XD=!CP_XD! AppData
set "CP_XF=pagefile.sys hiberfil.sys swapfile.sys"
if "!CP_JUNK!"=="Y" set "CP_XF=!CP_XF! *.tmp Thumbs.db ~$*"
echo.
echo   ----------------------------------------------------------------
echo   Источник : !CP_SRC!
echo   Копия    : !CP_FULL!
echo   Параметры: !CP_O!
echo   Лог      : %ROOT%robocopy.log
echo   ----------------------------------------------------------------
call :yn "Продолжить"
if errorlevel 2 goto :cp_menu
if "!CP_DRY!"=="N" goto :cp_real
echo.
echo   Пробный прогон, ничего не копируется, только список:
echo.
robocopy !CP_SRCA! "!CP_FULL!" !CP_O! !CP_XD! /XF !CP_XF! /NP /L
echo.
call :yn "Выглядит правильно, копировать по-настоящему"
if errorlevel 2 goto :cp_menu

:cp_real
echo.
echo   Копирование, окно не закрывайте.
echo.
robocopy !CP_SRCA! "!CP_FULL!" !CP_O! !CP_XD! /XF !CP_XF! /NP /LOG+:"%ROOT%robocopy.log" /TEE
set "CP_RC=!errorlevel!"
if "!CP_ROOT!"=="1" if "!CP_MKDIR!"=="Y" attrib -s -h "!CP_FULL!" >nul 2>&1
>>"%LOG%" echo [%date% %time%] copy !CP_SRC! to !CP_FULL!, code !CP_RC!
echo.
if !CP_RC! GEQ 16 goto :cp_fatal
if !CP_RC! GEQ 8 (
  echo   ОШИБКИ при копировании, часть файлов не скопирована, код !CP_RC!.
  echo   Откройте robocopy.log и найдите слово ERROR.
) else (
  echo   Копирование завершено без ошибок.
)
if "!CP_VER!"=="N" goto :cp_again
echo.
echo   Сверка источника и копии...
robocopy !CP_SRCA! "!CP_FULL!" !CP_SUBF! /XJ /FFT /L /XX /R:0 /W:0 /NJH /NJS /NDL /NP !CP_XD! /XF !CP_XF! > "%TEMP%\gz_verify.txt"
set "CP_DIFF=0"
for /f %%N in ('findstr /r "[0-9]" "%TEMP%\gz_verify.txt" ^| find /c /v ""') do set "CP_DIFF=%%N"
echo.
if "!CP_DIFF!"=="0" (
  echo   СВЕРКА: всё совпадает, все файлы на месте.
) else (
  echo   СВЕРКА: не совпало файлов: !CP_DIFF!. Список:
  echo.
  type "%TEMP%\gz_verify.txt"
)
goto :cp_again

:cp_fatal
echo   ОШИБКА: robocopy не смог выполнить копирование, код !CP_RC!.
echo   Проверьте пути, права и свободное место. Лог: robocopy.log
goto :cp_again

:cp_same
echo.
echo   Источник и место назначения совпадают. Измените опцию 12 или выберите другое место.
echo.
pause
goto :cp_menu

:cp_mirbad
echo.
echo   Зеркало здесь удалило бы сам источник, он лежит внутри места назначения.
echo   Включите опцию 12 или выберите другую папку назначения.
echo.
pause
goto :cp_menu

:cp_under
rem вход CP_X и CP_Y, оба с \ в конце, код 0 если CP_X начинается с CP_Y
set /a CP_M=0
:cp_under_l
if "!CP_Y:~%CP_M%,1!"=="" goto :cp_under_e
set /a CP_M+=1
goto :cp_under_l
:cp_under_e
if /i "!CP_X:~0,%CP_M%!"=="!CP_Y!" exit /b 0
exit /b 1

:cp_needadm
call :need_admin
echo.
pause
goto :cp_menu

:cp_again
call :yn "Скопировать что-нибудь ещё"
if errorlevel 2 goto :back_copy
goto :do_copy
