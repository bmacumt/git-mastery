# 快速开始

## 第一步：检查环境

打开 Git Bash，运行以下命令确认环境就绪：

```bash
git --version        # 需要 2.30 以上版本
bash --version       # 确认 bash 可用
```

## 第二步：配置 Git（如果还没配置）

```bash
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
git config --global core.autocrlf input    # Windows 推荐设置
```

## 第三步：开始学习

### 推荐路径（按顺序学习）

```bash
# 从第一个场景开始
cd scenarios/01-basics/
bash setup.sh
cat README.md
```

每个场景都是独立的，完成一个后运行 `bash cleanup.sh` 清理，再进入下一个。

### 跳跃学习（有经验可直接跳到感兴趣的场景）

如果你已经熟悉某些主题，可以直接跳到对应的场景目录。每个场景的 README 都是自包含的。

## 场景执行流程

每个场景都遵循相同的流程：

```
bash setup.sh     → 初始化场景环境（创建 Git 仓库、提交等）
阅读 README.md    → 理解概念和操作步骤
动手操作          → 跟随 README 中的命令逐步执行
bash exercises.sh → 运行练习脚本（可选，用于验证理解）
bash cleanup.sh   → 清理环境
```

## 遇到问题？

1. 查看文档目录 `docs/` 中的相关资料
2. 特别是 [常见问题与陷阱](docs/05-常见问题与陷阱.md)
3. 如果脚本执行出错，尝试 `bash cleanup.sh` 后重新 `bash setup.sh`

## 时间规划

| 阶段 | 场景 | 总计 |
|------|------|------|
| 入门 | 01-04 | ~3.5 小时 |
| 进阶 | 05-08 | ~3 小时 |
| 高级 | 09-12 | ~2.5 小时 |
| 实践 | 13-17 | ~3 小时 |
| **总计** | | **~12 小时** |

建议每天学习 1-2 个场景，一到两周完成全部内容。
