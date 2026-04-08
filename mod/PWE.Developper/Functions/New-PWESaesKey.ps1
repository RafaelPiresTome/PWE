function New-AESKey {
    param(
        [int]$KeySize = 256,
        [string]$KeyFilePath = $pwesenv.Env.ProjPath + "\Phidias\pwes.key"
    )

    $keyDirectory = Split-Path $KeyFilePath
    if (-not (Test-Path $keyDirectory)) {
        New-Item -ItemType Directory -Path $keyDirectory -Force
    }

    if ($KeySize -ne 128 -and $KeySize -ne 192 -and $KeySize -ne 256) {
        Write-Host "The key size must be 128,192 or 256 bits"
        return
    }

    $keyBytes = New-Object byte[] ($KeySize / 8)
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($keyBytes)

    $keyHex = [BitConverter]::ToString($keyBytes) -replace '-'

    $keyHex | Set-Content -Path $KeyFilePath

    return $keyHex
}

# Exemple of use

# $key = New-AESKey -KeySize 128