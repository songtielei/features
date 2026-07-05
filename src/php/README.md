
# PHP (php)



## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/php:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select or enter a PHP version | string | latest |
| installComposer | Install PHP Composer? | boolean | true |
| phpRepoUrl | Repository URL used for PHP version discovery | string | https://github.com/php/php-src |
| phpDownloadBaseUrl | Base URL used to download PHP source tarballs | string | https://www.php.net/distributions |
| composerInstallerUrl | URL used to download the Composer installer | string | https://getcomposer.org/installer |
| composerSigUrl | URL used to fetch Composer installer's signature | string | https://composer.github.io/installer.sig |
| xdebugBaseUrl | Base URL for downloading Xdebug source tarballs | string | https://xdebug.org/files |
| xdebugRepoUrl | Repository URL used for Xdebug version discovery | string | https://github.com/xdebug/xdebug |

## Customizations

### VS Code Extensions

- `xdebug.php-debug`
- `bmewburn.vscode-intelephense-client`
- `xdebug.php-pack`
- `devsense.phptools-vscode`



## OS Support

This Feature should work on recent versions of Debian/Ubuntu-based distributions with the `apt` package manager installed.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/php/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
