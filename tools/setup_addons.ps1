# docs/project/addons.txt に載っているアドオンだけを取得する入口。
# clone 後、プロジェクトを開く前に1回実行すること。何度実行してもよい。
$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..")

$list = "docs/project/addons.txt"
if (-not (Test-Path $list)) {
    Write-Host "$list がありません。アドオンなしとして続けます。"
    exit 0
}

foreach ($line in Get-Content $list) {
    $name = $line.Trim()
    if ($name -eq "" -or $name.StartsWith("#")) { continue }
    $script = "tools/addons/$name.ps1"
    if (-not (Test-Path $script)) {
        throw "取得定義が見つかりません: $script"
    }
    Write-Host "== $name =="
    & $script
}

Write-Host "アドオンの準備が終わりました。"
