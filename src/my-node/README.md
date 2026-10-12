
# Node.js (via nvm) and pnpm. (my-node)

Installs Node.js, nvm, and pnpm.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/my-node:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select or enter a Node.js version to install | string | v22.13 |
| nvmInstallPath | The path where NVM will be installed. If empty, defaults to ~/.nvm of the target user. | string | - |
| pnpmVersion | Select or enter the PNPM version to install | string | latest |
| pnpmRegistry | The npm registry mirror URL used by pnpm (via `pnpm config set registry`). | string | https://registry.npmmirror.com/ |
| nvmVersion | Version of NVM to install. | string | 0.40.5 |
| nvmRepoUrl | GitHub repository URL for NVM (used to fetch the install script). | string | https://gitee.com/songtielei/nvm |

## Customizations

### VS Code Extensions

- `dbaeumer.vscode-eslint`

## Using nvm from postCreateCommand or another lifecycle command

Certain operations like `postCreateCommand` run non-interactive, non-login shells. Unfortunately, `nvm` is really particular that it needs to be "sourced" before it is used, which can only happen automatically with interactive and/or login shells. Fortunately, this is easy to work around:

Just can source the `nvm` startup script before using it:

```json
"postCreateCommand": ". ${NVM_DIR}/nvm.sh && nvm install --lts"
```

Note that typically the default shell in these cases is `sh` not `bash`, so use `. ${NVM_DIR}/nvm.sh` instead of `source ${NVM_DIR}/nvm.sh`.

Alternatively, you can start up an interactive shell which will in turn source `nvm`:

```json
"postCreateCommand": "bash -i -c 'nvm install --lts'"
```



## OS Support

Debian/Ubuntu, RedHat Enterprise Linux, Fedora, Alma, and Rocky Linux distributions with the `apt`, `yum`, `dnf`, or `microdnf` package manager installed.

**Note**:  RedHat 7 Family (RedHat, CentOS, etc.) must use Node versions less than 18 due to its system libraries and long-term support (LTS) policies.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/my-node/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
