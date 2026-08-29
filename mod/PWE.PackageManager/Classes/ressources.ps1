class PPMRessource{
	[bool]$HasChanged
}

class pCommand:PPMRessource {
	[String]$Testc
	[String]$Setc
	[String]$Getc
	pCommand([PSObject]$h){
		$this.testc=$h.test
		$this.setc=$h.set
		$this.getc=$h.get
	}
	[bool]test(){return invoke-expression $this.testc}
	[PSObject]get(){return invoke-expression $this.getc}
	[void]set(){
		if($this.test() -eq $false){
			invoke-expression $this.setc
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}

class pPackage:PPMRessource {
	[String]$PackageName
	[String]$Do
	[String]$Version
	[String]$Repo
	[String]$Input
	pPackage([PSObject]$h){
		$this.PackageName=$h.PackageName
		$this.Do=$h.Do
		$this.Version=$h.Version
		$this.Repo=$h.Repo
		$this.input = convertto-yaml $h.Input
	}
	[bool]test(){
		
		$IsDone = !(Get-PWEPMIsOK -Name $this.PackageName -Version $this.Version -Repo $this.Repo -Action $this.Do)
		
		ppm package.test @{Name=$this.PackageName}
		$IsTested = $?
		return $IsDone -and $IsTested
	}
	[PSObject]get(){
		return ppm installed.get | where-object {$_.Name -eq $this.PackageName}
	}
	[void]set(){
		if($this.test() -eq $false){
			switch($this.Do){
				"install" {ppm package.install @{Name=$this.PackageName; Version=$this.Version; Repo=$this.Repo; Input=$this.Input}}
				"upgrade" {ppm package.upgrade @{Name=$this.PackageName; Version=$this.Version; Repo=$this.Repo; Input=$this.Input}}
				"uninstall" {ppm package.uninstall @{Name=$this.PackageName; Version=$this.Version; Repo=$this.Repo; Input=$this.Input}}
			}
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}


class pService:PPMRessource {
	[String]$ServiceName
	[String]$Status
	pService([PSObject]$h){
		$this.ServiceName=$h.ServiceName
		$this.Status=$h.Status
	}
	[bool]test(){
		
		$CurrentStatus = (pwe service.status @{name="$($this.ServiceName)"}).Status
		
		$check = $CurrentStatus -eq $this.Status
		
		return $check
	}
	[PSObject]get(){
		return pwe service.status @{name="$($this.ServiceName)"}
	}
	[void]set(){
		if($this.test() -eq $false){
			
			if($this.Status -eq "Running"){ pwe service.start @{name="$($this.ServiceName)"} }
			if($this.Status -eq "Stopped"){ pwe service.stop @{name="$($this.ServiceName)"} }

			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}

class pFile:PPMRessource {
	[String]$Path
	[String]$Content
	[String]$Source
	[String]$Ensure
	pFile([PSObject]$h){
		$this.Path = $h.Path
		$this.Content = $h.Content
		$this.Source = $h.Source
		$this.Ensure = if($h.Ensure){$h.Ensure}else{"Present"}
	}
	[bool]test(){
		if($this.Ensure -eq "Absent"){
			return !(Test-Path $this.Path)
		}
		if(!(Test-Path $this.Path -PathType Leaf)){ return $false }
		if($this.Source){
			return (Get-FileHash $this.Path).Hash -eq (Get-FileHash $this.Source).Hash
		}
		if($null -ne $this.Content){
			return (Get-Content $this.Path -Raw) -eq $this.Content
		}
		return $true
	}
	[PSObject]get(){
		if(Test-Path $this.Path -PathType Leaf){ return Get-Item $this.Path }
		return $null
	}
	[void]set(){
		if($this.test() -eq $false){
			if($this.Ensure -eq "Absent"){
				Remove-Item -Path $this.Path -Force -ErrorAction SilentlyContinue
			}
			else{
				$parent = Split-Path -Path $this.Path -Parent
				if($parent -and !(Test-Path $parent)){ New-Item -Path $parent -ItemType Directory -Force | Out-Null }
				if($this.Source){
					Copy-Item -Path $this.Source -Destination $this.Path -Force
				}
				elseif($null -ne $this.Content){
					Set-Content -Path $this.Path -Value $this.Content -NoNewline -Force
				}
				else{
					New-Item -Path $this.Path -ItemType File -Force | Out-Null
				}
			}
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}

class pDirectory:PPMRessource {
	[String]$Path
	[String]$Ensure
	pDirectory([PSObject]$h){
		$this.Path = $h.Path
		$this.Ensure = if($h.Ensure){$h.Ensure}else{"Present"}
	}
	[bool]test(){
		$exists = Test-Path $this.Path -PathType Container
		if($this.Ensure -eq "Absent"){ return !$exists }
		return $exists
	}
	[PSObject]get(){
		if(Test-Path $this.Path -PathType Container){ return Get-Item $this.Path }
		return $null
	}
	[void]set(){
		if($this.test() -eq $false){
			if($this.Ensure -eq "Absent"){
				Remove-Item -Path $this.Path -Recurse -Force -ErrorAction SilentlyContinue
			}
			else{
				New-Item -Path $this.Path -ItemType Directory -Force | Out-Null
			}
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}

class pEnvVar:PPMRessource {
	[String]$Name
	[String]$Value
	[String]$Scope
	[String]$Ensure
	pEnvVar([PSObject]$h){
		$this.Name = $h.Name
		$this.Value = $h.Value
		$this.Scope = if($h.Scope){$h.Scope}else{"User"}
		$this.Ensure = if($h.Ensure){$h.Ensure}else{"Present"}
	}
	[bool]test(){
		$current = Get-Env -Name $this.Name -Scope $this.Scope
		if($this.Ensure -eq "Absent"){
			return ($null -eq $current) -or [string]::IsNullOrEmpty($current.Value)
		}
		return ($null -ne $current) -and ($current.Value -eq $this.Value)
	}
	[PSObject]get(){
		return Get-Env -Name $this.Name -Scope $this.Scope
	}
	[void]set(){
		if($this.test() -eq $false){
			if($this.Ensure -eq "Absent"){
				Remove-Env -Name $this.Name -Scope $this.Scope
			}
			else{
				Set-Env -Name $this.Name -Value $this.Value -Scope $this.Scope
			}
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}

class pUser:PPMRessource {
	[String]$UserName
	[String]$Password
	[String]$FullName
	[String[]]$Groups
	[String]$Ensure
	pUser([PSObject]$h){
		$this.UserName = $h.UserName
		$this.Password = $h.Password
		$this.FullName = if($h.FullName){$h.FullName}else{$h.UserName}
		$this.Groups = @($h.Groups | where-object {$_})
		$this.Ensure = if($h.Ensure){$h.Ensure}else{"Present"}
	}
	[bool]exists(){
		if($global:IsWindows){
			return $null -ne (Get-LocalUser -Name $this.UserName -ErrorAction SilentlyContinue)
		}
		else{
			id $this.UserName *>$null
			return ($LASTEXITCODE -eq 0)
		}
	}
	[bool]inGroup([String]$g){
		$member = Get-LocalGroupMember -Group $g -ErrorAction SilentlyContinue | Where-Object {$_.Name -match "\\$($this.UserName)$"}
		return $null -ne $member
	}
	[bool]test(){
		$exists = $this.exists()
		if($this.Ensure -eq "Absent"){ return !$exists }
		if(!$exists){ return $false }
		if($global:IsWindows){
			foreach($g in $this.Groups){
				if(!($this.inGroup($g))){ return $false }
			}
		}
		return $true
	}
	[PSObject]get(){
		if($global:IsWindows){
			return Get-LocalUser -Name $this.UserName -ErrorAction SilentlyContinue
		}
		else{
			return (id $this.UserName 2>$null | Out-String)
		}
	}
	[void]set(){
		if($this.test() -eq $false){
			if($this.Ensure -eq "Absent"){
				if($global:IsWindows){
					Remove-LocalUser -Name $this.UserName -ErrorAction SilentlyContinue
				}
				else{
					userdel -r $this.UserName
				}
			}
			else{
				if($global:IsWindows){
					if(!($this.exists())){
						$secure = ConvertTo-SecureString -String $this.Password -AsPlainText -Force
						New-LocalUser -Name $this.UserName -Password $secure -FullName $this.FullName -PasswordNeverExpires
					}
					foreach($g in $this.Groups){
						if(!($this.inGroup($g))){ Add-LocalGroupMember -Group $g -Member $this.UserName }
					}
				}
				else{
					if(!($this.exists())){
						useradd -m $this.UserName
						if($this.Password){ "$($this.UserName):$($this.Password)" | chpasswd }
					}
					foreach($g in $this.Groups){
						usermod -aG $g $this.UserName
					}
				}
			}
			# Re-run test() rather than assuming the action above succeeded - a failed
			# install/creation/write should report HasChanged=$False, not $True.
			$this.HasChanged = $this.test()
		}
		else{
			$this.HasChanged = $False
		}
	}
}
