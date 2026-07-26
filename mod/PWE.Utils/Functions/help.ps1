function Show-PWEHelp {
	<#
	.SYNOPSIS
	Prints a lite, filterable command reference for pwe/ppm.

	.DESCRIPTION
	Reads the "All commands" table straight out of the generated documentation
	(doc/pwe/pwe_main.md, doc/ppm/ppm_main.md) so the CLI help can never drift from the
	docs - there's nothing else to keep in sync. With no filter, prints a compact
	Command/Description table. With -Command (an exact, already-ValidateSet'd command) or
	-Filter (free-text, matched against both command names and descriptions), prints full
	detail - including Parameters - for whatever matches.
	#>
	param(
		[Parameter(Mandatory)]
		[string]$DocPath,

		[Parameter(Mandatory)]
		[string]$Alias,

		[string]$Command,

		[string]$Filter
	)

	if (-not (Test-Path $DocPath)) {
		Write-Host "No documentation found at $DocPath" -ForegroundColor Yellow
		return
	}

	$rows = @()
	$inTable = $false
	foreach ($line in (Get-Content -Path $DocPath)) {
		$trimmed = $line.Trim()

		if ($trimmed -match '^\|.*Command.*\|.*Description.*\|.*Parameters.*\|$') {
			$inTable = $true
			continue
		}

		if (-not $inTable) { continue }

		if ($trimmed -match '^\|[\s\-\|]+\|$') { continue }

		if (-not $trimmed.StartsWith('|')) { break }

		$cells = $trimmed.Trim('|') -split '\|'
		if ($cells.Count -ge 3) {
			$rows += [pscustomobject]@{
				Command     = $cells[0].Trim()
				Description = $cells[1].Trim()
				Parameters  = ($cells[2].Trim() -replace '`', '')
			}
		}
	}

	if ($Command) {
		$matched = $rows | Where-Object { $_.Command -eq $Command }
	}
	elseif ($Filter) {
		$matched = $rows | Where-Object { ($_.Command -like "*$Filter*") -or ($_.Description -like "*$Filter*") }
	}
	else {
		$matched = $rows
	}

	if (-not $matched) {
		Write-Host "No $Alias command matches '$(if ($Command) { $Command } else { $Filter })'." -ForegroundColor Yellow
		return
	}

	if ($Command -or $Filter) {
		foreach ($m in $matched) {
			Write-Host ""
			Write-Host "$Alias $($m.Command)" -ForegroundColor Cyan
			Write-Host "  $($m.Description)"
			if ($m.Parameters) {
				Write-Host "  Parameters: $($m.Parameters)" -ForegroundColor DarkGray
			}
		}
		Write-Host ""
	}
	else {
		Write-Host ""
		Write-Host "$Alias commands (use '$Alias <command> -Help' or '$Alias -Help -Filter <text>' for details):" -ForegroundColor Cyan
		$matched | Format-Table -Property Command, Description -AutoSize -Wrap
	}
}
