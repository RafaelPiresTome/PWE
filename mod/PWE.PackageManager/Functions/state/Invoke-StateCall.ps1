Function Invoke-StateCall{
	param(
		[Parameter(Mandatory=$True)]
		[String]$host,
		[Parameter(Mandatory=$True)]
		[String]$command,
		[Parameter(Mandatory=$True)]
		[String]$name,
		[String]$data,
		[String]$repo
	)
	
	$sshg_list = (pwe sshg.list).Name
	$registered = pwe ssh.registered
	
	if($sshg_list.contains("$host")){
		$script = "ppm state.$command @{name=`"$name`"; data=`"$data`"; repo=`"$repo`"}"
		pwe sshg.call @{
			name="$host"
			ScriptBlock=[ScriptBlock]::Create("$script")
		}
	}elseif($registered.contains("$host")){
		$script = "ppm state.$command @{name=`"$name`"; data=`"$data`"; repo=`"$repo`"}"
		pwe ssh.call @{
			hostname="$host"
			ScriptBlock=[ScriptBlock]::Create(". `"`$PSHOME/profile.ps1`"; Import-Module `"PWE.PackageManager`"; $script")
		}
	}else{
		write-output "no group or hostname found"
	}
	
}