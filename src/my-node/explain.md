要求：编写安装node的install.sh
系统只要支持debian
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

### 3. 清理函数 `clean_up`
- 清理 `/var/lib/apt/lists/*`

### 4. 更新 shell 环境
- 生成 `/etc/profile.d/00-restore-env.sh`，确保 login shell 能继承 `PATH`

### 5. RC 文件更新函数 `updaterc`
- 如果 `UPDATE_RC=true`，则把需要的 nvm 初始化内容写入系统级 bash/zsh rc 文件

### 6. 安装 NVM 与 Node
- 如果 `${NVM_DIR}` 不存在，则创建目录、设置权限、执行 nvm 安装
- 如果已存在 nvm，则直接说明已安装，并对指定 `NODE_VERSION` 执行安装和 alias

### 7. npm 版本安装/更新
- 若 `NPM_VERSION` 不是 `none`，则尝试：
  - 读取当前 npm 版本
  - 检查所选 npm 版本对 Node 的要求
  - 若不兼容，则动态查找兼容版本并回退
  - 最后用 `npm install -g npm@...` 安装

### 8. pnpm 安装
- 若 `PNPM_VERSION` 不是 `none`，则直接用 npm 全局安装 `pnpm@$PNPM_VERSION`


### 9. 结束清理与权限修正
- 清理 npm/cache 及系统缓存
- 以用户权限执行 `nvm clear-cache`
- 修正 `${NVM_DIR}/versions` 的组写权限

---

## 重点说明
- `NVM_REPO_URL` 的作用是让 `nvm` 安装脚本来源可配置，当前默认仍是 `https://gitee.com/songtielei/nvm`