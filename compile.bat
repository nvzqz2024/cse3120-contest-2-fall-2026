@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not exist build mkdir build
for %%F in (main engine storage display splash) do (
    ml /nologo /c /coff /Fo"build\%%F.obj" "%%F.asm" || goto failed
)
link /nologo /machine:x86 /subsystem:console /out:TerminalTombPlus.exe build\main.obj build\engine.obj build\storage.obj build\display.obj build\splash.obj kernel32.lib || goto failed
echo Built TerminalTombPlus.exe
popd
exit /b 0
:failed
echo Build failed.
popd
exit /b 1
