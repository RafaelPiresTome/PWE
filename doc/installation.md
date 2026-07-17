# Installation

This page describes how to install PWE (Powershell Wide Environment) from a clone/copy of this repository.

## 1. Prerequisites

PWE runs on [PowerShell 7+ (pwsh)](https://github.com/powershell/powershell), on Windows or Linux.

Before running the installer, copy or clone the whole `PWE` folder to the location where you want it to live permanently (this becomes `$env:PWEInstallPath`). Do not run the installer from a temporary location: the path you install from is the path PWE will use forever, unless you edit `conf/env.yaml` afterwards and re-run installation.

## 2. Configure `conf/env.yaml`

`conf/env.yaml` is read on every PWE session (it is loaded into `$pwe.env` by `conf/pwe.profile.ps1`). Edit it **before** installing:

| Key | Values | Description |
|-----|--------|--------------|
| `Role` | `Server` \| `Client` | `Server` installs and configures a PWE WebServer (PWS) locally. `Client` only configures the essential PWE parameters and talks to a remote PWS through `url`. |
| `ssh` | `true` \| `false` | If `true`, installs the `openssh4pwe` package during `main.install` and removes it during `main.uninstall`. |
| `choco` | `true` \| `false` | If `true`, installs/uninstalls the embedded, on-premise Chocolatey with PWE. |
| `url` | `http://...` or `https://...` | URL of a PWE WebServer. Used as the default remote repository (`ppmwebrepo`) so a `Client` role can fetch packages/media/modules. |
| `PWEInstallPath` | auto | Full path to the PWE install directory. Computed automatically from where the installer runs; you normally don't set it by hand. |
| `BinPath`, `RepoPath`, `TmpPath`, `ModPath`, `DocPath`, `AppPath`, `CmdPath`, `StorePath`, `ProjPath`, `ConfPath` | paths | Full paths to PWE's respective subdirectories. Each can be moved outside `PWEInstallPath` (for example onto a shared drive), except `ConfPath` which must stay inside the install directory. `RepoPath` and `StorePath` are good candidates for a shared/network location in multi-machine setups. |
| `pwshPath` | path, default `$PSHOME` | Path to the PowerShell 7 installation. Change it only if `pwsh` is not installed in its default location. |

Any path left unset is filled in automatically (relative to `PWEInstallPath`) the first time you install — see [How PWE works](architecture.md#2-from-a-plain-powershell-session-to-a-pwe-session).

## 3. Run the installer

```powershell
& "$env:PWEInstallPath/cmd/Install-PWE.ps1"
```

If `$env:PWEInstallPath` is not yet set, run the script from inside the PWE folder instead — it resolves its own parent directory as the install path:

```powershell
cd D:\PWE
./cmd/Install-PWE.ps1
```

The script self-elevates (re-launches itself as Administrator on Windows) if needed, then loads `conf/pwe.profile.ps1` and calls `pwe main.install`, which in turn runs `Install-PWE` (defined in [`mod/PWE.Core/Functions/main/Install-PWE.ps1`](../mod/PWE.Core/Functions/main/Install-PWE.ps1)). In order, it:

1. Starts a transcript log at `tmp/pweinstall.log`.
2. Sets the machine-wide `PWEInstallPath` environment variable.
3. Writes back `conf/env.yaml` with any auto-computed paths filled in.
4. Copies `conf/pwe.profile.ps1` over PowerShell's all-users-all-hosts profile (`$PROFILE.AllUsersAllHosts`) and loads it, so `pwe`/`ppm` become available in every new PowerShell session on the machine.
5. Installs the embedded Chocolatey if `Role`/`choco` allow it (Windows only).
6. Installs the `PWE.PackageManager` module (`Install-PWEModule -Name PWE.PackageManager`), which registers the `ppm` alias and, through its own `tools/install.ps1`, runs `ppm main.install` to synchronize repositories and the local install index.
7. Installs OpenSSH via `ppm package.install @{name="openssh4pwe"}` if `ssh: true` (Windows only).
8. If `Role: server`, activates the PWE license key and installs the PWE WebServer (PWS) as a background service — see [`pwe server.*` commands](pwe/pwe_main.md).
9. Stops the transcript.

## 4. Verify the installation

Open a **new** PowerShell 7 session (so the updated profile is picked up) and run:

```powershell
pwe profile.cat        # prints the active pwsh profile — should match conf/pwe.profile.ps1
ppm installed.get       # lists packages ppm considers installed
pwe server.status       # only meaningful if Role: server
```

## 5. Offline tuning

If the machine has no internet access, certificate-chain revocation checks can add multi-second delays to every HTTPS call PWE makes. To bypass this:

```powershell
cd $env:PWEInstallPath/cmd
./Set-PWETunning.ps1
```

This sets `ChainUrlRetrievalTimeoutMilliseconds` / `ChainRevAccumulativeUrlRetrievalTimeoutMilliseconds` to 100 ms under `HKLM:\SOFTWARE\Policies\Microsoft\SystemCertificates\ChainEngine\Config` (Windows only, requires admin rights).

## 6. Exposing PWS behind a reverse proxy (optional)

If `Role: server`, PWS listens locally (default `http://localhost:9050/`). To expose it over HTTPS, put a reverse proxy such as Apache HTTPD in front of it. See the example vhost configuration in the [project readme](../readme.md#add-reverse-proxy-to-pwe).

## Next steps

- [How PWE works](architecture.md) — understand the folders and the `$pwe` object before going further.
- [Using the `pwe` alias](pwe/pwe_main.md) and [using the `ppm` alias](ppm/ppm_main.md).
- [Tutorials](tutorials/index.md) for step-by-step, task-oriented guides.
- [Uninstalling PWE](uninstallation.md) when you need to remove it.
