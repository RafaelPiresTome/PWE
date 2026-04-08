Function Remove-PWEWebServer {
	pwe service.stop @{name="PWS"}
	
	pwe profile.apply
	
	pwe service.uninstall @{name="PWS"}
	
	pwe project.uninstall @{name="pws"}
	
	pwe project.remove @{name="pws"}
	
	ppm package.uninstall @{name="pws"}
}