@echo off
rem Compile MorrowveilVoix.exe avec le compilateur C# fourni avec Windows (.NET Framework 4).
rem   compiler.bat         -> ..\MorrowveilVoix.exe
rem   compiler.bat tests   -> compile et lance les auto-tests
setlocal
set "FW=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319"
if not exist "%FW%\csc.exe" set "FW=%WINDIR%\Microsoft.NET\Framework\v4.0.30319"
set "CSC=%FW%\csc.exe"
if not exist "%CSC%" (
    echo .NET Framework 4 introuvable : installe-le depuis le site de Microsoft.
    pause
    exit /b 1
)
cd /d "%~dp0"
set "REFS=-r:System.Web.Extensions.dll -r:System.Windows.Forms.dll -r:System.Drawing.dll -r:System.Core.dll"
if /i "%~1"=="tests" (
    "%CSC%" -nologo -utf8output -target:exe -define:TESTS -out:MorrowveilVoix-tests.exe %REFS% -lib:"%FW%\WPF" -r:UIAutomationClient.dll -r:UIAutomationTypes.dll MorrowveilVoix.cs || exit /b 1
    .\MorrowveilVoix-tests.exe
    set "R=%errorlevel%"
    del MorrowveilVoix-tests.exe
    exit /b %R%
)
"%CSC%" -nologo -utf8output -target:winexe -optimize+ -out:..\MorrowveilVoix.exe %REFS% MorrowveilVoix.cs || (pause & exit /b 1)
echo MorrowveilVoix.exe compile dans le dossier client.
