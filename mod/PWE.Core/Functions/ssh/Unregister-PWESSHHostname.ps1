function Unregister-PWESSHHostname{
	param(
		[Parameter(Mandatory=$True)]
		[String]$HostName
	)
	
	$yaml = get-yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"	
	
	if($yaml.hosts.contains($Hostname)){
		$yaml.hosts = [System.Collections.ArrayList]$yaml.hosts
		$todelete = ""
		foreach($h in $yaml.hosts){
			if($h -eq $HostName){
				$todelete = "$h"
			}
		}
		
		if($todelete -ne ""){$yaml.hosts.Remove($todelete)}
		
		set-yaml -yaml $yaml -path "$($pwe.env.storepath)/pwe/ssh/index.yaml"
	}
	else{
		write-output "Hostname $Hostname is not registered !"
	}
}

Export-ModuleMember -Function Unregister-PWESSHHostname