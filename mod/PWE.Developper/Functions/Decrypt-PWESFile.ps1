function Decrypt-PWESFile {
    param (
        [string]$FilePath,
        [string]$KeyFilePath
    )

    # Check if files exist
    if ((Test-Path $FilePath -PathType Leaf) -and (Test-Path $KeyFilePath -PathType Leaf)) {
        # Set output path for decrypt file
        $outputPath = $FilePath + ".decrypted"

        try {
            # Use OpenSSL to decrypt content
            .$openssl pkeyutl -decrypt -inkey $KeyFilePath -in $FilePath -out $outputPath

            # Read decrypted content
            $decryptedContent = Get-Content $outputPath

            return $decryptedContent
        }
        catch {
            Write-Host "Error during decryption : $_"
            return $null
        }
        finally {
            # Delete decrypted temporary file
            Remove-Item $outputPath -ErrorAction SilentlyContinue
        }
    } else {
        Write-Error "The specified file or the specified key does not exist"
        return $null
    }
}

# Exemple of use

# $filePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes"
# $outputPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\tmp\pwes.key"
# $privateKeyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\lic\pwes.private.key"

# Decrypt-PWESFile -FilePath $filePath -KeyFilePath $privateKeyFilePath
