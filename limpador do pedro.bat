@echo off
title limpeza do pedro
color 0A
setlocal enabledelayedexpansion

net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb runAs"
    exit
)

set BASEDIR=%~dp0
set LOG=%BASEDIR%support_log.txt

echo =================================== >> %LOG%
echo inicio: %date% %time% >> %LOG%
echo =================================== >> %LOG%

:menu
cls
echo.
echo 1. diagnostico inteligente
echo 2. limpeza rapida
echo 3. limpeza completa
echo 4. ferramentas de sistema
echo 5. abrir log
echo 6. testar internet
echo 0. sair
echo.

choice /c 1234560 /n /m "escolha uma opcao: "
set op=%errorlevel%

if %op%==1 goto diag
if %op%==2 goto clean_fast
if %op%==3 goto clean_all
if %op%==4 goto tools
if %op%==5 start notepad %LOG% & goto menu
if %op%==6 goto check_net
if %op%==7 goto end

goto menu

:diag
cls
echo executando diagnostico...

set REPORT=%BASEDIR%diagnostico_%date:~6,4%%date:~3,2%%date:~0,2%.txt
echo relatorio de diagnostico > %REPORT%
echo data: %date% %time% >> %REPORT%
echo. >> %REPORT%

for /f "skip=1" %%p in ('wmic cpu get loadpercentage') do (
    if not "%%p"=="" set CPU=%%p
)

echo cpu: !CPU!%% >> %REPORT%

for /f "skip=1 tokens=1,2" %%a in ('wmic OS get FreePhysicalMemory^,TotalVisibleMemorySize') do (
    if not "%%a"=="" (
        set FREE=%%a
        set TOTAL=%%b
    )
)

set /a USED=%TOTAL%-%FREE%
set /a PERCENT=%USED%*100/%TOTAL%

echo ram: !PERCENT!%% >> %REPORT%

for /f "skip=1 tokens=1,2,3" %%a in ('wmic logicaldisk get caption^,freespace^,size') do (
    if not "%%a"=="" (
        set DRIVE=%%a
        set FREE=%%b
        set SIZE=%%c
    )
)

echo diagnostico finalizado >> %LOG%
pause
goto menu

:clean_fast
cls
echo limpeza rapida...

call :temp
call :recycle

echo concluido
pause
goto menu

:clean_all
cls
echo limpeza completa...

call :temp
call :win
call :cache
call :prefetch
call :recycle

echo concluido
pause
goto menu

:tools
cls
echo 1 - ver ip
echo 2 - testar ping (google dns)
echo 3 - informacoes do sistema
echo 0 - voltar

choice /c 12340 /n /m "escolha: "
set t=%errorlevel%

if %t%==1 ipconfig & pause & goto menu
if %t%==2 ping 8.8.8.8 & pause & goto menu
if %t%==3 systeminfo & pause & goto menu
if %t%==4 goto menu

goto menu

:check_net
cls
echo testando conexao...

ping -n 1 8.8.8.8 >nul 2>&1

if %errorlevel%==0 (
    echo internet ok
    echo internet ok >> %LOG%
) else (
    echo sem conexao
    echo internet fail >> %LOG%
)

pause
goto menu

:: funcoes

:temp
del /q /f "%temp%\*.*" >nul 2>&1
echo temp ok >> %LOG%
goto :eof

:win
del /q /f "C:\Windows\Temp\*.*" >nul 2>&1
echo win temp ok >> %LOG%
goto :eof

:cache
rd /s /q "%LocalAppData%\Google\Chrome\User Data\Default\Cache" >nul 2>&1
rd /s /q "%LocalAppData%\Microsoft\Edge\User Data\Default\Cache" >nul 2>&1
echo cache ok >> %LOG%
goto :eof

:prefetch
del /q /f "C:\Windows\Prefetch\*.*" >nul 2>&1
echo prefetch ok >> %LOG%
goto :eof

:recycle
powershell -command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"
echo recycle ok >> %LOG%
goto :eof

:end
echo fim: %date% %time% >> %LOG%
exit
