# Orchestrator v2.5.stable を固定バージョンで addons/orchestrator に入れる取得定義。
# 本体はリポジトリに入れない。Godot 4.7.2 対応系統に固定。
# バージョンを上げるときは URL と SHA256 と
# docs/template/engines/godot/ORCHESTRATOR.md を一緒に直すこと。
$ErrorActionPreference = "Stop"

$Version = "v2.5.stable"
$Url = "https://github.com/CraterCrash/godot-orchestrator/releases/download/$Version/godot-orchestrator-v2.5-stable-plugin.zip"
$Sha256 = "3e4bab7811b89002627495973e1aa0fdf502bb8cec718a2693cce354d203efd7"
$Dest = "addons/orchestrator"
$Marker = "$Dest/.collab-version"

Set-Location (Join-Path $PSScriptRoot "../..")

if ((Test-Path $Marker) -and ((Get-Content $Marker -Raw).Trim() -eq $Version)) {
    Write-Host "Orchestrator $Version は取得済みです。"
    exit 0
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    Write-Host "Orchestrator $Version を取得します..."
    $zip = Join-Path $tmp "orchestrator.zip"
    Invoke-WebRequest -Uri $Url -OutFile $zip

    $actual = (Get-FileHash -Path $zip -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $Sha256) {
        throw "チェックサムが一致しません。取得を中止します。"
    }

    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp "x")
    $src = Get-ChildItem -Path (Join-Path $tmp "x") -Recurse -Directory |
        Where-Object { $_.FullName -match "addons[\\/]orchestrator$" } |
        Select-Object -First 1
    if (-not $src) {
        throw "zip の中に addons/orchestrator が見つかりませんでした。"
    }

    if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
    New-Item -ItemType Directory -Path "addons" -Force | Out-Null
    Copy-Item -Recurse $src.FullName $Dest
    Set-Content -Path $Marker -Value $Version -NoNewline
    Write-Host "addons/orchestrator に配置しました（$Version）。"
    Write-Host "グラフを編集する場合は、Godot のプロジェクト設定 > プラグインで Orchestrator を有効化してください（開く・実行するだけなら不要）。"
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
