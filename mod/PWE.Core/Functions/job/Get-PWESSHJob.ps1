function Get-PWESSHJob{
	param(
		[Parameter(Mandatory=$True)]
        [String]$JID
	)
	
	$job = Get-Job -name $JID -erroraction silentlycontinue
	$result = Get-Job -name $JID -erroraction silentlycontinue | receive-job -keep
	
	return [PSCustomObject]@{job = $job; result = $result}
}

Export-ModuleMember -Function Get-PWESSHJob