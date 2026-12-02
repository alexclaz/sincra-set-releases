# Sincra Set

Multicam edit of DJ sets: syncs the cameras by audio, cuts on the beat (4 / 8 / 16 beats or by energy),
finds the drops, and builds the timeline straight in DaVinci Resolve, or as an FCP7 XML.

This repository holds only the installers and the released packages.

## Install

**macOS** (Terminal):

```sh
curl -fsSL https://raw.githubusercontent.com/alexclaz/sincra-set-releases/main/install.sh | sh
```

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/alexclaz/sincra-set-releases/main/install.ps1 | iex
```

A specific version: set `SINCRA_SET_VERSION=v0.1.0` (macOS) or `$env:SINCRA_SET_VERSION = "v0.1.0"` (Windows)
before running the installer. To uninstall, set `SINCRA_SET_UNINSTALL=1`.

The packages are on the [Releases](https://github.com/alexclaz/sincra-set-releases/releases) page.
