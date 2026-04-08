function Invoke-PWESSHCommand{
	param(
		[Parameter(Mandatory=$True)]
        [String]$SID,
		[Parameter(Mandatory=$True)]
        [ScriptBlock]$ScriptBlock
	)
	
	$myssh = $pwe.ssh | where-object {$_.SID -eq $SID}
	
	Invoke-Command -Session $myssh.Session -ScriptBlock $ScriptBlock
	
}

Export-ModuleMember -Function Invoke-PWESSHCommand