function Get-PWESSHRegisteredHostnames{
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	return $yaml.hosts
}

Export-ModuleMember -Function Get-PWESSHRegisteredHostnames