@echo off
rem Exports Airlocks.blend, next to this file, into the SS3D Unity project as
rem Assets\Art\Models\Structures\Doors\SS13Airlocks.fbx: every department door leaf and the hatch cover, hatch wires
rem and weld beads all doors share, through <project>\Tools\export_airlocks.py. Save the blend in Blender first: the
rem export reads it as saved and never changes it. It asks for the project's root folder once and remembers it.
rem Unity finds the meshes by object name, so keep the names. The doors pick up edited meshes when Unity reimports the
rem file; after adding a door, or editing the glass Atmospherics one (it draws a copy), run AirlockSkinSetup.Run in Unity.
rem The shuttle airlock's leaves (AirlockShuttle.L and .R) go to ShuttleAirlock.fbx in the same folder.
setlocal
set "BLEND=%~dp0Airlocks.blend"
set "SAVED=%LOCALAPPDATA%\SS3D\airlocks_export_project.txt"
set "ROOT="
if exist "%SAVED%" set /p ROOT=<"%SAVED%"
if not defined ROOT if exist "%LOCALAPPDATA%\SS3D\human_export_project.txt" set /p ROOT=<"%LOCALAPPDATA%\SS3D\human_export_project.txt"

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
set "SCRIPT=%ROOT%\Tools\export_airlocks.py"
if exist "%SCRIPT%" goto found
echo Not an SS3D project: there is no %SCRIPT%
echo.
set "ROOT="
goto ask

:found
if not exist "%LOCALAPPDATA%\SS3D" mkdir "%LOCALAPPDATA%\SS3D"
>"%SAVED%" echo %ROOT%
rem Blender: BLENDER if it is set, else blender on PATH, else the newest one in Program Files.
if defined BLENDER if exist "%BLENDER%" goto run
set "BLENDER="
for /f "delims=" %%B in ('where blender 2^>nul') do if not defined BLENDER set "BLENDER=%%B"
if defined BLENDER goto run
for /d %%D in ("%ProgramFiles%\Blender Foundation\Blender *") do if exist "%%D\blender.exe" set "BLENDER=%%D\blender.exe"
if defined BLENDER goto run
echo Blender was not found. Install it, or set BLENDER to its blender.exe, and run this again.
set "CODE=1"
goto end

:run
set "LOG=%TEMP%\airlocks_export.log"
echo.
echo Exporting %BLEND%
echo   with %BLENDER% (the blend as last saved)
"%BLENDER%" -b --factory-startup -t 1 --python-exit-code 1 --python "%SCRIPT%" -- "%BLEND%" >"%LOG%" 2>&1
set "CODE=%ERRORLEVEL%"
echo.
if not "%CODE%"=="0" goto failed
findstr /c:"EXPORTED" "%LOG%"
echo Export finished. Go back to Unity and let it reimport SS13Airlocks.fbx and ShuttleAirlock.fbx.
goto end

:failed
echo Export stopped. Blender's output (also in %LOG%):
type "%LOG%"

:end
pause
endlocal & exit /b %CODE%
