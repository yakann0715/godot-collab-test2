# エンジンパックを展開する（最初の1回だけ）。
# 使い方: .\tools\expand_engine.ps1 <エンジン> [アドオン...]
# 例:     .\tools\expand_engine.ps1 godot dialogic
#         .\tools\expand_engine.ps1 renpy
# 人間でも AI でも同じ手順で展開できるようにするためのもの。
$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..")

if ($args.Count -lt 1) {
    Write-Host "使い方: .\tools\expand_engine.ps1 <エンジン> [アドオン...]"
    if (Test-Path "engines") {
        Write-Host "選べるエンジン:"
        Get-ChildItem "engines" -Directory | ForEach-Object { Write-Host "  $($_.Name)" }
    } else {
        Write-Host "engines/ がありません。展開済みです。"
    }
    exit 1
}

$Engine = $args[0]
$Addons = @($args | Select-Object -Skip 1)
$Pack = "engines/$Engine"

if (-not (Test-Path $Pack)) {
    throw "エンジンが見つかりません: $Engine"
}
foreach ($addon in $Addons) {
    if (-not (Test-Path "$Pack/addons/$addon.ps1")) {
        throw "アドオンの取得定義が見つかりません: $Engine / $addon"
    }
}

$Version = (Get-Content "$Pack/VERSION" -Raw).Trim()
Write-Host "$Engine $Version を展開します。"

Copy-Item -Recurse -Force "$Pack/initial/*" "."
Copy-Item -Recurse -Force "$Pack/sync/*" "."
# ドットファイル (.gitignore / .github) も確実にコピーする
Get-ChildItem -Force "$Pack/initial" | Copy-Item -Recurse -Force -Destination "."
Get-ChildItem -Force "$Pack/sync" | Copy-Item -Recurse -Force -Destination "."

New-Item -ItemType Directory -Path "docs/template/engines/$Engine" -Force | Out-Null
Copy-Item -Force "$Pack/*.md" "docs/template/engines/$Engine/"

if (Test-Path "$Pack/addons") {
    New-Item -ItemType Directory -Path "tools/addons" -Force | Out-Null
    Copy-Item -Recurse -Force "$Pack/addons/*" "tools/addons/"
}

if (Test-Path "docs/project/PROJECT.md") {
    $text = Get-Content "docs/project/PROJECT.md" -Raw
    $text = $text -replace "(?m)^- エンジン:.*$", "- エンジン: $Engine"
    $text = $text -replace "(?m)^- エンジンバージョン:.*$", "- エンジンバージョン: $Version"
    Set-Content -Path "docs/project/PROJECT.md" -Value $text -NoNewline
}

if (-not (Test-Path "docs/project/addons.txt")) {
    New-Item -ItemType File -Path "docs/project/addons.txt" | Out-Null
}
$existing = Get-Content "docs/project/addons.txt"
foreach ($addon in $Addons) {
    if ($existing -notcontains $addon) {
        Add-Content -Path "docs/project/addons.txt" -Value $addon
    }
}

if (($Engine -eq "godot") -and ($Addons -contains "dialogic") -and (Test-Path "project.godot")) {
    $text = Get-Content "project.godot" -Raw
    if ($text -notmatch "Dialogic=") {
        $snippet = @'

[autoload]

Dialogic="*uid://ds2q0uclmolvu"

[dialogic]

directories/dch_directory={}
directories/dtl_directory={}
layout/style_directory={}

[editor_plugins]

enabled=PackedStringArray("res://addons/dialogic/plugin.cfg")

[input]

dialogic_default_action={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194309,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventMouseButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":true,"double_click":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":32,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":16,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":88,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)
, Object(InputEventJoypadButton,"resource_local_to_scene":false,"resource_name":"","device":0,"button_index":0,"pressure":0.0,"pressed":false,"script":null)
]
}
'@
        Add-Content -Path "project.godot" -Value $snippet
        Write-Host "project.godot に Dialogic の設定を足しました。"
    }
}

Remove-Item -Recurse -Force "engines"

Write-Host "展開が終わりました。"
Write-Host "次にやること:"
Write-Host "  1. .\tools\setup_addons.ps1 でアドオンを取得する"
Write-Host "  2. docs/project/PROJECT.md と ROLES.md を埋める"
Write-Host "  3. プロジェクトが開けることを確認して、ブランチと PR を出す"
