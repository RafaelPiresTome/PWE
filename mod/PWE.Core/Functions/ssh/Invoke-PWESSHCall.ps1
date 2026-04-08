function Invoke-PWESSHCall{
	param(
		[Parameter(Mandatory=$True)]
        	[String]$HostName,
		[Parameter(Mandatory=$True)]
        	[ScriptBlock]$ScriptBlock
	)
	
	if(Get-PWESSHHostnameAccess -HostName $HostName){
		$ssh_yaml = get-yaml -path "$($pwe.env.confpath)/ssh.yaml"

		Invoke-Command -Hostname $HostName -ScriptBlock $ScriptBlock -Options $ssh_yaml
	}
	
}

Export-ModuleMember -Function Invoke-PWESSHCall