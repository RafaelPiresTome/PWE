function Encrypt-AESFile {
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
        Write-Host "the key $KeyFilePath does not exist"
        return
    }

    $key = Get-Content -Path $KeyFilePath

    $keyBytes = [System.Text.Encoding]::UTF8.GetBytes($key)

    $fileContent = Get-Content -Path $FilePath -Raw

    $ivBytes = New-Object byte[] 16
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($ivBytes)

    $aes = New-Object System.Security.Cryptography.AesCryptoServiceProvider
    $aes.Key = $keyBytes
    $aes.IV = $ivBytes

    $encryptor = $aes.CreateEncryptor()

    $encryptedBytes = $encryptor.TransformFinalBlock([System.Text.Encoding]::UTF8.GetBytes($fileContent), 0, $fileContent.Length)

    $encryptedData = $ivBytes + $encryptedBytes

    [System.IO.File]::WriteAllBytes($OutputPath, $encryptedData)

    Remove-Item $filePath
}

# Exemple of use

# $filePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\HelloWorld.ps1"
# $outputPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\HelloWorld.sps"
# $keyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes.key"

# Encrypt-AESFile -FilePath $filePath -OutputPath $outputPath -KeyFilePath $keyFilePath