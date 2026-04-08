function Invoke-PWEProjectList {
	$yaml = get-yaml -path "$($pwe.env.confpath)/projects.yaml"
	$result = @($yaml | foreach { [PSCustomObject]$_ })
	return $result
}

Export-ModuleMember -Function Invoke-PWEProjectList