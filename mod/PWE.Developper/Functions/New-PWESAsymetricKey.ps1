function New-PWESAsymmetricKey {
    param (
        [string]$privateKeyPath,
        [string]$publicKeyPath
    )

    try {
        # Generation of the RSA private key with OpenSSL
        .$openssl genpkey -algorithm RSA -outform PEM -out $privateKeyPath

        # Extracting the public key from the private key
        .$openssl rsa -in $privateKeyPath -pubout -out $publicKeyPath
    } 
    catch {
        Write-Host "Error generating keys : $_"
    }
}

# Exemple of use

# New-PWESAsymmetricKey -privateKeyPath "D:\VSCode_Work\PWES\3dx-pws\PWEServer\lic\pwes.private.key" -PublicKeyPath "D:\VSCode_Work\PWES\3dx-pws\PWEServer\lic\pwes.public.key"
