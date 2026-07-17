# Creating and publishing a package

This tutorial creates a small `standard`-kind `ppm` package, publishes it to a repository, and installs/uninstalls it — the same mechanism PWE itself uses for `openssh4pwe` and `pws`. Read [How PWE works — repo vs. store](../architecture.md#4-repo-vs-store-how-packages-travel) first if you haven't already.

## 1. Scaffold the package

```powershell
ppm package.new @{Name="my-tool"; Path="C:\dev"; Kind="standard"}
```

This copies `mod/PWE.PackageManager/template/PackageName/` to `C:\dev\my-tool\` and renames its manifest to `my-tool.ppm.yaml`. You get:

```
C:\dev\my-tool\
├── my-tool.ppm.yaml
├── win\
│   ├── install.ps1
│   ├── uninstall.ps1
│   ├── upgrade.ps1
│   └── test.ps1
└── lin\
    ├── install.ps1
    ├── uninstall.ps1
    ├── upgrade.ps1
    └── test.ps1
```

## 2. Fill in the manifest

Open `my-tool.ppm.yaml`:

```yaml
global:
    name: my-tool
    kind: standard
    version: 1.0.0
    project:
    url:
    license:
    description: what my-tool does
    dependencies:
        #- name:
        #  version:
    extensions:
        #- name:
        #  version:
script:
    linux:
        install: lin/install.ps1
        upgrade: lin/upgrade.ps1
        uninstall: lin/uninstall.ps1
        test: lin/test.ps1
    windows:
        install: win/install.ps1
        upgrade: win/upgrade.ps1
        uninstall: win/uninstall.ps1
        test: win/test.ps1
```

- `version` — bump it on every `package.pack`; the same name+version pair identifies a specific archive in the repo index.
- `dependencies` — other `ppm` package names/versions to install first (`ppm package.install` walks these automatically).
- `extensions` — PowerShell modules to import for the duration of install/uninstall/test (imported before the script runs, removed after).

## 3. Write the install/uninstall/test scripts

Edit `win/install.ps1` (and `lin/install.ps1` if you support Linux). These are dot-sourced directly, so anything they define or run executes in the caller's scope — keep them idempotent. For example:

```powershell
# win/install.ps1
Copy-Item -Path "$PSScriptRoot\..\bin\my-tool.exe" -Destination "$($pwe.env.BinPath)\my-tool.exe" -Force
```

```powershell
# win/uninstall.ps1
Remove-Item -Path "$($pwe.env.BinPath)\my-tool.exe" -Force -ErrorAction SilentlyContinue
```

```powershell
# win/test.ps1
if (-not (Test-Path "$($pwe.env.BinPath)\my-tool.exe")) { throw "my-tool.exe missing after install" }
```

Leaving a script empty is valid (PWE's own `pws` package ships an empty `uninstall.ps1`), but means that lifecycle step does nothing.

## 4. Pack it

From the package's parent directory:

```powershell
ppm package.pack @{Path="C:\dev\my-tool"}
```

This `tar`s the folder into `my-tool.1.0.0.tgz` next to it and computes its hash.

## 5. Publish it to a repository

```powershell
ppm repository.list                              # see configured sources
ppm package.push @{Path="C:\dev\my-tool"; Repo="ppmrepo"}
```

`ppm package.push` adds `my-tool` (with its version and hash) to the target repository's `<repo-path>/ppm/pkg/index.yaml` and copies the `.tgz` alongside it. Any machine that has that repository registered (`ppm repository.new`) and active (`ppm repository.enable`) can now find it.

## 6. Install, test, and uninstall it

```powershell
ppm package.install @{Name="my-tool"}
ppm installed.get | Where-Object Name -eq "my-tool"
ppm package.test @{Name="my-tool"}
ppm package.uninstall @{Name="my-tool"}
```

`package.install` unpacks the archive into `<install>/ppm/pkg/my-tool/` (where `<install>` is `conf/ppm.yaml`'s `install` key), installs declared dependencies, runs `win/install.ps1` (or `lin/install.ps1`), runs `win/test.ps1`, and records the package in the local installed index. `package.uninstall` reverses it.

## 7. Upgrading later

Bump `version` in the manifest, re-pack, re-push, then:

```powershell
ppm package.upgrade @{Name="my-tool"}
```

This removes the previously installed version and installs the new one, running `upgrade.ps1` instead of `install.ps1`.

## Package kinds recap

- `standard` (what this tutorial built) — arbitrary install/uninstall/upgrade/test scripts.
- `module` — see [Creating a PWE module](create-a-pwe-module.md).
- `project` — a runnable WPF/WEB app deployed under `proj/` (PWE's own `pws` server is one); see [`pwe project.*` commands](../pwe/pwe_main.md).
