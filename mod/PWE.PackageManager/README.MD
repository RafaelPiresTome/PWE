# Prerequisites
--- 
## modules 

The following modules are prerequisites to using the PWE.PackageManager module (if they were suppressed from the "mod" directory) : 
* PWE.Core
* psplaceholders : used to resolve `{{...}}` placeholders in state/data yaml files

## ppm.yaml

Before installing PPM, you have to configure `$($env:PWEInstallPath)/conf/ppm.yaml`.

Here is an example of a `ppm.yaml` file with the recommended parameter values :

```
install: $($pwe.env.storepath)
source:
  list:
  - status: active
    path: $($pwe.env.repopath)
    name: ppmrepo
  - status: active
    path: $($pwe.env.url)/api/v2	# to change if a PWE WebServer is running
    name: ppmwebrepo
  default: ppmrepo					# Default repo name
roles:
- ppm
- pwe

```

# Setup
--- 
## Install and uninstall

PWE.PackageManager is installed automatically when installing PWE.Core (see `cmd/Install-PWE.ps1`) - there's no separate install step to run for it.

# Use
--- 
## ppm alias

The alias is architectured as follow :
```
ppm [Command] [Parameters]
```
Where `Command` is a single dotted string (e.g. `package.push`, `state.import`, not separate "section" and "command" arguments) and `Parameters` is a hashtable/PSObject. It can be run in two ways, like this :
```
ppm package.push @{Path=[String]$PackagePath; Repo=[String]$RepositoryName}
```
Or piped in, like this :
```
@{Path=[String]$PackagePath; Repo=[String]$RepositoryName} | ppm package.push
```
`ppm` accepts several hashtables piped in a single pipeline (each runs the command once), and normalizes whatever a command returns into `[hashtable]` form, so you can chain two calls directly:
```
ppm package.list @{Name="my-tool"; Repo="ppmrepo"} | Select-Object -First 1 | ppm package.download
```

## All ppm commands

Run `ppm -Help` for the full, always-up-to-date command list, or `ppm <command> -Help` / `ppm -Help -Filter <text>` to look up one command or a family of commands (e.g. `ppm -Help -Filter state`). The same reference lives in [doc/ppm/ppm_main.md](../../doc/ppm/ppm_main.md) if you'd rather read it outside a shell.
