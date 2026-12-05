@echo off
rem Builds MyScreenSaver.exe and MyScreenSaver.scr (Delphi 13, Win64) in this folder
setlocal
call "C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat"
pushd "%~dp0"
rem EVERYTHING is built in this folder (exe, dcu, dcp, bpl, hpp): no other drive or folder (the IDE library settings point
rem the package output to P:\Bin\Win64, which may not exist; the properties below override it)
set OUT=%~dp0.
rem the version resource: MyScreenSaverVersion.rc -> MyScreenSaverVersion.res (the version is set by hand in the .rc)
brcc32 -fo MyScreenSaverVersion.res MyScreenSaverVersion.rc
if errorlevel 1 (popd & exit /b 1)
rem MyScreenSaver.res (main icon, manifest) is generated from the dproj; dcc64 alone never refreshes it, so the
rem stale one is deleted and msbuild makes a new one and builds the exe
del MyScreenSaver.res 2>nul
rem the library path of the IDE (registry) has P:\Bin\Win64 and P:\Bin\Res: the standard Delphi paths only (%%3B = a semicolon inside a value)
set LIBPATH=%BDS%\lib\Win64\release%%3B%BDS%\Imports%%3B%BDS%\include
msbuild MyScreenSaver.dproj /t:Build /p:Config=Release /p:Platform=Win64 /p:DCC_ExeOutput="%OUT%" /p:DCC_DcuOutput="%OUT%" /p:DCC_BplOutput="%OUT%" /p:DCC_DcpOutput="%OUT%" /p:DelphiHPPOutputPath="%OUT%" /p:DCC_ResourceOutput="%OUT%" /p:DCC_ObjOutput="%OUT%" /p:DCC_BpiOutput="%OUT%" /p:DCC_HppOutput="%OUT%" /p:DelphiLibraryPath="%LIBPATH%" /p:DCC_MapFile=0 /v:m /nologo
set ERR=%ERRORLEVEL%
if %ERR% neq 0 (popd & exit /b %ERR%)
copy /y MyScreenSaver.exe MyScreenSaver.scr >nul
if errorlevel 1 (popd & exit /b 1)
popd
echo Built MyScreenSaver.exe and MyScreenSaver.scr (Win64)
