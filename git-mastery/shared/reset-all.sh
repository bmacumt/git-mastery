#!/usr/bin/env bash
# ============================================================
# shared/reset-all.sh — 全局重置，清理所有场景数据
# ============================================================

GIT_MASTERY_TMP="/tmp/git-mastery"

echo "⚠️  此操作将删除所有场景数据（/tmp/git-mastery/ 下的所有内容）"
read -r -p "确认清理？(y/N): " confirm

if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
    rm -rf "$GIT_MASTERY_TMP"
    echo "✅ 所有场景数据已清理"
else
    echo "已取消"
fi
