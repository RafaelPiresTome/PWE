function Decrypt-AESProject {
    param (
        [string]$EncryptedSourcePath,
        [string]$DecryptedDestinationPath,
        [string]$KeyFilePath
    )

    if (-not (Test-Path $EncryptedSourcePath -PathType Container)) {
        Write-Host "Encrypted directory $EncryptedSourcePath does not exist"
        return
    }

    if (-not (Test-Path $DecryptedDestinationPath -PathType Container)) {
        New-Item -ItemType Directory -Path $DecryptedDestinationPath | Out-Null
    }

    Get-ChildItem -Path $EncryptedSourcePath -Recurse | ForEach-Object {
        $destinationFile = Join-Path $DecryptedDestinationPath $_.FullName.Substring($EncryptedSourcePath.Length + 1)
        Copy-Item -Path $_.FullName -Destination $destinationFile -Force
    }

    Get-ChildItem -Path $DecryptedDestinationPath -Recurse -Include *.sps | ForEach-Object {
        $decryptedFilePath = $_.FullName -replace '\.sps$', '.ps1'
        Decrypt-AESFile -FilePath $_.FullName -OutputPath $decryptedFilePath -KeyFilePath $KeyFilePath
    }
}

# Exemple of use

# $encryptedSourcePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias"
# $decryptedDestinationPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias"
# $keyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes.key"

# Decrypt-AESProject -EncryptedSourcePath $encryptedSourcePath -DecryptedDestinationPath $decryptedDestinationPath -KeyFilePath $keyFilePath
