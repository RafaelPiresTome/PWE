# Windows-only admin-elevation check, dot-sourceable from a cold shell (no
# PWE module loaded yet) - shared by cmd/Invoke-pwe.ps1's -Admin switch and
# cmd/Install-PWE.ps1's own (previously ad-hoc, now shared) elevation check.
#
# Auto-elevation is Windows-only by design: Linux has no UAC-equivalent
# concept here - a command that needs root on Linux just fails with its
# normal permission-denied error, same as before this existed.
function Test-PWEIsElevated {
	$onWindows = if ($PSVersionTable.PSVersion.Major -ge 6) { $IsWindows } else { $true }
	if (-not $onWindows) {
		# Nothing to elevate outside Windows - treat as "already elevated"
		# so callers don't try to UAC-relaunch on a platform with no UAC.
		return $true
	}
	return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
