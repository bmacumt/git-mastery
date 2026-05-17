# 场景 10：Git LFS（大文件存储）

## 概述

Git 是为文本文件设计的版本控制系统。当你将大型二进制文件（如图片、视频、设计稿、数据集）放入 Git 仓库时，仓库体积会迅速膨胀，克隆和拉取变得非常缓慢。

**Git LFS（Large File Storage）** 是 Git 的一个扩展，专门用于解决大文件管理问题。

---

## 一、为什么需要 Git LFS？

### 1.1 问题：仓库膨胀

Git 存储每个文件的**完整内容**（而非差异），每次修改大文件都会增加仓库体积：

```
提交 1: 添加 game.psd (50 MB)     → 仓库 +50 MB
提交 2: 修改 game.psd (51 MB)     → 仓库 +51 MB（不是 +1 MB！）
提交 3: 再次修改 game.psd (52 MB) → 仓库 +52 MB
                                       总计: 153 MB（仅仅一个文件！）
```

即使删除文件，历史记录中仍然保存着所有版本。仓库只会增长，不会缩小。

### 1.2 解决方案：Git LFS

Git LFS 的核心思想：

- **指针文件**：在 Git 仓库中只存储一个很小的文本文件（约 100 字节），包含实际文件的哈希值和大小
- **实际文件**：大文件本身存储在 LFS 服务器上（可以是 GitHub、GitLab 的 LFS 服务，或自建服务器）
- **按需下载**：克隆仓库时，默认只下载指针文件；检出时才下载实际文件

```
Git 仓库中（指针文件）：
  version https://git-lfs.github.com/spec/v1
  oid sha256:4d7a214614ab2935c943f9e0ff69d22eadbb8f32b1258daaa5e2ca24d17e2393
  size 52428800

LFS 服务器中（实际文件）：
  game.psd (50 MB 的真实二进制内容)
```

---

## 二、安装和初始化

### 2.1 安装 Git LFS

```bash
# macOS
brew install git-lfs

# Ubuntu / Debian
sudo apt-get install git-lfs

# Windows（Git for Windows 通常已内置）
# 或从 https://git-lfs.github.com/ 下载安装

# 安装后，每个用户只需执行一次：
git lfs install
```

`git lfs install` 会在你的全局 Git 配置中安装 LFS 的 clean 和 smudge 过滤器，以及 pre-push 钩子。

### 2.2 在仓库中初始化

```bash
cd your-repo
git lfs install
```

这会在当前仓库的 `.git/config` 中设置 LFS 过滤器。

---

## 三、追踪大文件

### 3.1 使用 .gitattributes 追踪

```bash
# 追踪所有 .png 文件
git lfs track "*.png"

# 追踪所有 .psd 文件
git lfs track "*.psd"

# 追踪特定目录下的文件
git lfs track "assets/videos/**"

# 追踪所有大于 10MB 的文件（需要手动配置）
# 注意：LFS 不直接支持按大小追踪，但可以按模式追踪
```

每次执行 `git lfs track` 都会更新 `.gitattributes` 文件：

```gitattributes
*.png filter=lfs diff=lfs merge=lfs -text
*.psd filter=lfs diff=lfs merge=lfs -text
assets/videos/** filter=lfs diff=lfs merge=lfs -text
```

### 3.2 .gitattributes 文件说明

`.gitattributes` 文件**必须提交到仓库中**，这样所有协作者才能正确处理 LFS 文件。

```bash
# 查看当前追踪的文件类型
git lfs track

# 查看 LFS 状态
git lfs ls-files
```

---

## 四、日常工作流

### 4.1 添加大文件

```bash
# 1. 设置追踪
git lfs track "*.zip"

# 2. 提交 .gitattributes（重要！必须先提交）
git add .gitattributes
git commit -m "chore: configure LFS tracking for zip files"

# 3. 添加大文件（自动通过 LFS 处理）
cp ~/downloads/dataset.zip .
git add dataset.zip
git commit -m "data: add dataset"

# 4. 查看 LFS 指针文件
git show HEAD:dataset.zip
```

### 4.2 克隆 LFS 仓库

```bash
# 普通克隆（自动下载 LFS 文件）
git clone https://github.com/user/repo.git

# 只下载指针文件，不下载实际内容（节省带宽）
GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/user/repo.git

# 之后再按需下载特定文件
git lfs pull --include="path/to/large-file.zip"
```

---

## 五、迁移已有文件到 LFS

如果仓库中已经有大文件，可以使用 `git lfs migrate` 将它们迁移到 LFS：

### 5.1 基本迁移

```bash
# 将所有 .png 文件迁移到 LFS（包括历史）
git lfs migrate import --include="*.png"

# 迁移多种类型
git lfs migrate import --include="*.png,*.psd,*.zip"

# 只迁移主分支上的文件
git lfs migrate import --include="*.png" --include-ref=main
```

### 5.2 迁移的注意事项

- 迁移会**重写提交历史**（因为文件内容被替换为指针）
- 如果已推送到远程，迁移后需要 `git push --force`
- 团队成员需要重新克隆仓库
- 建议在仓库早期就配置好 LFS

### 5.3 查看迁移信息

```bash
# 查看哪些文件占用空间最大
git lfs migrate info

# 查看迁移会影响哪些文件
git lfs migrate info --include="*.png"
```

---

## 六、LFS 锁定（Locking）

对于二进制文件（如 Photoshop、Word 文件），无法进行文本合并。LFS 提供文件锁定机制：

```bash
# 锁定一个文件
git lfs lock design.psd

# 查看所有锁定
git lfs locks

# 解锁文件
git lfs unlock design.psd

# 强制解锁别人的锁（需要权限）
git lfs unlock design.psd --force
```

锁定后，其他人无法修改该文件（会在 push 时被拒绝），避免了二进制文件的合并冲突。

---

## 七、LFS 存储和配额

### GitHub LFS 配额

| 计划 | 存储空间 | 带宽 |
|------|----------|------|
| Free | 1 GB | 1 GB/月 |
| Pro | 2 GB | 2 GB/月 |
| Team | 50 GB | 50 GB/月 |

### 管理 LFS 存储

```bash
# 查看 LFS 存储使用情况
git lfs env

# 清理本地 LFS 缓存
git lfs prune

# 查看 LFS 对象列表
git lfs ls-files --all
```

---

## 八、常见问题

### Q1：提交后发现文件没有走 LFS？

```bash
# 迁移已提交的文件到 LFS
git lfs migrate import --include="*.png"
```

### Q2：如何验证文件是否在 LFS 中？

```bash
# 查看文件内容，如果是 LFS 指针则会显示 version https://git-lfs...
cat file.png | head -n 1

# 或者使用 file 命令检查
git lfs ls-files
```

### Q3：LFS 文件下载失败怎么办？

```bash
# 重新下载所有 LFS 文件
git lfs fetch --all
git lfs checkout
```

---

## 九、本场景练习

本场景将通过以下练习帮助你掌握 Git LFS：

1. 安装并初始化 Git LFS
2. 追踪 .png、.zip、.psd 文件
3. 添加大文件并检查指针
4. 克隆并验证 LFS 文件下载
5. 迁移已有文件到 LFS

---

## 十、参考资料

- [Git LFS 官方文档](https://git-lfs.github.com/)
- [Git LFS Wiki](https://github.com/git-lfs/git-lfs/wiki)
- [GitHub LFS 指南](https://docs.github.com/en/repositories/working-with-files/managing-large-files)
