$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$env:Path="$env:LOCALAPPDATA\Programs\Blood\bin;$env:Path"
$env:BLOOD_CACHE_DIR="$env:TEMP\esk-blood-cache"
function Confirm-Step { if ($LASTEXITCODE) {throw "Exit $LASTEXITCODE"} }
New-Item -ItemType Directory -Force out | Out-Null
blood pkg fetch
Confirm-Step
blood check
Confirm-Step
blood build --emit ir -o out/ir.ll
Confirm-Step
windres -c 65001 window.rc -o out/window.o
Confirm-Step
clang -Wno-override-module out/window.o -mwindows (Get-ChildItem out/ir.ll/*.ll).FullName -ldwmapi -o out/Eskdesher.exe -lsynchronization -lbcrypt -lws2_32 -lcomdlg32 -lshell32 -lgdi32 -ladvapi32 '-Wl,--export-all-symbols'
Confirm-Step
