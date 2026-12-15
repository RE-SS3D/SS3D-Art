@echo off
rem Exports HumanTemporary.blend, next to this file, into the SS3D Unity project: Human.fbx, the outfit files
rem and the Unity import that checks and rebuilds what is made from them. Save the blend in Blender first: the
rem export reads it as saved. It asks for the project's root folder once and remembers it. Arguments go on to the
rem export script, for example --allow-removed. The steps and checks are in
rem <project>\Tools\human\export_human_to_unity.py.
setlocal
set "BLEND=%~dp0HumanTemporary.blend"
set "SAVED=%LOCALAPPDATA%\SS3D\human_export_project.txt"
set "ROOT="
if exist "%SAVED%" set /p ROOT=<"%SAVED%"

:ask
set "ANSWER="
if not defined ROOT goto ask_new
echo SS3D Unity project: %ROOT%
set /p "ANSWER=Press Enter to use it, or paste another project folder: "
goto check
:ask_new
set /p "ANSWER=SS3D Unity project root folder (the one with Assets and Tools in it): "
:check
if defined ANSWER set "ROOT=%ANSWER:"=%"
if not defined ROOT goto ask
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"
set "SCRIPT=%ROOT%\Tools\human\export_human_to_unity.py"
if exist "%SCRIPT%" goto found
echo Not an SS3D project: there is no %SCRIPT%
echo.
set "ROOT="
goto ask

:found
if not exist "%LOCALAPPDATA%\SS3D" mkdir "%LOCALAPPDATA%\SS3D"
>"%SAVED%" echo %ROOT%
set "PY="
python -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>nul && set "PY=python"
if not defined PY py -3 -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>nul && set "PY=py -3"
if defined PY goto run
echo Python 3.9 or newer was not found. Install it from https://www.python.org and run this again.
set "CODE=1"
goto end

:run
echo.
%PY% "%SCRIPT%" --blend "%BLEND%" %*
set "CODE=%ERRORLEVEL%"
echo.
if "%CODE%"=="0" echo Export finished.
if not "%CODE%"=="0" echo Export stopped; see the messages above.

:end
pause
endlocal & exit /b %CODE%
