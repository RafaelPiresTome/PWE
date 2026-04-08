function Get-installed {
    $conf = get-config
    $config = get-yaml -Path "$($conf.install)/ppm/pkg/index.yaml"
    return $config.list | foreach {[PSCustomObject]$_}
}
