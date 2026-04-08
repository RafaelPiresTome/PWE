function Decrypt-AESFile {
    param(
        [string]$FilePath,
        [string]$OutputPath,
        [string]$KeyFilePath
    )

    if (-not (Test-Path $FilePath)) {
        Write-Host "The file $FilePath does not exist."
        return
    }

    if (-not (Test-Path $KeyFilePath)) {
        Write-Host "The key $KeyFilePath does not exist."
        return
    }

    try {
        $key = Get-Content -Path $KeyFilePath
        $keyBytes = [System.Text.Encoding]::UTF8.GetBytes($key)

        $encryptedData = [System.IO.File]::ReadAllBytes($FilePath)

        $ivBytes = $encryptedData[0..15]
        $encryptedBytes = $encryptedData[16..($encryptedData.Length - 1)]

        $aes = New-Object System.Security.Cryptography.AesCryptoServiceProvider
        $aes.Key = $keyBytes
        $aes.IV = $ivBytes

        $decryptor = $aes.CreateDecryptor()

        $decryptedBytes = $decryptor.TransformFinalBlock($encryptedBytes, 0, $encryptedBytes.Length)

        $decryptedText = [System.Text.Encoding]::UTF8.GetString($decryptedBytes)

        [System.IO.File]::WriteAllText($OutputPath, $decryptedText)
    }
    catch {
        Write-Host "An error occurred during decryption : $_"
    }

    return $decryptedText 
}

# Exemple of use

# $filePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\HelloWorld.sps"
# $outputPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\HelloWorld.ps1"
# $keyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes.key"

# Decrypt-AESFile -FilePath $filePath -OutputPath $outputPath -KeyFilePath $keyFilePath