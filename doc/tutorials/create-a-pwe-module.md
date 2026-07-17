# Creating a PWE module

PWE modules are regular PowerShell modules (`.psd1`/`.psm1`) distributed as `module`-kind `ppm` packages, so they can be published to a repository, installed on any PWE machine, and dropped into `mod/` where PowerShell picks them up automatically. This is how `PWE.Core`, `PWE.PackageManager` and `PWE.Utils` themselves are shaped.

## 1. Scaffold a module package

```powershell
ppm package.new @{Name="MyModule"; Path="C:\dev"; Kind="Module"}
```

This produces `C:\dev\MyModule\`, merging two templates:

```
C:\dev\MyModule\
├── MyModule.ppm.yaml     # kind: module — install/uninstall/upgrade/test lifecycle
├── MyModule.psd1         # module manifest (RootModule = MyModule.psm1)
├── MyModule.psm1         # loads Functions/ and Variables/, exports everything
├── Classes\
│   ├── init.ps1
│   └── main.ps1          # loaded via ScriptsToProcess in the .psd1
├── Functions\
│   └── init.ps1          # put your .ps1 function files next to this
├── Variables\
│   └── init.ps1
└── win\ , lin\
    ├── install.ps1
    ├── uninstall.ps1
    ├── upgrade.ps1
    └── test.ps1
```

If you only want the bare module skeleton (`.psd1`/`.psm1`/`Classes`/`Functions`/`Variables`, no `ppm` packaging wrapper) to hand-copy into `mod/` yourself, use `ppm module.download @{Path="C:\dev"}` instead — it copies the same skeleton without the install/uninstall scripts or manifest.

## 2. Add your functions

Drop one `.ps1` file per function (or per logical group) into `Functions\`. `MyModule.psm1` loads every file in `Functions\` and `Variables\` and exports everything (`Export-Function *`, `-Variable *`) — for a real module you'll usually want to trim `ModuleName.psm1` to export only what you intend to be public, the same way `Invoke-pwe.ps1`/`Invoke-pwepm.ps1` export just their alias.

Update `MyModule.psd1`: fill in `Description`, `Author`, `ModuleVersion`, and `FunctionsToExport`/`AliasesToExport` if you want an explicit public surface instead of exporting everything.

## 3. Wire the install script to deploy it into `mod/`

A module package's `win/install.ps1` typically finishes by moving itself into PWE's module path so it becomes importable everywhere:

```powershell
# win/install.ps1
ppm module.pwe.move @{Name="MyModule"}
```

(`ppm module.pwe.move` copies the package from `<install>/ppm/pkg/MyModule` into `$pwe.env.modpath/MyModule`.) `win/uninstall.ps1` should do the reverse:

```powershell
# win/uninstall.ps1
ppm module.delete @{Name="MyModule"}
```

## 4. Pack, publish, install

Same as any package — see [Creating and publishing a package](create-and-publish-a-package.md) for details:

```powershell
ppm package.pack @{Path="C:\dev\MyModule"}
ppm package.push @{Path="C:\dev\MyModule"; Repo="ppmrepo"}
ppm package.install @{Name="MyModule"}
```

After install, `MyModule` should be sitting in `mod/MyModule/`. Confirm it's importable:

```powershell
Import-Module MyModule
Get-Command -Module MyModule
```

## 5. Documenting and removing it

Add a `readme.md` at the root of the module folder — `pwe module.help @{Name="MyModule"; Show=$true}` renders it to HTML (via `Convert-MarkdownToHtmlFile`) and opens it in the browser, exactly like the existing `readme.md` files under `mod/PWE.Core/`, `mod/PWE.PackageManager/`, etc.

To remove an already-deployed module from `mod/` (without touching the `ppm`-installed package):

```powershell
pwe module.remove @{Name="MyModule"}
```

To fully uninstall the underlying package too:

```powershell
ppm package.uninstall @{Name="MyModule"}
```
