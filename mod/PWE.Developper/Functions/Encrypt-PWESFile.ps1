function Encrypt-PWESFile {
    param (
        [string]$FilePath,
        [string]$OutputPath,
        [string]$KeyFilePath
    )

    try {
        # Use OpenSSL to encrypt content
        $result = openssl pkeyutl -encrypt -pubin -inkey $KeyFilePath -in $FilePath -out $OutputPath
    }
    catch {
        Write-Host "Error during encryption : $_"
    }

    Remove-Item $filePath
}

# Exemple of use

# $filePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes.key"
# $outputPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes"
# $keyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\lic\pwes.public.key"

# Encrypt-PWESFile -FilePath $filePath -OutputPath $outputPath -KeyFilePath $keyFilePath