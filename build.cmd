@echo off
setlocal
cd /d "%~dp0"
if not defined VSCMD_VER call "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat" arm64 >nul
if errorlevel 1 exit /b 1
set NAME=tsuru
set MODE=
set PADLIB=xinput.lib
if /i "%~1"=="check" (
  set NAME=CHECK
  set MODE=/DCHECK /DOFFSCREEN
) else if /i "%~1"=="buttons" (
  set NAME=buttons
  set MODE=/DCHECK
) else if not "%~1"=="" (
  echo Usage: build.cmd [check or buttons]
  exit /b 1
)
if defined MODE set PADLIB=
cl /nologo /c /O1 /Os /GF /GS- /Zl /GR- /W3 /Gy /Gw /fp:fast /Oi %MODE% /Fo"%NAME%.obj" tsuru.c || exit /b 1
lld-link /nologo /machine:arm64 /out:"%NAME%.exe" "%NAME%.obj" /entry:mainCRTStartup /subsystem:windows /nodefaultlib /opt:ref /opt:icf /merge:.rdata=.text /merge:.pdata=.text /timestamp:0 /map:"%NAME%.map" kernel32.lib user32.lib d3d11.lib d3dcompiler.lib winmm.lib cabinet.lib %PADLIB% || exit /b 1
del "%NAME%.obj"
for %%F in ("%NAME%.exe") do (
  echo %%F %%~zF bytes
  if "%NAME%"=="tsuru" if %%~zF GTR 16384 exit /b 2
)
