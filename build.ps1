$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$env:Path="$env:LOCALAPPDATA\Programs\Blood\bin;$env:Path"
if (!$env:BLOOD_CACHE_DIR) { $env:BLOOD_CACHE_DIR="$env:TEMP\esk-blood-cache" }
function Confirm-Step { if ($LASTEXITCODE) {throw "Exit $LASTEXITCODE"} }
New-Item -ItemType Directory -Force out | Out-Null
blood pkg fetch
Confirm-Step
blood check
Confirm-Step
$pkgRoot = if ($env:BLOOD_PKG_CACHE) { $env:BLOOD_PKG_CACHE } else { Join-Path $env:BLOOD_CACHE_DIR 'v1/pkgs' }
$hash = [regex]::Match((Get-Content package.lock -Raw),'(?s)name: "ui".*?hash: "blake3:([a-f0-9]{64})"').Groups[1].Value
if (!$hash) { throw 'UI package missing from package.lock' }
$ui = Join-Path $pkgRoot $hash
if (!(Test-Path "$ui/win/shell_win.c")) { throw "Blood UI not found under $ui" }
$ir = "out/ir-$([guid]::NewGuid()).ll"
blood build --emit ir -o $ir
Confirm-Step
windres -c 65001 window.rc -o out/window.o
Confirm-Step
$native = @('win/shell_win.c','win/text_win.c','win/d3d12_win.c','win/uia_win.c','linux/wayland_stubs.c') | ForEach-Object {Join-Path $ui $_}
$objects = foreach ($source in $native) {
    $object = Join-Path out ([IO.Path]::GetFileNameWithoutExtension($source)+'.o')
    clang -std=c23 -D_WIN32_WINNT=0x0A00 -DWINVER=0x0A00 -DWIN32_LEAN_AND_MEAN -DNOMINMAX -DUNICODE -D_UNICODE -DCOBJMACROS "-I$ui" "-I$ui/win" "-I$ui/mac" -O1 -c $source -o $object
    Confirm-Step
    $object
}
clang -Wno-override-module out/window.o -mwindows (Get-ChildItem "$ir/*.ll").FullName $objects -lcomctl32 -ld3d12 -ldxgi -ldwrite -ldcomp -ldwmapi -limm32 -lole32 -loleaut32 -ldxguid -luser32 -lgdi32 -lsynchronization -lbcrypt -lws2_32 -lcomdlg32 -lshell32 -ladvapi32 '-Wl,--export-all-symbols' -o out/Eskdesher.exe
Confirm-Step
