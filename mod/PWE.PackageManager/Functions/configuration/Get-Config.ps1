function Get-Config {
    $ConfigFilePath = (resolve-path "$($env:PWEInstallPath)/conf/ppm.yaml").Path
    $config = get-yaml -Path "$ConfigFilePath"
    return $config
}
