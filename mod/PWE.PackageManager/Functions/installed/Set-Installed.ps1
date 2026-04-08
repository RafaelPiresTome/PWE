function Set-installed {
	param([PSObject[]]$yaml)
    	$conf = get-config
	$h = @{}
	$h.list = $yaml
	set-yaml -yaml $h -Path "$($conf.install)/ppm/pkg/index.yaml"
}
