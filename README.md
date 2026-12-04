# Sincra Studio

Multicam edit of DJ sets: syncs the cameras by audio, cuts on the beat (4 / 8 / 16 beats or by energy),
finds the drops, and builds the timeline straight in DaVinci Resolve, or as an FCP7 XML.

This repository holds only the installers and the released packages.

## Install

**macOS** (Terminal):

```sh
curl -fsSL https://sincrastudio.com/install.sh | sh
```

**Windows** (PowerShell):

```powershell
irm https://sincrastudio.com/install.ps1 | iex
```

A specific version: set `SINCRA_STUDIO_VERSION=v0.2.0` (macOS) or `$env:SINCRA_STUDIO_VERSION = "v0.2.0"` (Windows)
before running the installer. To uninstall, set `SINCRA_STUDIO_UNINSTALL=1`.

The packages are on the [Releases](https://github.com/alexclaz/sincra-set-releases/releases) page.
