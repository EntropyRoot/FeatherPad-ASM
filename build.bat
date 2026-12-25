@echo off
setlocal
cd /d "%~dp0"

where ml64 >nul 2>nul
if not errorlevel 1 goto build

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "%VSWHERE%" (
  set "PATH=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer;%PATH%"
  for /f "delims=" %%i in ('vswhere.exe -latest -prerelease -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath') do set "VSROOT=%%i"
)
if defined VSROOT if exist "%VSROOT%\Common7\Tools\VsDevCmd.bat" (
  call "%VSROOT%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 >nul
)

where ml64 >nul 2>nul
if errorlevel 1 (
  echo Error: MASM x64 was not found.
  echo Install Visual Studio Build Tools with Desktop development with C++.
  exit /b 1
)

:build
if not exist "bin" mkdir "bin"
if not exist ".build" mkdir ".build"

ml64 /nologo /c /W3 /Fo ".build\BabyPad.obj" "src\BabyPad.asm"
if errorlevel 1 goto build_failed

link /nologo /machine:x64 /subsystem:windows /entry:WinMainCRTStartup ^
  /nodefaultlib /opt:ref /opt:icf /manifest:no /release /debug:none ^
  /merge:.rdata=.text /merge:.pdata=.text ^
  /out:"bin\BabyPad.exe" ".build\BabyPad.obj" ^
  kernel32.lib user32.lib gdi32.lib comdlg32.lib
if errorlevel 1 goto build_failed

ml64 /nologo /c /W3 /Fo ".build\FatherPad.obj" "src\FatherPad.asm"
if errorlevel 1 goto build_failed

link /nologo /machine:x64 /subsystem:windows /entry:WinMainCRTStartup ^
  /nodefaultlib /opt:ref /opt:icf /manifest:no /release /debug:none ^
  /merge:.rdata=.text /merge:.pdata=.text ^
  /out:"bin\FatherPad.exe" ".build\FatherPad.obj" ^
  kernel32.lib user32.lib gdi32.lib comdlg32.lib comctl32.lib
if errorlevel 1 goto build_failed

ml64 /nologo /c /W3 /Fo ".build\GrandFatherPad.obj" "src\GrandFatherPad.asm"
if errorlevel 1 goto build_failed

link /nologo /machine:x64 /subsystem:windows /entry:WinMainCRTStartup ^
  /nodefaultlib /opt:ref /opt:icf /manifest:no /release /debug:none ^
  /merge:.rdata=.text /merge:.pdata=.text ^
  /out:"bin\GrandFatherPad.exe" ".build\GrandFatherPad.obj" ^
  kernel32.lib user32.lib gdi32.lib comdlg32.lib comctl32.lib
if errorlevel 1 goto build_failed

ml64 /nologo /c /W3 /Fo ".build\FamilyPad.obj" "src\FamilyPad.asm"
if errorlevel 1 goto build_failed

link /nologo /machine:x64 /subsystem:windows /entry:WinMainCRTStartup ^
  /nodefaultlib /opt:ref /opt:icf /manifest:no /release /debug:none ^
  /merge:.rdata=.text /merge:.pdata=.text ^
  /out:"bin\FamilyPad.exe" ".build\FamilyPad.obj" ^
  kernel32.lib user32.lib gdi32.lib comdlg32.lib comctl32.lib shell32.lib
if errorlevel 1 goto build_failed

ml64 /nologo /c /W3 /Fo ".build\FamilyCodePad.obj" "src\FamilyCodePad.asm"
if errorlevel 1 goto build_failed

link /nologo /machine:x64 /subsystem:windows /entry:WinMainCRTStartup ^
  /nodefaultlib /opt:ref /opt:icf /manifest:no /release /debug:none ^
  /merge:.rdata=.text /merge:.pdata=.text ^
  /out:"bin\FamilyCodePad.exe" ".build\FamilyCodePad.obj" ^
  kernel32.lib user32.lib gdi32.lib comdlg32.lib comctl32.lib shell32.lib
if errorlevel 1 goto build_failed

del /q ".build\BabyPad.obj" ".build\FatherPad.obj" ".build\GrandFatherPad.obj" ".build\FamilyPad.obj" ".build\FamilyCodePad.obj" 2>nul
rmdir ".build" 2>nul
echo Built: bin\BabyPad.exe bin\FatherPad.exe bin\GrandFatherPad.exe bin\FamilyPad.exe bin\FamilyCodePad.exe
exit /b 0

:build_failed
set "BUILD_EXIT=%ERRORLEVEL%"
del /q ".build\BabyPad.obj" ".build\FatherPad.obj" ".build\GrandFatherPad.obj" ".build\FamilyPad.obj" ".build\FamilyCodePad.obj" 2>nul
rmdir ".build" 2>nul
echo Build failed with exit code %BUILD_EXIT%.
exit /b %BUILD_EXIT%
