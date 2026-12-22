$ErrorActionPreference = 'Stop'
[Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false, $true)
try {
    Add-Type -AssemblyName System.Security
    $request = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $scope = [System.Security.Cryptography.DataProtectionScope]::CurrentUser
    $utf8 = New-Object System.Text.UTF8Encoding($false, $true)
    if ($request.action -eq 'protect') {
        $plain = $utf8.GetBytes([string]$request.fixture)
        $blob = [System.Security.Cryptography.ProtectedData]::Protect($plain, $null, $scope)
        [System.IO.File]::WriteAllBytes([string]$request.path, $blob)
        [Console]::Out.WriteLine('{"protected":true}')
    } elseif ($request.action -eq 'verify') {
        $blob = [System.IO.File]::ReadAllBytes([string]$request.path)
        $plain = [System.Security.Cryptography.ProtectedData]::Unprotect($blob, $null, $scope)
        $matches = $utf8.GetString($plain) -ceq [string]$request.fixture
        if ($matches) {
            [Console]::Out.WriteLine('{"matches":true}')
        } else {
            [Console]::Out.WriteLine('{"matches":false}')
        }
    } else {
        throw 'Unknown action'
    }
    exit 0
} catch {
    # Özgün exception/istek/secret loglanmaz; sınırlı hata kodu dışarı taşınır.
    [Console]::Error.WriteLine('PROTECTION_FAILED')
    exit 20
} finally {
    if ($null -ne $plain) { [Array]::Clear($plain, 0, $plain.Length) }
}
