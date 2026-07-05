
# Go (go)

Installs Go and common Go utilities. Auto-detects latest version and installs needed dependencies.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/go:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select or enter a Go version to install | string | latest |
| golangciLintVersion | Version of golangci-lint to install | string | latest |
| goGpgKeyUri | Override the URL used to download the Go GPG signing key | string | https://dl.google.com/linux/linux_signing_key.pub |
| goVersionRepositoryUri | Override the Go source repository URL used for version discovery | string | https://go.googlesource.com/go |
| goDownloadBaseUrl | Override the base URL used to download Go tarballs | string | https://golang.org/dl |
| golangciLintInstallerUri | Override the URL used to download the golangci-lint installer | string | https://golangci-lint.run/install.sh |

## Customizations

### VS Code Extensions

- `golang.Go`



## OS Support

This Feature should work on recent versions of Debian/Ubuntu, RedHat Enterprise Linux, Fedora, Alma, and RockyLinux distributions with the apt, yum, dnf, or microdnf package manager installed.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/go/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
