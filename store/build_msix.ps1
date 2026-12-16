# 打包 Microsoft Store 用的 MSIX
#
# 用法（在 tdmc_app 目录下）：
#   powershell -ExecutionPolicy Bypass -File store\build_msix.ps1
#
# 它会：
#   1. 把项目复制到 C:\TDMC\build-msix（ASCII 路径，避免中文路径下 Flutter 构建失败）
#   2. flutter pub get && flutter build windows --release
#   3. flutter pub run msix:create（读取 pubspec.yaml 的 msix_config）
#   4. 把 build\windows\x64\runner\Release\tdmc_app.msix 复制到当前项目 dist\
#
# 提交商店前，先把 pubspec.yaml 的 msix_config 里的
# identity_name / publisher / publisher_display_name 换成 Partner Center 给的值。

param(
  [string]$WorkDir = "C:\TDMC\build-msix",
  [string]$Flutter = "flutter"
)

$ErrorActionPreference = "Stop"
$proj = Split-Path -Parent $PSScriptRoot

Write-Host "项目: $proj"
Write-Host "构建目录: $WorkDir"

# 1. 复制到 ASCII 路径
if (Test-Path $WorkDir) { Remove-Item -Recurse -Force $WorkDir }
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
robocopy $proj $WorkDir /E /XD build .dart_tool .git dist .idea /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy 失败: $LASTEXITCODE" }

Set-Location $WorkDir
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"

# 2. 构建 Windows release
& $Flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get 失败" }
& $Flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build windows 失败" }

# 3. 打 MSIX（config 中 build_windows=false，直接用上面刚构建的产物）
& $Flutter pub run msix:create
if ($LASTEXITCODE -ne 0) { throw "msix:create 失败" }

# 4. 复制产物到项目 dist
$msix = Join-Path $WorkDir "build\windows\x64\runner\Release\tdmc_app.msix"
if (-not (Test-Path $msix)) { throw "找不到 $msix" }
$dist = Join-Path $proj "dist"
New-Item -ItemType Directory -Force -Path $dist | Out-Null
Copy-Item $msix (Join-Path $dist "tdmc_app-store.msix") -Force
Write-Host ("完成: " + (Join-Path $dist "tdmc_app-store.msix"))
Write-Host "别忘了确认 pubspec.yaml 里的 identity 和 publisher 已经是 Partner Center 的值。"
