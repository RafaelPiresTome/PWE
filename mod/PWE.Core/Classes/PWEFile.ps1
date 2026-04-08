class PWEFile{
    [String]$Path
    hidden [Hashtable]$var
    hidden [String[]]$content
    PWEFile([String]$Path){
        if (-not (Test-Path $Path)) {
            Write-Host "Le fichier $Path n'existe pas."
        }
        else{
            $this.Path = $Path
            $this.content = get-content "$($this.Path)" -raw
        }
    }
    PWEFile([String]$Path, [hashtable]$h){
        if (-not (Test-Path $Path)) {
            Write-Host "Le fichier $Path n'existe pas."
        }
        else{
            $this.Path = $Path
            $this.var = $h
            $this.content = get-content "$($this.Path)" -raw
        }
    }
    ### Edition solution
    [void]vim(){
        [PWEFile]::vim($this.Path)
    }
    static [void]vim([String]$Path){
        start-process vim -argumentlist "`"$($Path)`""
    }
    [void]npp(){
        [PWEFile]::npp($this.Path)
    }
    static [void]npp([String]$Path){
        start-process 'C:\Program Files (x86)\Notepad++\notepad++.exe' -argumentlist "`"$($Path)`""
    }
    ### Var management
    [hashtable]GetVar(){
        return $this.var
    }
    [void]SetVar([hashtable]$h){
        $this.var = $h
    }
    ### replace var in file
    [void]Generate([String]$Path){

		# Rechercher et remplacer les variables dans le contenu
		$varlist = (Select-String -Path "$($this.path)" "\$\({([^}]+)}\)" -AllMatches).Matches.Value.replace("`$({","").replace("})","")
		Write-Host $varlist
		foreach($elem in $varlist){
			$this.content = $this.content.Replace("`$({$elem})",$this.var.$elem)
		}
		
		# Retourner la liste de chaînes de caractères modifiées
		$this.content | out-file $Path -Encoding default
    }
}

