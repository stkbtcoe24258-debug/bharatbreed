@echo off
echo Setting up Flutter environment...

REM Update this path to your Flutter SDK location
set FLUTTER_PATH=C:\src\flutter

REM Add Flutter to PATH
setx PATH "%PATH%;%FLUTTER_PATH%\bin"

echo Flutter path has been added to your system.
echo Please restart your terminal and try 'flutter doctor' again.
pause
