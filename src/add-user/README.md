
# Add User (add-user)

Adds a new user to the system with the specified username and group.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/add-user:0": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| username | The username of the user to add. | string | vscode |
| userUid | The UID for the user to create. | string | 1000 |
| userGid | The GID for the user to create. Use 'automatic' to follow userUid. | string | automatic |



## OS Support

This Feature should work on recent versions of Debian/Ubuntu, RedHat Enterprise Linux, Fedora, Alma, and RockyLinux distributions with the apt, yum, dnf, or microdnf package manager installed.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/add-user/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
