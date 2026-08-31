# PWE — PowerShell Wide Environment

**Cross-platform administration and configuration management, built entirely on PowerShell Core.**

![PowerShell](https://img.shields.io/badge/PowerShell-7%2B-5391FE?logo=powershell&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux-lightgrey)
![Status](https://img.shields.io/badge/status-active%20development-brightgreen)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

PWE gives you two commands — `pwe` and `ppm` — and builds everything else on top of them: SSH fleets, DAG-based job orchestration, a package manager with its own Puppet-style configuration-management resources, and an optional web admin panel. One dotted-command shape (`pwe <command> $parameters`) everywhere, cross-platform from the ground up, no external dependencies beyond PowerShell Core and OpenSSH.

## Contents

- [Why PWE](#why-pwe)
- [Quick start](#quick-start)
- [Features](#features)
- [Documentation](#documentation)
- [Prerequisites](#prerequisites)
- [Install / uninstall](#install--uninstall)
- [Running pwe from anywhere](#running-pwe-from-anywhere)
- [Reverse proxy example](#reverse-proxy-example)
- [About](#about)
- [License](#license)

## Why PWE

Most cross-platform admin tooling forces a choice: script everything by hand, or bring in a heavyweight framework with its own agent, its own DSL, its own package format. PWE stays inside PowerShell — the objects you already know, piped the way you already pipe them — while still giving you the pieces a fleet actually needs: a real package manager, idempotent configuration resources, SSH group operations, and a way to bootstrap a machine from nothing but a `.ps1` file.

## Quick start

```powershell
# install PWE (see Prerequisites below first)
./cmd/Install-PWE.ps1

# pwe: profiles, SSH/SSHG, jobs, DAGs, services, agents
pwe ssh.registered
pwe dag.list
pwe -Help                       # every pwe command, with -Filter to search

# ppm: packages, repositories, and configuration-management resources
ppm package.list
ppm state.apply @{Name="WebServerBaseline"; Repo="ppmrepo"}
ppm -Help -Filter state
```

Both `pwe` and `ppm` accept hashtables from the pipeline (several at once — one call per hashtable) and normalize whatever they return into `[hashtable]`, so results chain straight into the next call:

```powershell
pwe service.status @{Name="MyService"} | pwe service.stop
```

## Features

- **`pwe` — PWE.Core**: PowerShell profile management, SSH sessions and SSH Groups (SSHG), background jobs, DAG-based task orchestration, Windows service management, projects (installable, runnable apps/services), agents, and **psenvs** (named, switchable module directories — like a Python `venv`, but for `$env:PSModulePath`) for keeping environment-specific modules separate from PWE's own.
- **`ppm` — PWE.PackageManager**: a real package manager (`.tgz` packages, versioned repositories, local or remote-over-HTTP) plus a small Puppet-like configuration-management layer — declare a `state.yaml` of resources (`pPackage`, `pService`, `pFile`, `pDirectory`, `pEnvVar`, `pUser`, `pCommand`, each with `test()`/`get()`/`set()`) and `apply`/`dry-run`/check its `status`, locally or against a remote host.
- **`pws` — PWE WebServer** *(optional)*: a [Pode](https://github.com/Badgerati/Pode)/[Pode.Web](https://github.com/Badgerati/Pode.Web) admin panel exposing most of `pwe`/`ppm` through a browser — packages, SSH/SSHG, per-user accounts and themes, host metrics — installed like any other PWE project.
- **Cross-platform**: `$IsWindows`/`$IsLinux` branches throughout rather than a Windows-only core; runs on PowerShell 7+ on either.
- **Extensible module directories**: register additional, named psenvs (`pwe psenv.*`) and turn them on persistently or per-session, without touching PWE's own `mod/`.
- **Standalone launcher**: `cmd/Invoke-pwe.ps1`/`.sh`/`.cmd` runs `pwe` from outside an already-bootstrapped shell (`cmd.exe`, an older PowerShell session, a scheduled task) — and works the same whether PWE is installed at a fixed location or run **portably**, self-locating from wherever the folder was copied to (a USB key, another drive, another machine), with nothing installed. `.cmd` wraps the `.ps1` for callers with no PowerShell-specific setup at all.

## Documentation

Full documentation — installation, uninstallation, architecture, the complete `pwe`/`ppm` command references, and step-by-step tutorials — lives in [`doc/index.md`](doc/index.md). The two dispatchers themselves are the ground truth for what's callable:

- [`mod/PWE.Core/Functions/Invoke-pwe.ps1`](mod/PWE.Core/Functions/Invoke-pwe.ps1)
- [`mod/PWE.PackageManager/Functions/Invoke-pwepm.ps1`](mod/PWE.PackageManager/Functions/Invoke-pwepm.ps1)

Both also answer directly in the shell: `pwe -Help` / `ppm -Help`, or `-Filter <text>` to search.

## Prerequisites

Before installing, configure `$env:PWEInstallPath/conf/env.yaml`:

| Key | Meaning |
|---|---|
| `Role` | `Server` installs and configures a PWE WebServer; `Client` only sets up the essentials. |
| `ssh` | `true`/`false` — install/uninstall OpenSSH alongside PWE. |
| `choco` | `true`/`false` — install/uninstall the embedded on-premise Chocolatey alongside PWE. |
| `url` | The PWE WebServer's URL — lets a `Client`-role machine find it for packages/media. |
| `agent` | Name of the local user account used as PWE's SSH agent identity. |
| `pwshPath` | Directory of the PowerShell Core install PWE should use (defaults to `$PSHOME`). |
| `PwshExe` | Optional: the **full path** to a specific `pwsh` binary to use instead — e.g. a portable PowerShell Core build. Takes priority over `pwshPath` everywhere PWE spawns a pwsh process (see `conf/resolve-pwsh.ps1`, [pwe/pwe_main.md](doc/pwe/pwe_main.md)). Empty by default. |
| `PWEInstallPath` / `BinPath` / `RepoPath` / `TmpPath` / `ModPath` / `DocPath` / `AppPath` / `CmdPath` / `StorePath` / `ProjPath` / `ConfPath` | PWE's own directories — each can live outside `PWEInstallPath` and, where noted below, be shared across machines. `RepoPath` and `StorePath` are commonly pointed at a shared location so a fleet reads the same package repository and log/state store. |

## Install / uninstall

```powershell
./cmd/Install-PWE.ps1
```

This sets `PWEInstallPath` and `conf/env.yaml`, installs `PWE.PackageManager`, installs the embedded Chocolatey and OpenSSH (each skippable via `env.yaml`), and — only when `Role: Server` — installs the PWE WebServer (`pws`) as a Windows service.

```powershell
./cmd/Uninstall-PWE.ps1               # reverses the above
./cmd/Remove-PSProfile.ps1            # also drop PWE from pwsh's main profile
```

Per-module setup notes, if any, live in each module's own `readme.md` (`$($pwe.env.modpath)/<ModuleName>/readme.md`).

**Working offline?** A certificate check against an unreachable host can slow things down — run `./cmd/Set-PWETunning.ps1` to bypass it.

## Running pwe from anywhere (installed or portable)

`cmd/Invoke-pwe.ps1` (`cmd/Invoke-pwe.sh` on Linux/macOS/WSL, `cmd/Invoke-pwe.cmd` from plain `cmd.exe`/Explorer/a scheduled task) bootstraps and runs `pwe` without needing an already-sourced profile. It self-locates the PWE root from its own position, so the same script works whether PWE is installed at a fixed location or the whole folder was just copied somewhere else — no install step required:

```powershell
Invoke-pwe.ps1 -Command "pwe dag.list"   # run one command line, then exit
Invoke-pwe.ps1 -Enter                    # drop into an interactive, bootstrapped session
Invoke-pwe.ps1 -Connect                  # connect to the PWE agent, if one exists
Invoke-pwe.ps1 -Admin -Command "..."     # Windows only: UAC-relaunch elevated first if needed
```

Point `conf/env.yaml`'s `PwshExe` at a specific `pwsh` binary (e.g. a portable PowerShell Core build) to have every pwsh process PWE spawns — this launcher included — use that exact copy.

## Reverse proxy example

<details>
<summary>Apache HTTPD vhost adding HTTPS in front of a PWE WebServer</summary>

```apacheconf
### Virtual Host for PWEServer
Listen 9020

###SSL Session
SSLSessionCache "shmcb:${SRVROOT}/logs/ssl_scache(512000)"
SSLSessionCacheTimeout 300
SSLCryptoDevice builtin
KeepAlive On
KeepAliveTimeout 6
MaxKeepAliveRequests 400

###Cache configuration
CacheRoot "C:\path\to\apache\cacheroot"
CacheEnable disk "/"
CacheDirLevels 5
CacheDirLength 2

###Apache user access lock
EnableMMAP off
EnableSendFile on
AcceptFilter http none
AcceptFilter https none

<VirtualHost *:9020>

### Server name and alias	(To Adapt)
	ServerName pwe.example.com
	ServerAlias pwe.example.com

### ALL Log files	(To Adapt)
	ErrorLog logs/PWES_error_log
	TransferLog logs/PWES_access_log
	CustomLog	logs/PWES_ssl_request_log.txt "%t %h %{SSL_PROTOCOL}x %{SSL_CIPHER}x \"%r\" %b"

### Log level Configuration
	LogLevel warn
	SSLEngine on
	SSLProxyEngine On

### SSL certificate and server private key	(To Adapt)
	SSLCertificateFile C:/path/to/apache/conf/ssl/server.crt
	SSLCertificateKeyFile C:/path/to/apache/conf/ssl/server.key

	ProxyPreserveHost On
	ProxyRequests Off
	ServerName pwe.example.com
	ServerAlias example.com
	ProxyPass / http://localhost:9050/
	ProxyPassReverse / http://localhost:9050/

</VirtualHost>
```

</details>

## About

PWE is built by [DPS (Digital Product Simulation)](https://dps-fr.com/), a company working on PLM (Product Lifecycle Management) deployment. It exists because we wanted PLM deployment automation to speak one language end to end — PowerShell — rather than stitching together whatever each platform happened to ship with.

None of this would exist without [PowerShell Core](https://github.com/powershell/powershell) itself, or without [Badgerati](https://github.com/Badgerati)'s [Pode](https://github.com/Badgerati/Pode)/[Pode.Web](https://github.com/Badgerati/Pode.Web), which power the optional `pws` web admin panel — go check out both projects.

## License

[Apache License 2.0](LICENSE).
