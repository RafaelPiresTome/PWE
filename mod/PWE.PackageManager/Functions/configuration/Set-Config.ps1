function Set-Config {
    param([PSObject]$yaml)
    $ConfigFilePath = (resolve-path "$($env:PWEInstallPath)/conf/ppm.yaml").Path
    set-yaml -yaml $yaml -Path $ConfigFilePath
}
