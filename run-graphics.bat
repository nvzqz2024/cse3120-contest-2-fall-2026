@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not defined RAYLIB set "RAYLIB=%USERPROFILE%\vcpkg\installed\x86-windows"
if not exist "%RAYLIB%\include\raylib.h" (
    echo Set RAYLIB to the x86-windows folder used by your working demo.
    goto failed
)
if not exist build mkdir build
for %%F in (engine storage ray_input) do (
    ml /nologo /c /coff /Fo"build\%%F.obj" "%%F.asm" || goto failed
)
cl /nologo /W4 /std:c11 /MD /I"%RAYLIB%\include" /Fo"build\graphics.obj" /Fe"TerminalTombGraphics.exe" graphics.c build\engine.obj build\storage.obj build\ray_input.obj /link /MACHINE:X86 /LIBPATH:"%RAYLIB%\lib" raylib.lib kernel32.lib || goto failed
set "PATH=%RAYLIB%\bin;%PATH%"
TerminalTombGraphics.exe
set "gameResult=%ERRORLEVEL%"
popd
exit /b %gameResult%
:failed
popd
exit /b 1
