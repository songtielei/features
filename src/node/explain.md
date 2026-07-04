## 这段 install.sh 的执行流程

### 1. 环境变量初始化
- 先从输入的环境变量中读取 `VERSION`、`NPMVERSION`、`PNPMVERSION`、`NVMVERSION` 等值。
- 设置默认值：
  - `NODE_VERSION` 默认为 `lts`
  - `NPM_VERSION` 默认为 `lts`
  - `PNPM_VERSION` 默认为 `latest`
  - `NVM_VERSION` 默认为 `latest`
- `NVM_DIR` 默认为 `/usr/local/share/nvm`
- `INSTALL_YARN_USING_APT` 控制是否在 Debian 系统上用 apt 安装 Yarn
- `NVM_REPO_URL`、`YARN_APT_REPO_URL`、`YARN_APT_PUBKEY_URL` 把 URL 变成可配置变量

### 2. 运行前条件检查
- 要求脚本以 root 用户执行，否则报错退出
- 读取系统发行版信息 `/etc/os-release`
- 根据发行版判断 `ADJUSTED_ID` 为 `debian` 或 `rhel`
- 为 CentOS 7 做特殊修正，切换仓库到 `vault.centos.org`

### 3. 包管理器和安装命令配置
- 根据系统选择 `apt-get`、`microdnf`、`dnf` 或 `yum`
- 建立统一的 `INSTALL_CMD` 和 `PKG_MGR_CMD`

### 4. 清理函数 `clean_up`
- Debian 清理 `/var/lib/apt/lists/*`
- RHEL 清理缓存并移除 yarn repo 文件

### 5. 更新 shell 环境
- 生成 `/etc/profile.d/00-restore-env.sh`，确保 login shell 能继承 `PATH`

### 6. RC 文件更新函数 `updaterc`
- 如果 `UPDATE_RC=true`，则把需要的 nvm 初始化内容写入系统级 bash/zsh rc 文件

### 7. 包更新/安装辅助函数
- `pkg_mgr_update()`：根据平台决定是否执行 `apt-get update`、`dnf check-update` 或 `microdnf makecache`
- `check_packages()`：检查软件是否已安装，若未安装则调用包管理器安装

### 8. 版本解析函数 `find_version_from_git_tags()`
- 用 Git 远程 tag 列表自动解析版本
- 支持 `latest`、`lts`、`current`、或者用户指定的主版本号
- 通过 GitHub 仓库地址查 tag，并自动选择合适版本

### 9. Yarn 安装函数 `install_yarn()`
- Debian + `INSTALL_YARN_USING_APT=true` 时：
  - 导入 Yarn apt 公钥
  - 添加 Yarn apt 源
  - 用 apt 安装 yarn
- 否则：
  - 尝试用 nvm 里当前 Node 版本运行 corepack
  - 如果没有 yarn，则用 npm 全局安装 yarn

### 10. 依赖安装
- 安装 `curl`、`tar`、`gnupg2` 等基础工具
- 如果系统没有 `git`，也会安装

### 11. Node 版本处理
- 将 `none/lts/latest` 等语义版本转换为 nvm 可识别的值
- 调用 `find_version_from_git_tags` 解析 `NVM_VERSION`
- 生成一个安装 nvm 的 shell 片段 `nvm_install_snippet`
  - 它会从 `${NVM_REPO_URL}/raw/v${NVM_VERSION}/install.sh` 下载 nvm 安装脚本
  - 失败时回退到 GitHub release 的 latest 版本
- 这个安装片段以目标用户身份执行，确保 nvm 安装到正确用户目录

### 12. 安装 NVM 与 Node
- 如果 `${NVM_DIR}` 不存在，则创建目录、设置权限、执行 nvm 安装
- 如果已存在 nvm，则直接说明已安装，并对指定 `NODE_VERSION` 执行安装和 alias

### 13. Yarn 安装
- 如果指定了 Node 版本且不是 `none`，则调用 `install_yarn()`

### 14. 额外 Node 版本安装
- 如果 `ADDITIONAL_VERSIONS` 有值，循环安装这些版本
- 对每个额外版本也会调用 `install_yarn`

### 15. npm 版本安装/更新
- 若 `NPM_VERSION` 不是 `none`，则尝试：
  - 读取当前 npm 版本
  - 检查所选 npm 版本对 Node 的要求
  - 若不兼容，则动态查找兼容版本并回退
  - 最后用 `npm install -g npm@...` 安装

### 16. pnpm 安装
- 若 `PNPM_VERSION` 不是 `none`，则直接用 npm 全局安装 `pnpm@$PNPM_VERSION`

### 17. node-gyp 依赖检查
- 如果 `INSTALL_TOOLS_FOR_NODE_GYP=true`，则确认系统中有 `make`、`gcc`、`g++`、`python3`
- 缺失时会安装对应包

### 18. 结束清理与权限修正
- 清理 npm/cache 及系统缓存
- 以用户权限执行 `nvm clear-cache`
- 修正 `${NVM_DIR}/versions` 的组写权限

---

## 重点说明
- `NVM_REPO_URL` 的作用是让 `nvm` 安装脚本来源可配置，当前默认仍是 `https://github.com/nvm-sh/nvm`
- `find_version_from_git_tags` 负责解析 `nvm` 版本，可自动从 GitHub tag 里选出最新或指定版本
- 这整个脚本的目标是：
  1. 安装并配置 nvm
  2. 安装指定的 Node、npm、pnpm、yarn
  3. 保证系统兼容性和正确权限

如果你想，我可以继续解释脚本中某个具体函数或某个分支的详细执行过程。