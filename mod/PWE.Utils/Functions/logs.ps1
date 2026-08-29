Function Set-PWELogPath {
	param(
	[ValidateScript({Test-Path $_})]
	[Parameter(Mandatory, Position=0, ValueFromPipeline=$true)]
	[String]$Path
	)
	
	$global:PWE_LOG_PATH = (Resolve-Path -path "$Path").Path
}

Function Write-PWELog {
	param(
	[Parameter(Mandatory, Position=0)]
	[String]$Name,
	[Parameter(Mandatory, Position=1)]
	[ValidateSet('DEBUG','INFO','WARN','ERROR','TRACE','FATAL')]
	[String]$Level,
	[Parameter(Position=2, ValueFromPipeline=$true)]
	[String[]]$String,
	[Switch]$PSHost
	)
	
	$date = get-date -format "yyyy-MM-dd|HH:mm:ss"
	
	$msg = "[$date][$level][$String]"
	
	if($PSHost){
		switch($Level){
			'DEBUG' {Write-Host "$msg" -ForegroundColor DarkCyan}
			'INFO' {Write-Host "$msg" -ForegroundColor Green}
			'WARN' {Write-Host "$msg" -ForegroundColor Yellow}
			'ERROR' {Write-Host "$msg" -ForegroundColor Red}
			'TRACE' {Write-Host "$msg" -ForegroundColor Gray}
			'FATAL' {Write-Host "$msg" -ForegroundColor DarkRed}
		}
	}
	
	$msg | out-file "$($global:PWE_LOG_PATH)/$($Name).log" -encoding default -append
	
}

Function Out-PWELog {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position=0)]
        [String]$Name,

        [Parameter(Mandatory, Position=1)]
        [ValidateSet('DEBUG','INFO','WARN','ERROR','TRACE','FATAL')]
        [String]$Level,

        [Parameter(ValueFromPipeline = $true)]
        [PSObject]$InputObject,

        [Switch]$PSHost
    )

    process {
        if ($null -ne $InputObject) {

            # Convert properly to string (handles objects, tables, etc.)
            $lines = $InputObject | Out-String -Stream

            foreach ($line in $lines) {
                if (-not [string]::IsNullOrWhiteSpace($line)) {

                    if ($PSHost) {
                        Write-PWELog -Name $Name -Level $Level -String $line -PSHost
                    }
                    else {
                        Write-PWELog -Name $Name -Level $Level -String $line
                    }

                }
            }
        }
    }
}

Function Get-PWELog {
	param(
	[Parameter(Mandatory, Position=0)]
	[String]$Name
	)
	if(!(test-path "$($global:PWE_LOG_PATH)/$($Name).log")){
		return Write-host "Log file $Name doesn't exist ..."
	}
	return get-content "$($global:PWE_LOG_PATH)/$($Name).log"
}

Function Clear-PWELog {
	param(
	[Parameter(Mandatory, Position=0)]
	[String]$Name
	)
	if(!(test-path "$($global:PWE_LOG_PATH)/$($Name).log")){
		Write-output "Log file $Name doesn't exist ..."
	}else{
		Remove-Item "$($global:PWE_LOG_PATH)/$($Name).log" -Force
		Write-output "Log file $Name deleted successfully !"
	}
}

Function ConvertTo-PWERedactedString {
	<#
	.SYNOPSIS
	Renders a $Parameters object (typically a hashtable) to a loggable string, redacting sensitive keys.

	.DESCRIPTION
	Used to log what pwe/ppm were invoked with without writing secrets (passwords, keys, tokens, ...)
	in clear text to the log files under store/pwe/log.
	#>
	param(
	[PSObject]$InputObject,
	[String[]]$SensitiveKeys = @('password','pwd','secret','key','token','apikey','credential','securestring')
	)

	if($null -eq $InputObject){ return "" }

	if($InputObject -is [System.Collections.IDictionary]){
		$safe = @{}
		foreach($k in $InputObject.Keys){
			if($SensitiveKeys -contains "$k".ToLower()){
				$safe[$k] = '***REDACTED***'
			}
			else{
				$safe[$k] = $InputObject[$k]
			}
		}
		return ($safe | Out-String).Trim()
	}

	return ($InputObject | Out-String).Trim()
}

Function Get-PWELogList {
	return (get-childitem "$($global:PWE_LOG_PATH)" -File | where {$_.Name -notmatch ".zip$"}).Name.replace(".log","")
}

Function Add-PWEHistoryEntry {
	<#
	.SYNOPSIS
	Appends one rerunnable pwe/ppm invocation to the shared command history.

	.DESCRIPTION
	Called at the top of invoke-pwe/invoke-pwepm with the caller's own
	$MyInvocation.Line - the exact text typed at the prompt (e.g.
	'pwe dag.start @{Name="etl"}'). Kept as its own JSON-Lines store
	(store/pwe/log/history.jsonl, alongside pwe.log/ppm.log) rather than
	reusing those logs' own DEBUG line: that line renders $Parameters through
	Out-String's pretty-printed table, which is lossy and not valid
	PowerShell to feed back into Invoke-Expression at rerun time - this
	stores the original literal line instead, so a rerun is exact.
	#>
	param(
		[Parameter(Mandatory, Position=0)]
		[ValidateSet('pwe','ppm')]
		[String]$Alias,
		[Parameter(Mandatory, Position=1)]
		[AllowEmptyString()]
		[String]$Line
	)

	if([string]::IsNullOrWhiteSpace($Line)){ return }

	$entry = @{
		ts    = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
		alias = $Alias
		line  = $Line.Trim()
	}
	($entry | ConvertTo-Json -Compress) | Out-File "$($global:PWE_LOG_PATH)/history.jsonl" -Encoding utf8 -Append
}

Function Get-PWEHistory {
	<#
	.SYNOPSIS
	Returns the shared pwe/ppm command history, most recent first.

	.PARAMETER Last
	Only return the last N entries (default: all).

	.PARAMETER Alias
	Only return entries for 'pwe' or 'ppm' (default: both - the interactive
	console mixes both, so an unfiltered history should too).
	#>
	param(
		[int]$Last,
		# '' (unset) is a valid value here, not just 'pwe'/'ppm' - $Parameters.Alias
		# on a bare `pwe history.list` (no Parameters hashtable at all) binds as
		# an explicit empty string, which ValidateSet('pwe','ppm') alone would
		# reject outright instead of treating as "no filter".
		[ValidateSet('pwe','ppm','')]
		[String]$Alias
	)

	$path = "$($global:PWE_LOG_PATH)/history.jsonl"
	if(-not (Test-Path $path)){ return @() }

	$entries = @(Get-Content $path | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object {
		try { $_ | ConvertFrom-Json } catch { $null }
	} | Where-Object { $null -ne $_ })

	if($Alias){ $entries = @($entries | Where-Object { $_.alias -eq $Alias }) }

	# On disk it's append-only (oldest first) - reversed here so Index 1 is
	# always "the most recent command", the same numbering bash/zsh history
	# and `pwe history.rerun` both expect.
	[array]::Reverse($entries)
	for($i = 0; $i -lt $entries.Count; $i++){
		$entries[$i] | Add-Member -NotePropertyName Index -NotePropertyValue ($i + 1) -Force
	}

	if($Last -and $Last -gt 0){ return @($entries | Select-Object -First $Last) }
	return $entries
}

Function Search-PWEHistory {
	<#
	.SYNOPSIS
	Searches the shared pwe/ppm command history for a substring, most recent
	match first. Matches carry the same Index as Get-PWEHistory (position in
	the FULL history, not the match list), so a matched entry's Index is
	still valid to pass straight to Invoke-PWEHistoryRerun.
	#>
	param(
		# Not [Parameter(Mandatory)] on purpose: with no Parameters hashtable at
		# all (a bare `pwe history.search`), $Parameters.Query binds as an
		# explicit $null, and PowerShell would interactively PROMPT for a
		# missing Mandatory value rather than error - fine at a real console,
		# but the wrong behavior for an unattended/scripted caller. Validated
		# by hand below instead, with a clear error either way.
		[Parameter(Position=0)]
		[String]$Query
	)
	if([string]::IsNullOrWhiteSpace($Query)){
		throw "history.search: a Query is required, e.g. history.search @{Query='dag.start'}."
	}
	return @(Get-PWEHistory | Where-Object { $_.line -like "*$Query*" })
}

Function Invoke-PWEHistoryRerun {
	<#
	.SYNOPSIS
	Re-executes a past pwe/ppm invocation by its Get-PWEHistory Index (1 =
	most recent). Runs the exact original line via Invoke-Expression - safe
	here specifically because the line is the user's own prior confirmed
	input (captured verbatim from $MyInvocation.Line when they first typed
	it), never external/untrusted text.
	#>
	param(
		# [Nullable[int]], not a plain (Mandatory) [int]: with no Parameters
		# hashtable at all (a bare `pwe history.rerun`), $Parameters.Index binds
		# as $null, which a non-nullable Mandatory [int] can't accept either -
		# PowerShell would interactively PROMPT for it rather than error. A
		# nullable int lets $null bind cleanly so it can be checked and reported
		# as a normal error below instead.
		[Parameter(Position=0)]
		[Nullable[int]]$Index
	)
	if($null -eq $Index){
		throw "history.rerun: an Index is required, e.g. history.rerun @{Index=1} - see history.list/history.search."
	}
	$match = Get-PWEHistory | Where-Object { $_.Index -eq $Index }
	if(-not $match){
		Write-PWELog -Name pwe -Level WARN -PSHost -String "history: no entry #$Index (use history.list / history.search to find one)"
		return
	}
	Write-PWELog -Name pwe -Level INFO -PSHost -String "history: rerunning #$($Index): $($match.line)"
	Invoke-Expression $match.line
}

Function Invoke-PWELogSave {
	$date = get-date -format "yyyy-MM-dd"
	$compress = @{
		Path= "$($global:PWE_LOG_PATH)/*.log"
		CompressionLevel = "Fastest"
		DestinationPath = "$($global:PWE_LOG_PATH)/pwe.logs.$($date).zip"
	}
	Compress-Archive @compress
}