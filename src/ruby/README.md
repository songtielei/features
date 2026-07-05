
# Ruby (via rvm) (ruby)

Installs Ruby, rvm, rbenv, common Ruby utilities, and needed dependencies.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/ruby:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Select or enter a Ruby version to install | string | latest |
| rvmInstallerUrl | URL used to download the RVM installer script | string | https://get.rvm.io |
| rbenvRepoUrl | Repository URL used to clone rbenv | string | https://github.com/rbenv/rbenv.git |
| rubyBuildRepoUrl | Repository URL used to clone ruby-build | string | https://github.com/rbenv/ruby-build.git |

## Customizations

### VS Code Extensions

- `shopify.ruby-lsp`



## OS Support

This Feature should work on recent versions of Debian/Ubuntu-based distributions with the `apt` package manager installed.

`bash` is required to execute the `install.sh` script.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/ruby/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
