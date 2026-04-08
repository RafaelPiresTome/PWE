function Invoke-PWESProject
{
    param
    (
        [String]$ScriptPath
    ) 

    $privatekeyPath = $PWESEnv.Env.LicPath + "\pwes.private.key"
    # check if file exists
    if (Test-Path $ScriptPath) 
    {
        # If the file is a .ps1
        if ($ScriptPath -match '\.ps1')
        {
            Start-Process $ScriptPath
        }        
        # If the file is a .sps
        elseif ($ScriptPath -match '\.sps') {
            # Check the path of the private key
            if (Test-Path $privateKeyPath -PathType Leaf) {
                # Read the private key
                $privateKey = Get-Content $privateKeyPath

                # Decrypt the symmetric key          
                $symkeyPath = $PWESEnv.Env.ProjPath + "\Phidias\pwes"
                $symKeyDecryptionOutput = Decrypt-PWESFile -FilePath $symkeyPath -KeyFilePath $privatekeyPath 
                if ($symKeyDecryptionOutput -ne $null) {
                    $symKeyDecrypted = $symKeyDecryptionOutput
                    $symKeyDecrypted | Out-File -FilePath ($PWESEnv.Env.TmpPath + "\pwes.key") -Encoding ([System.Text.Encoding]::UTF8)
                } else {
                    Write-Host "Error : symmetric key is null"
                }
            
                # Decrypt .sps
                $decryptedFilePath = $PWESEnv.Env.ProjPath + "\Phidias\HelloWorld.ps1"
                $symKeyFilePath = $PWESEnv.Env.TmpPath + "\pwes.key"
                $spsDecryptionOutput = Decrypt-AESFile -FilePath $ScriptPath -OutputPath $decryptedFilePath -KeyFilePath $symKeyFilePath

                if ($spsDecryptionOutput -ne $null) {
                    return Invoke-Expression $spsDecryptionOutput
                } else {
                    Write-Host "Error : command execution failed because variable is null"
                }

            } else {
                Write-Error "Private key not found."
            }
        } else {
            Write-Error "Invalid file extension in script path"
        }
    } else {
        Write-Host "Error : file does not exist"
    }
}

# $ScriptPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\HelloWorld.sps"

# $outputTemporaire = Invoke-PWESProject -ScriptPath $ScriptPath

# Supprimer la variable temporaire
# Remove-Variable outputTemporaire
