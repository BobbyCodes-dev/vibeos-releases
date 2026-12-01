# VibeOS 11 releases

Downloads for [VibeOS 11](https://bluservices.xyz/vibeos): VibeTool, the install script and the update manifest.

## VibeTool (Windows 11)

```powershell
irm https://raw.githubusercontent.com/BobbyCodes-dev/vibeos-releases/main/install.ps1 | iex
```

It reads `version.json`, downloads the build from Releases, verifies the SHA-256 and launches it. VibeTool asks for administrator rights.

## Files

| File | Purpose |
|---|---|
| `version.json` | Latest version, download URL and SHA-256. VibeTool's self-update reads this. |
| `Downloads.json` | App catalog shown in VibeTool's Apps page. |
| `install.ps1` | One-line installer. |

Builds are attached to [Releases](../../releases). Verify with `Get-FileHash <file> -Algorithm SHA256`.
