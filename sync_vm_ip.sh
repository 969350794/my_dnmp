#!/bin/bash

# 加载环境变量
source "$(dirname "$0")/dotenv.sh" || {
    echo "[ERROR] 无法加载环境变量"
    exit 1
}

# 获取虚拟机的IP（假设主网卡为eth0或ens33，根据实际情况修改）
VM_IP=$(ip addr show | grep -E 'inet [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | grep -v '127.0.0.1' | awk '{print $2}' | cut -d'/' -f1 | head -n 1)

# 共享文件夹路径（根据虚拟机挂载的实际路径修改）
SHARED_DIR="${SRC_DIR}"

# 将IP写入文件（覆盖旧内容）
echo "$VM_IP" > "$SHARED_DIR/vm_ip.txt"

echo "[INFO] 虚拟机IP已写入文件：${SHARED_DIR}/vm_ip.txt"

# 赋予文件可读写权限（避免主机读取权限问题）
chmod 666 "${SHARED_DIR}/vm_ip.txt"