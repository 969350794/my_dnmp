#!/bin/bash

# ==================================================
# 常用功能函数库
# 注意：本文件只包含函数定义，不包含实际执行逻辑
# ==================================================

# 检查并处理目录
check_and_handle_dir() {
    local dir_path=$1
    local dir_desc=$2

    if [ -d "$dir_path" ]; then
        if [ "$(ls -A $dir_path)" ]; then
            echo "$dir_desc目录已存在且不为空: $dir_path"
            echo "请确认是否删除现有内容 (y/n):"
            read -r response
            if [ "$response" = "y" ]; then
                rm -rf "$dir_path"/*
                echo "$dir_desc目录内容已清空"
            else
                echo "操作已取消"
                return 1
            fi
        else
            echo "$dir_desc目录已存在但为空: $dir_path"
        fi
    else
        mkdir -p "$dir_path"
        echo "$dir_desc目录不存在，已创建: $dir_path"
    fi
    return 0
}

# 执行备份操作
perform_backup() {
    local src_dir=$1
    local backup_root=$2

    local backup_dir="$backup_root/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir" &&
    # 使用find命令排除bak目录
    find "$src_dir" -mindepth 1 -maxdepth 1 -not -path "$backup_root" -exec cp -r {} "$backup_dir" \; && {
        echo "[SUCCESS] 已备份目录到: $backup_dir"
        return 0
    } || {
        echo "[ERROR] 备份失败"
        return 1
    }
}

# 检查目录状态
# 参数1: 目录路径
# 参数2: 目录描述（用于显示）
check_dir_status() {
    local dir_path=$1
    local dir_desc=$2
    if [ -d "$dir_path" ]; then
        if [ "$(ls -A $dir_path)" ]; then
            echo "[WARNING] $dir_desc目录不为空: $dir_path"
            echo "请手动处理该目录后再运行脚本"
            return 1
        else
            echo "[INFO] $dir_desc目录存在且为空: $dir_path"
            return 0
        fi
    else
        echo "[WARNING] $dir_desc目录不存在: ${dir_path}"
        echo "请手动创建该目录后再运行脚本"
        return 1
    fi
}

# 检查端口是否被占用
# 参数1: 端口号
check_port_used() {
    local port=$1

    # 优先使用ss命令，其次使用netstat
    if command -v ss &>/dev/null; then
        if ss -tuln | grep -q ":${port} "; then
            echo "[WARNING] 端口 ${port} 已被占用 (通过ss检测)"
            return 1
        fi
    elif command -v netstat &>/dev/null; then
        if netstat -tuln | grep -q ":${port} "; then
            echo "[WARNING] 端口 ${port} 已被占用 (通过netstat检测)"
            return 1
        fi
    else
        echo "[WARNING] 无法检测端口状态（缺少ss和netstat命令）"
        echo "[ACTION] 请安装检测工具:"
        echo "  - Debian/Ubuntu: sudo apt install net-tools 或 iproute2"
        echo "  - RHEL/CentOS: sudo yum install net-tools"
        return 2
    fi

    echo "[OK] 端口 ${port} 可用"
    return 0
}