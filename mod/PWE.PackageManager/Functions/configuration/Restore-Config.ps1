function Restore-Config {
    copy-item -path "$($env:PWEInstallPath)/conf/ppm.yaml.save" -Destination "$($env:PWEInstallPath)/conf/ppm.yaml" -Force
}
