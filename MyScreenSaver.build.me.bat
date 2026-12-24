@echo off
rem Build MyScreenSaver.exe and MyScreenSaver.scr (Delphi 13, Win64) in this folder.
rem
rem Usage: MyScreenSaver.build.me.bat [Config]
rem   Config  optional build configuration: Debug or Release (default).
rem
rem Exit code: 0 - built, 1 - failed.
setlocal

set "RSVARS=%ProgramFiles(x86)%\Embarcadero\Studio\37.0\bin\rsvars.bat"
if not exist "%RSVARS%" (
  echo ERROR: Delphi 13 not found: "%RSVARS%"
  exit /b 1
)
call "%RSVARS%"

rem a running instance locks the exe / scr: stop before anything is changed
for %%P in (MyScreenSaver.exe MyScreenSaver.scr) do (
  tasklist /NH /FI "IMAGENAME eq %%P" | "%SystemRoot%\System32\find.exe" /I "%%P" >nul
  if not errorlevel 1 (
    echo ERROR: %%P is running. Close it and run again.
    exit /b 1
  )
)

set "CONFIG=Release"
if not "%~1"=="" set "CONFIG=%~1"

echo ==== Building MyScreenSaver.dproj (Win64, %CONFIG%) ====
pushd "%~dp0"
rem EVERYTHING is built in this folder (exe, dcu, dcp, bpl, hpp): no other drive or folder (the IDE library settings point
rem the package output to P:\Bin\Win64, which may not exist; the properties below override it)
set "OUT=%~dp0."
rem the version resource: MyScreenSaverVersion.rc -> MyScreenSaverVersion.res (the version is set by hand in the .rc)
brcc32 -fo MyScreenSaverVersion.res MyScreenSaverVersion.rc
if errorlevel 1 goto :failed

rem MyScreenSaver.res (main icon, manifest) is generated from the dproj; dcc64 alone never refreshes it, so the
rem stale one is moved aside and msbuild makes a new one. It is restored when the build fails.
if exist MyScreenSaver.res move /y MyScreenSaver.res MyScreenSaver.res.bak >nul

rem the library path of the IDE (registry) has P:\Bin\Win64 and P:\Bin\Res: the standard Delphi paths only (%%3B = a semicolon inside a value)
set LIBPATH=%BDS%\lib\Win64\release%%3B%BDS%\Imports%%3B%BDS%\include
msbuild MyScreenSaver.dproj /t:Build /p:Config=%CONFIG% /p:Platform=Win64 /p:DCC_ExeOutput="%OUT%" /p:DCC_DcuOutput="%OUT%" /p:DCC_BplOutput="%OUT%" /p:DCC_DcpOutput="%OUT%" /p:DelphiHPPOutputPath="%OUT%" /p:DCC_ResourceOutput="%OUT%" /p:DCC_ObjOutput="%OUT%" /p:DCC_BpiOutput="%OUT%" /p:DCC_HppOutput="%OUT%" /p:DelphiLibraryPath="%LIBPATH%" /p:DCC_MapFile=0 /v:m /nologo
if errorlevel 1 goto :failed
del MyScreenSaver.res.bak 2>nul

copy /y MyScreenSaver.exe MyScreenSaver.scr >nul
if errorlevel 1 goto :failed
popd
echo Built MyScreenSaver.exe and MyScreenSaver.scr (Win64, %CONFIG%)
exit /b 0

:failed
if exist MyScreenSaver.res.bak move /y MyScreenSaver.res.bak MyScreenSaver.res >nul
popd
echo FAILED: MyScreenSaver
exit /b 1
