$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$env:Path="$env:LOCALAPPDATA\Programs\Blood\bin;$env:Path"
$env:BLOOD_CACHE_DIR="$env:TEMP\esk-blood-cache"
function Confirm-Step { if ($LASTEXITCODE) {throw "Exit $LASTEXITCODE"} }
if (!(Test-Path deps/mxml)) {
 git clone --depth 1 -b v3.3.1 https://github.com/michaelrsweet/mxml.git deps/mxml
 Confirm-Step
}
if (!(Test-Path deps/miniz)) {
 git clone --depth 1 -b 3.0.2 https://github.com/richgel999/miniz.git deps/miniz
 Confirm-Step
}
New-Item -ItemType Directory -Force out | Out-Null
if (!(Test-Path out/libs.a)) {
 Set-Content deps/miniz/miniz_export.h '#define MINIZ_EXPORT'
 Push-Location out
 try {
 clang -O2 -c -I../deps/mxml/vcnet (Get-ChildItem ../deps/mxml/mxml-*.c,../deps/miniz/miniz*.c).FullName
 Confirm-Step
 llvm-ar rcs libs.a (Get-ChildItem mxml-*.o,miniz*.o).FullName
 Confirm-Step
 } finally {Pop-Location}
}
blood check
Confirm-Step
blood build --emit ir -o out/ir.ll
Confirm-Step
windres -c 65001 window.rc -o out/window.o
Confirm-Step
clang -Wno-override-module out/window.o -mwindows (Get-ChildItem out/ir.ll/*.ll).FullName out/libs.a -ldwmapi -o out/Eskdesher.exe -lsynchronization -lbcrypt -lws2_32 -lcomdlg32 -lshell32 -lgdi32 -ladvapi32 '-Wl,--export-all-symbols'
Confirm-Step
