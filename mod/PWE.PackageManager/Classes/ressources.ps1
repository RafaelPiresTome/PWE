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
			$this.HasChanged = $True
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
			$this.HasChanged = $True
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
			
			$this.HasChanged = $True
		}
		else{
			$this.HasChanged = $False
		}
	}
}
