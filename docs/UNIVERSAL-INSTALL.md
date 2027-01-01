# Universal Rusty download and installation

The Linux package-profile installer (`install.sh`) remains Ubuntu/Debian-specific. This bootstrap installs the Rusty standalone executable and is separate from OS package provisioning.

| Terminal | Entry point | Target |
|---|---|---|
| Bash, Zsh, POSIX sh on Linux x86_64 | `sh rusty-install.sh` | Linux x86_64 |
| Bash, Zsh, POSIX sh on macOS Apple Silicon | `sh rusty-install.sh` | macOS aarch64 |
| Fish on supported POSIX targets | `fish rusty-install.fish` | delegates to POSIX installer |
| PowerShell on 64-bit Windows | `.\rusty-install.ps1` | Windows x86_64 |
| Windows Command Prompt | `rusty-install.cmd` | delegates to PowerShell |

A shell is not an operating system. The installer detects both. Unsupported combinations stop before modifying the machine. Additional architectures must be built and tested before they are advertised.

## Download and inspect first

POSIX:
```sh
curl --fail --location --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP/main/rusty-install.sh --output rusty-install.sh
less rusty-install.sh
sh rusty-install.sh
```

PowerShell:
```powershell
Invoke-WebRequest https://raw.githubusercontent.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP/main/rusty-install.ps1 -OutFile rusty-install.ps1
Get-Content .\rusty-install.ps1
.\rusty-install.ps1
```

The bootstrap downloads the latest GitHub Release archive and platform-specific SHA-256 manifest over HTTPS, verifies before extraction, checks the expected archive member, stages the binary, installs under the user's home directory, and runs `rusty version`. It does not require administrator/root privileges, install OS packages, add repositories, execute downloaded scripts, or configure services.

Default locations: POSIX `~/.local/bin/rusty`; Windows `%USERPROFILE%\.local\bin\rusty.exe`. Add the directory to PATH if necessary. Existing binaries are preserved as `rusty.previous` / `rusty.previous.exe`. Rollback: `sh rusty-install.sh --rollback` or `.\rusty-install.ps1 -Rollback`. Uninstall removes the current binary and preserves the previous copy.

## Verification boundary

A checksum detects corruption or asset mismatch; it is not a digital signature. Signed provenance is a separate release-hardening gate. Current targets are Linux x86_64, macOS Apple Silicon and Windows x86_64. Linux workstation package profiles remain Ubuntu/Debian only. ARM Linux, Intel macOS and other Windows architectures are not claimed. A Rusty binary install does not install optional workstation packages.
