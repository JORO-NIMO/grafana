$ErrorActionPreference = 'Stop'

Write-Host 'Safe Spaces Grafana' -ForegroundColor Cyan
Write-Host 'Enter the administrator password for this session.'
$securePassword = Read-Host -AsSecureString 'Administrator password'
$passwordPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)

try {
    $env:ADMIN_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPointer)
    & (Join-Path $PSScriptRoot 'grafana.exe')
}
finally {
    if ($passwordPointer -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPointer)
    }
    Remove-Item Env:ADMIN_PASSWORD -ErrorAction SilentlyContinue
}
