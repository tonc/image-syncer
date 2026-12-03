# image-syncer

借助 [image-syncer](https://github.com/AliyunContainerService/image-syncer) 将 `source.list` 中的 Docker 镜像定期同步到 CNB 容器镜像仓库（`docker.cnb.cool/tonc5/img/`）。

## 工作流程

1. `.github/workflows/image-sync.yml` 在以下情况触发同步：
   - 手动触发（`workflow_dispatch`）
   - 定时任务：每 4 小时执行一次
   - 推送 `main` 分支且修改了 `source.list`
2. `gen_images.sh` 读取 `source.list`，生成 `images.yaml`（源镜像 → 目标镜像的映射）。
3. 下载 image-syncer v1.5.5，按 `images.yaml` 并行同步镜像。

## 文件说明

| 文件 | 用途 |
| --- | --- |
| `source.list` | 待同步的镜像列表，每行一个镜像，支持 `镜像:标签`、`命名空间/镜像:标签` 或完整仓库地址 |
| `gen_images.sh` | 根据 `source.list` 生成 `images.yaml`，目标地址统一加前缀 `docker.cnb.cool/tonc5/img/` |
| `images.yaml` | 生成物：image-syncer 使用的映射文件，由脚本自动生成，无需手动编辑 |
| `auth.yaml` | 各镜像仓库的认证信息，密码通过环境变量注入 |
| `.github/workflows/image-sync.yml` | GitHub Actions 定时 / 手动同步流程 |

## 映射规则

- 左侧为原始镜像地址（拉取源），保持不变；右侧为目标地址，加上前缀 `docker.cnb.cool/tonc5/img/`。
- 源镜像名中包含多个 `/` 时（例如 `registry.cn-shanghai.aliyuncs.com/zhinian-software/xianyu-scheduler:latest`），目标名只保留最后一个 `/`：`zhinian-software/xianyu-scheduler:latest`。
- 每行首尾空白会被去掉，空行自动忽略。

示例：

```yaml
"xkand/dind:latest": "docker.cnb.cool/tonc5/img/xkand/dind:latest"
"registry.cn-shanghai.aliyuncs.com/zhinian-software/xianyu-scheduler:latest": "docker.cnb.cool/tonc5/img/zhinian-software/xianyu-scheduler:latest"
```

## 本地使用

需要 Bash 和 image-syncer 二进制文件：

```bash
# 1. 生成映射文件
chmod +x gen_images.sh
./gen_images.sh

# 2. 设置认证环境变量（按需）
export DOCKER_USER=...
export DOCKER_PASS=...
export GHCR_USER=...
export GHCR_PASS=...
export CNB_USER=...
export CNB_PASS=...

# 3. 执行同步
./image-syncer --auth ./auth.yaml --images ./images.yaml --os linux --arch amd64 --proc 8 --retries 3
```

- `--os` / `--arch`：只同步指定平台和架构的镜像（此处为 `linux/amd64`）
- `--proc`：并发数
- `--retries`：失败重试次数

## GitHub Actions 配置

在仓库 **Settings → Secrets and variables → Actions** 中添加以下 Secret：

| Secret | 说明 |
| --- | --- |
| `DOCKER_USER` / `DOCKER_PASS` | Docker Hub 账号密码（`docker.io`） |
| `GHCR_USER` / `GHCR_PASS` | GitHub Container Registry 账号密码（`ghcr.io`） |
| `CNB_USER` / `CNB_PASS` | CNB 镜像仓库账号密码（`docker.cnb.cool`） |

`auth.yaml` 中为 `docker.cnb.cool` 配置了 `insecure: true`。

## 添加或删除镜像

编辑 `source.list`，每行一个镜像地址，提交并推送到 `main` 分支即可触发同步；也可以在工作流页面手动点击 **Run workflow** 立即执行。
