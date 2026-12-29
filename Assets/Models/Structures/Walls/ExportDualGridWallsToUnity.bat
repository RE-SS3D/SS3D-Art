@echo off
rem Exports DualGridWalls.blend, next to this file, into the SS3D Unity project as
rem Assets\Art\Models\Structures\Walls\DualGridWalls.fbx: every piece in the blend's 'Dual Grid Quarters' collection
rem (quarters, panes, panels, the glass panel's floor and the grille tiles), through
rem <project>\Tools\export_dual_grid_walls.py. Save the blend in Blender first: the export reads it as saved and never
rem changes it. It asks for the project's root folder once and remembers it. Then, in Unity, run
rem SS3D > Construction > Run Content Prefab Recipes so the wall kits pick up the new meshes.
setlocal
set "BLEND=%~dp0DualGridWalls.blend"
set "SAVED=%LOCALAPPDATA%\SS3D\dual_grid_export_project.txt"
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
set "SCRIPT=%ROOT%\Tools\export_dual_grid_walls.py"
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
set "LOG=%TEMP%\dual_grid_walls_export.log"
echo.
echo Exporting %BLEND%
echo   with %BLENDER% (the blend as last saved)
"%BLENDER%" -b "%BLEND%" --factory-startup --python-exit-code 1 --python "%SCRIPT%" >"%LOG%" 2>&1
set "CODE=%ERRORLEVEL%"
echo.
if not "%CODE%"=="0" goto failed
findstr /c:"EXPORTED" "%LOG%"
echo Export finished. In Unity, run SS3D ^> Construction ^> Run Content Prefab Recipes.
goto end

:failed
echo Export stopped. Blender's output (also in %LOG%):
type "%LOG%"

:end
pause
endlocal & exit /b %CODE%
