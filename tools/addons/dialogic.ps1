# Dialogic 2.0 Alpha 20 を固定バージョンで addons/dialogic に入れる取得定義。
# 本体はリポジトリに入れない。バージョンを上げるときは URL と SHA256 と
# docs/template/engines/godot/DIALOGIC.md を一緒に直すこと。
$ErrorActionPreference = "Stop"

$Version = "2.0-alpha-20"
$Url = "https://github.com/dialogic-godot/dialogic/archive/refs/tags/$Version.zip"
$Sha256 = "299b86cb993f0520076fc32f3cad1d6ff7c1103349c2232169843651cba66ac2"
$Dest = "addons/dialogic"
$Marker = "$Dest/.collab-version"

Set-Location (Join-Path $PSScriptRoot "../..")

if ((Test-Path $Marker) -and ((Get-Content $Marker -Raw).Trim() -eq $Version)) {
    Write-Host "Dialogic $Version は取得済みです。"
    exit 0
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "Dialogic $Version を取得します..."
    $zip = Join-Path $tmp "dialogic.zip"
    Invoke-WebRequest -Uri $Url -OutFile $zip

    $actual = (Get-FileHash -Path $zip -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $Sha256) {
        throw "チェックサムが一致しません。取得を中止します。"
    }

    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp "x")
    $src = Get-ChildItem -Path (Join-Path $tmp "x") -Recurse -Directory |
        Where-Object { $_.FullName -match "addons[\\/]dialogic$" } |
        Select-Object -First 1
    if (-not $src) {
        throw "zip の中に addons/dialogic が見つかりませんでした。"
    }

    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    New-Item -ItemType Directory -Path "addons" -Force | Out-Null
    Copy-Item -Recurse $src.FullName $Dest
    Set-Content -Path $Marker -Value $Version -NoNewline
    Write-Host "addons/dialogic に配置しました（$Version）。"
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
