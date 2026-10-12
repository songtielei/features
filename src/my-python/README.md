
# Python (via uv) (my-python)

Installs Python with uv, pipx, Ansible, and optional Python development tools.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/my-python:2": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select a Python version to install. | string | 3.12.9 |
| installTools | Flag indicating whether or not to install the tools specified via the 'toolsToInstall' option. Default is 'true'. | boolean | true |
| toolsToInstall | Comma-separated list of tools to install when 'installTools' is true. Defaults to a set of common Python tools like pylint. | string | flake8,autopep8,black,yapf,mypy,pydocstyle,pycodestyle,bandit,pipenv,virtualenv,pytest,pylint |
| ansibleVersion | Version of Ansible to install via pipx. | string | 12.3.0 |
| username | The user account where Python and its tools are configured. | string | vscode |
| uvPythonInstallMirror | Mirror URL used by uv to download Python builds. | string | https://registry.npmmirror.com/-/binary/python-build-standalone |
| pipIndexUrl | Package index URL used by pip and pipx. | string | https://pypi.tuna.tsinghua.edu.cn/simple |
| pipTrustedHost | Trusted host used by pip and pipx. | string | pypi.tuna.tsinghua.edu.cn |

## Customizations

### VS Code Extensions

- `ms-python.python`
- `ms-python.vscode-pylance`
- `ms-python.autopep8`



## OS Support

This Feature should work on recent versions of Debian/Ubuntu, RedHat Enterprise Linux, Fedora, Alma, and RockyLinux distributions with the apt, yum, dnf, or microdnf package manager installed.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/my-python/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
