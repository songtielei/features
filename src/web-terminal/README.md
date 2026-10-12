
# Web Terminal (ttyd) (web-terminal)

Installs the bundled ttyd static binary — a browser terminal server. Used by the platform's appstack-level dev environment as its browser terminal. No download at install time.

## Example Usage

```json
"features": {
    "ghcr.io/songtielei/features/web-terminal:0": {}
}
```



## What this Feature does / does not do

把**随包分发的** `ttyd` 静态二进制装到 `/usr/local/bin/ttyd`，**到此为止**：

- **不下载**：二进制就在本目录里，安装时零网络访问（构建机出网不稳时也确定）。
- **不声明 `entrypoint`、不起服务、不声明端口** —— 容器怎么起（监听端口、运行用户、工作目录、是否可写）由消费者决定。平台的用法是在渲染出的 compose 里给 `command`：
  ```
  command: ttyd -W -p 8080 bash -l
  ```
  `-W` 开可写（默认只读），端口与平台端口映射、网关 upstream 用同一个值。
- 这样做是为了让「端口/用户」留在平台手里：写进 entrypoint 就等于把这些值固化在 feature 里，改一次要重发 feature。

## 随包二进制

| 文件 | 上游 | SHA256 |
|---|---|---|
| `ttyd.x86_64` | ttyd 1.7.7 `ttyd.x86_64` | `8a217c968aba172e0dbf3f34447218dc015bc4d5e59bf51db2f2cd12b7be4f55` |
| `ttyd.aarch64` | ttyd 1.7.7 `ttyd.aarch64` | `b38acadd89d1d396a0f5649aa52c539edbad07f4bc7348b27b4f4b7219dd4165` |

- 上游：<https://github.com/tsl0922/ttyd/releases/tag/1.7.7>（附 `SHA256SUMS`；上表哈希即从该文件核对所得）
- 许可：ttyd 是 MIT 许可，随包分发二进制请保留其许可声明。
- 形态：**静态链接**（`ldd` 报 "not a dynamic executable"），无运行时依赖，因此对基础镜像没有要求。
- 校验：`sha256sum ttyd.x86_64` 与上表比对即可复核。

## Why a bundled static binary instead of a package

`ttyd` **不在 Debian 的任何 stable 发行版里**——bookworm、trixie 都没有，只在 testing/unstable（`packages.debian.org/bookworm/ttyd` 与 `/trixie/ttyd` 均为 "Error"，`api.ftp-master.debian.org/madison?package=ttyd` 只列 testing/unstable）。平台的开发镜像基座是 Debian bookworm，所以 `apt-get install ttyd` 在那里必然失败；Ubuntu 系（noble/jammy）的 universe 里才有。上游 release 的二进制是静态链接的，随包分发既绕开了这个缺口，也绕开了下载源。

## Upgrading ttyd

1. 取新版本的两个资产（`ttyd.x86_64` / `ttyd.aarch64`）覆盖本目录同名文件，并用上游 `SHA256SUMS` 核对；
2. 更新上表（版本、哈希）；
3. **bump `devcontainer-feature.json` 的 `version`** —— 镜像侧靠 feature 版本号判断要不要重装。

## OS Support

任何 Linux 发行版（无包管理器依赖、无网络依赖）。`bash` 与 `coreutils`（`cp`/`chmod`）是仅有的要求。


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/songtielei/features/blob/main/src/web-terminal/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
