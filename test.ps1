$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$dir = New-Item -ItemType Directory -Path "out/test-$([guid]::NewGuid())"
$src = "$dir/Пример.docx"
$first = "$dir/Результат.docx"
$second = "$dir/Повтор.docx"
function Invoke-Conversion($from,$to,$expected) {
    $p = Start-Process "$PWD/out/Eskdesher.exe" -ArgumentList ('"{0}" "{1}"' -f $from,$to) -WindowStyle Hidden -Wait -PassThru
    if ($p.ExitCode -ne $expected) { throw "Expected $expected, got $($p.ExitCode)" }
}
function Read-Part($file,$name) {
    $zip = [IO.Compression.ZipFile]::OpenRead($file)
    try {
        $stream = [IO.StreamReader]::new($zip.GetEntry($name).Open())
        try { $stream.ReadToEnd() } finally { $stream.Dispose() }
    } finally { $zip.Dispose() }
}
$zip = [IO.Compression.ZipFile]::Open($src,'Create')
try {
    foreach ($k in 'doc','styles','media') {
        $name = @{doc='document.xml';styles='styles.xml';media='media/fixture.bin'}[$k]
        $source = if ($k -eq 'media') {'tests/doc.xml'} else {"tests/$k.xml"}
        $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,"$PWD/$source","word/$name")
    }
} finally { $zip.Dispose() }
$hash = (Get-FileHash $src).Hash
Invoke-Conversion $src $first 0
Invoke-Conversion $first $second 0
Invoke-Conversion $src $first 3
Invoke-Conversion "$PWD/tests/doc.xml" "$dir/invalid.docx" 2
if ((Get-FileHash $src).Hash -ne $hash) { throw 'Input changed' }
foreach ($name in 'word/document.xml','word/styles.xml','word/media/fixture.bin') {
    $part = Read-Part $first $name
    if ($name -like '*bin') {
        if ($part -cne (Read-Part $src $name)) {throw 'Media changed'}
        continue
    }
    [xml]$xml = $part
    if (!$part.Contains('Times New Roman') -or $part.Contains('&#13;')) {throw $name}
    if ($name -like '*document.xml') {
        foreach ($text in 'ВВЕДЕНИЕ','1.1 Общая характеристика','Рисунок 1 - Схема подключения','Рисунок 1 показывает результат измерения.','Таблица 1 - Параметры цепи','Таблица 2 - Название таблицы') {
            if ($text -cnotin $xml.GetElementsByTagName('w:t').InnerText) {throw $text}
        }
        foreach ($s in 'w:left="1134"','w:right="850"','w:firstLine="850"','w:val="28"','&amp; спецсимволов &lt;1&gt;') {
            if (!$part.Contains($s)) {throw $s}
        }
        if ($part.Contains('Таблица 3') -or $part.Contains('w:hanging=')) {throw 'Layout table or indent'}
    }
    if ($part -cne (Read-Part $second $name)) {throw "Second pass differs in $name"}
}
Write-Output "PASS $dir"
$mix = "$dir/mixed.docx"
$zip = [IO.Compression.ZipFile]::Open($mix,'Create')
try {
    $stream = [IO.StreamWriter]::new($zip.CreateEntry('word/document.xml').Open())
    $stream.Write('<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:pPr><w:pStyle w:val="BodyText"/><w:sectPr><w:pgSz w:orient="landscape"/></w:sectPr></w:pPr><w:r><w:t>Начало</w:t></w:r><w:r><w:drawing/></w:r><w:r><w:t>Конец</w:t></w:r></w:p><w:sectPr/></w:body></w:document>')
    $stream.Dispose()
} finally { $zip.Dispose() }
Invoke-Conversion $mix "$dir/mixed-out.docx" 0
[xml]$mixed = Read-Part "$dir/mixed-out.docx" 'word/document.xml'
if (($mixed.GetElementsByTagName('w:t').InnerText -join '/') -cne 'Начало/Рисунок 1 - Подпись рисунка/Конец') {throw 'Mixed paragraph'}
if ($mixed.GetElementsByTagName('w:pStyle').Count -ne 2 -or $mixed.GetElementsByTagName('w:sectPr').Count -ne 2) {throw 'Sections or styles'}
if (!$mixed.OuterXml.Contains('w:w="16838"')) {throw 'Landscape'}
Write-Output 'Mixed paragraph PASS'
