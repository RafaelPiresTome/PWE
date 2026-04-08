function Encrypt-AESProject {
    param (
        [string]$SourcePath,
        [string]$DestinationPath,
        [string]$KeyFilePath
    )

    if (-not (Test-Path $SourcePath -PathType Container)) {
        Write-Host "Directory $SourcePath does not exist."
        return
    }

    if (-not (Test-Path $DestinationPath -PathType Container)) {
        New-Item -ItemType Directory -Path $DestinationPath | Out-Null
    }

    Get-ChildItem -Path $SourcePath -Recurse | ForEach-Object {
        $destinationFile = Join-Path $DestinationPath $_.FullName.Substring($SourcePath.Length + 1)
        Copy-Item -Path $_.FullName -Destination $destinationFile -Force
    }

    Get-ChildItem -Path $DestinationPath -Recurse -Include *.ps1 | ForEach-Object {
        $encryptedFilePath = $_.FullName -replace '\.ps1$', '.sps'
        Encrypt-AESFile -FilePath $_.FullName -OutputPath $encryptedFilePath -KeyFilePath $KeyFilePath
        Remove-Item -Path $_.FullName -Force
    }
}

# Exemple of use

# $sourcePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias"
# $destinationPath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias"
# $keyFilePath = "D:\VSCode_Work\PWES\3dx-pws\PWEServer\proj\Phidias\pwes.key"

# Encrypt-AESProject -SourcePath $sourcePath -DestinationPath $destinationPath -KeyFilePath $keyFilePath
