Function Install-PWEWebServer {
	ppm package.install @{name="pws"; repo="ppmrepo"}
	
	pwe project.upload @{name="pws"}

	pwe project.install @{name="pws"}
	
	pwe profile.apply
	
	pwe service.install @{name="PWS"; path="$($pwe.env.projpath)/pws/service.ps1"}
	
	pwe service.start @{name="PWS"}
}