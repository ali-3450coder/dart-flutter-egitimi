$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

function Find-Tool($name) {
    $command = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    $command.Source
}

$programFiles = [Environment]::GetFolderPath('ProgramFilesX86')
$installer = Join-Path $programFiles 'Microsoft Visual Studio/Installer/vswhere.exe'
$sdkInclude = Join-Path $programFiles 'Windows Kits/10/Include'
$instances = @()
$query = 'vswhere_missing'
if (Test-Path -LiteralPath $installer -PathType Leaf) {
    $result = & $installer -all -products '*' -format json -utf8
    if ($LASTEXITCODE -ne 0) { throw "vswhere exit=$LASTEXITCODE" }
    $instances = @(($result -join "`n") | ConvertFrom-Json | Where-Object { $_ })
    $query = 'ok'
}
$sdks = @()
if (Test-Path -LiteralPath $sdkInclude -PathType Container) {
    $sdks = @(Get-ChildItem -LiteralPath $sdkInclude -Directory | Where-Object {
        (Test-Path -LiteralPath (Join-Path $_.FullName 'um/Windows.h')) -and
        (Test-Path -LiteralPath (Join-Path $_.FullName 'ucrt/stdio.h'))
    } | Select-Object -ExpandProperty Name)
}
[pscustomobject]@{
    windows = [Environment]::OSVersion.Version.ToString()
    architecture = [Environment]::GetEnvironmentVariable('PROCESSOR_ARCHITECTURE')
    path_tools = [ordered]@{
        flutter = Find-Tool flutter
        dart = Find-Tool dart
        code = Find-Tool code
        cl = Find-Tool cl
        cmake = Find-Tool cmake
        ninja = Find-Tool ninja
    }
    vswhere = $query
    visual_studio = @($instances | Select-Object displayName, installationVersion, isComplete, isLaunchable)
    sdk_headers = $sdks
} | ConvertTo-Json -Depth 5
