Get-Location
Get-ChildItem -LiteralPath '.' -Name
Set-Location -LiteralPath '.\notlar'
Get-Location
Get-Content -LiteralPath '.\hedef.txt'
Set-Location -LiteralPath '..'
Get-Content -LiteralPath '.\notlar\hedef.txt'
Get-Content -LiteralPath '.\iki kelime\bilgi.txt'
