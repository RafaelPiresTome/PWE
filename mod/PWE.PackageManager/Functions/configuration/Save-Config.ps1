function Save-Config {
    copy-item -path "$($env:PWEInstallPath)/conf/ppm.yaml" -Destination "$($env:PWEInstallPath)/conf/ppm.yaml.save" -Force
}
