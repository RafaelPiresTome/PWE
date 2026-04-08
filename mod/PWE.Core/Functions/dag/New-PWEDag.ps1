Function New-PWEDag{
	param(
		[Parameter(Mandatory=$True)]
		[string]$Name
	)
	
	$DagName = $Name
	$yaml = get-yaml -path "$($pwe.env.repopath)/pwe/dag/$($DagName).yaml"
	
	$pwe.dag.$DagName = $yaml.list
	
	# get hostname list conformity
	$hostlist = $pwe.dag.$DagName.HostName | sort-object | get-unique
	$s = $True
	foreach($elem in $hostlist){
		if($yaml.global.hosts.contains("$elem")){
			$s = $s -and $true
		}
		else{
			$s = $s -and $false
			write-host "hostname $elem was not register on the global.hosts section inside the yaml file" -foreground red
		}
	}
	if($s){
		write-host "All Hosts are registered" -foreground green
	
		foreach($h in $hostlist){
			$tasks = $pwe.dag.$DagName | where-object { $_.HostName -eq "$h" }
			
			$host_data = $yaml.global.hosts | where-object { $_ -eq "$h" }
			
			$size = Get-PWEDagHostSize -name "$DagName" -Hostname "$h"
			write-output "size of $h hostname is : $Size"
			
			@{Size=$size; hostname="$h"} | pwe ssh.add
		}
	}
	else{
		write-host "There are hosts not registered, check the previous messages" -foreground red
		write-host "suppressing the DAG ..."
	}
}