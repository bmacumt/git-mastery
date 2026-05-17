#!/usr/bin/env bash
# ============================================================
# shared/simulate-team.sh — 多人协作模拟引擎
# 在本地创建 alice/bob/carol 三个独立克隆，模拟团队协作
# ============================================================

# source 此文件后可使用以下函数：
#   setup_team "场景名"        — 初始化团队环境
#   as_alice "命令"            — 以 alice 身份执行命令
#   as_bob "命令"              — 以 bob 身份执行命令
#   as_carol "命令"            — 以 carol 身份执行命令
#   team_cd "角色"             — 切换到角色的仓库目录

GIT_MASTERY_TMP="/tmp/git-mastery"

# --- 设置团队环境 ---
# 创建裸仓库（模拟远程服务器）+ 三个克隆
setup_team() {
    local scenario="$1"
    local base="$GIT_MASTERY_TMP/$scenario"

    # 清理旧数据
    rm -rf "$base"
    mkdir -p "$base"

    # 创建裸仓库作为"远程服务器"
    git init --bare "$base/origin.git" --quiet

    # 初始化裸仓库的默认分支为 main
    git -C "$base/origin.git" symbolic-ref HEAD refs/heads/main

    # 创建 alice 的克隆
    git clone "$base/origin.git" "$base/alice" --quiet
    cd "$base/alice"
    git config user.name "Alice"
    git config user.email "alice@company.com"

    # alice 创建初始提交并推送
    echo "# TaskFlow" > README.md
    echo "node_modules/" > .gitignore
    git add .
    git commit -m "chore: 初始化项目" --quiet
    git branch -M main
    git push -u origin main --quiet 2>/dev/null

    # 创建 bob 的克隆
    git clone "$base/origin.git" "$base/bob" --quiet
    cd "$base/bob"
    git config user.name "Bob"
    git config user.email "bob@company.com"

    # 创建 carol 的克隆
    git clone "$base/origin.git" "$base/carol" --quiet
    cd "$base/carol"
    git config user.name "Carol"
    git config user.email "carol@company.com"

    log_info "团队环境已就绪:"
    log_info "  Alice (开发者) — $base/alice"
    log_info "  Bob   (审查者) — $base/bob"
    log_info "  Carol (维护者) — $base/carol"
    log_info "  远程仓库       — $base/origin.git"
}

# --- 以指定角色执行命令 ---
as_alice() {
    local scenario="$1"
    shift
    local base="$GIT_MASTERY_TMP/$scenario"
    (cd "$base/alice" && "$@")
}

as_bob() {
    local scenario="$1"
    shift
    local base="$GIT_MASTERY_TMP/$scenario"
    (cd "$base/bob" && "$@")
}

as_carol() {
    local scenario="$1"
    shift
    local base="$GIT_MASTERY_TMP/$scenario"
    (cd "$base/carol" && "$@")
}

# --- 切换到角色目录 ---
alice_dir() { echo "$GIT_MASTERY_TMP/$1/alice"; }
bob_dir()   { echo "$GIT_MASTERY_TMP/$1/bob"; }
carol_dir() { echo "$GIT_MASTERY_TMP/$1/carol"; }

# --- 模拟 alice 提交并推送 ---
alice_push() {
    local scenario="$1"
    local file="$2"
    local content="$3"
    local message="$4"
    local base="$GIT_MASTERY_TMP/$scenario"

    cd "$base/alice"
    echo "$content" > "$file"
    git add "$file"
    git commit -m "$message" --quiet
    git push origin main --quiet 2>/dev/null
    log_info "Alice 推送了: $message"
}

# --- 模拟 bob 拉取并查看 ---
bob_pull() {
    local scenario="$1"
    local base="$GIT_MASTERY_TMP/$scenario"

    cd "$base/bob"
    git pull origin main --quiet 2>/dev/null
    log_info "Bob 拉取了最新代码"
}
