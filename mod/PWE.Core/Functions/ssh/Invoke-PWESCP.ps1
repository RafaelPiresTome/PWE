function Invoke-PWESCP{
	param(
		[Parameter(Mandatory=$True)]
        	[String]$HostName,
		[Parameter(Mandatory=$True)]
        	[String]$Path,
		[Parameter(Mandatory=$True)]
        	[String]$Destination
	)
	
	if(Get-PWESSHHostnameAccess -HostName $HostName){
		scp -r "$($Path)" "$($HostName):$($Destination)"
	}
	
}

Export-ModuleMember -Function Invoke-PWESCP