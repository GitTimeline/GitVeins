@echo off
cd /d "%~dp0"
where dotnet >nul 2>nul || (echo Install the .NET 10 SDK first.& goto :fail)
if exist build\standalone rmdir /s /q build\standalone
dotnet publish src\TimelineVisualizer.csproj -c Release -o build\standalone || goto :fail
call add-webview2.cmd build\standalone
if errorlevel 1 echo WARNING: this build uses the WebView2 installed in Windows.
start "" "build\standalone\GitVeins.exe"
exit /b 0
:fail
pause
exit /b 1
