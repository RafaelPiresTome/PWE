function Remove-PWESSHSession{
	param([Parameter(Mandatory=$True)]
		[String[]]$SID
	)
	# remove SSH Session
	foreach($elem in $SID){
		$myssh = $pwe.ssh | where-object {$_.SID -eq "$elem"}
		$pwe.ssh.remove($myssh)
		Remove-PSSession -Name "$elem"
	}
}

Export-ModuleMember -Function Remove-PWESSHSession