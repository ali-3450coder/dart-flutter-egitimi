$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$programFiles = [Environment]::GetFolderPath('ProgramFilesX86')
$vswhere = Join-Path $programFiles 'Microsoft Visual Studio/Installer/vswhere.exe'
$inventory = [ordered]@{
    vswhere = 'missing_standard_location'
    native_desktop = $null
    msvc_x64_x86 = $null
    cmake = $null
    sdk_root = $null
    sdk_x64_candidates = @()
}
if (Test-Path -LiteralPath $vswhere -PathType Leaf) {
    $inventory.vswhere = 'queried'
    $components = [ordered]@{
        native_desktop = 'Microsoft.VisualStudio.Workload.NativeDesktop'
        msvc_x64_x86 = 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64'
        cmake = 'Microsoft.VisualStudio.Component.VC.CMake.Project'
    }
    foreach ($entry in $components.GetEnumerator()) {
        $paths = & $vswhere -products '*' -requires $entry.Value -property installationPath -utf8
        if ($LASTEXITCODE -ne 0) { throw "vswhere exit=$LASTEXITCODE" }
        $inventory[$entry.Key] = @($paths | Where-Object { $_ })
    }
}
$registered = Get-ItemPropertyValue -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots' -Name KitsRoot10 -ErrorAction SilentlyContinue
$sdkRoot = if ($registered) { $registered } else { Join-Path $programFiles 'Windows Kits/10' }
if (Test-Path -LiteralPath $sdkRoot -PathType Container) {
    $inventory.sdk_root = $sdkRoot
    $includeRoot = Join-Path $sdkRoot 'Include'
    if (Test-Path -LiteralPath $includeRoot -PathType Container) {
        $inventory.sdk_x64_candidates = @(Get-ChildItem -LiteralPath $includeRoot -Directory | Where-Object {
            $version = $_.Name
            (Test-Path -LiteralPath (Join-Path $_.FullName 'um/Windows.h') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $_.FullName 'ucrt/stdio.h') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $sdkRoot "Lib/$version/um/x64/kernel32.lib") -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $sdkRoot "Lib/$version/ucrt/x64/ucrt.lib") -PathType Leaf)
        } | Select-Object -ExpandProperty Name)
    }
}
[pscustomobject]$inventory | ConvertTo-Json -Depth 4
