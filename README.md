# Honey Well IR Blaster Tester

Install on Windows with one PowerShell command (no admin needed).

## Install

```powershell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; irm https://releases.mviis.in/syrma-release-hw-ir/releases/latest | iex
```

Installs to `Documents\SYRMA_HW_Tester` and adds Desktop and Start Menu shortcuts.
Re-run the same command to update; your existing `config.ini` is kept.

## Uninstall

```powershell
irm https://releases.mviis.in/syrma-release-hw-ir/uninstall | iex
```

## Manual download

[SYRMA_HW_Tester.zip](syrma-release-hw-ir/releases/latest/SYRMA_HW_Tester.zip) — contains `SYRMA_HW_Tester.exe` and `config.ini`.
