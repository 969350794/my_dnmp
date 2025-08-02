#!/bin/bash

# 同步nginx配置文件

# 加载环境变量
source "$(dirname "$0")/dotenv.sh" || {
    echo "[ERROR] 无法加载环境变量"
    exit 1
}

# 输出时间
echo "$(date +'%Y-%m-%d %H:%M:%S') 同步nginx配置文件"

# 检查rsync是否安装
if ! command -v rsync &> /dev/null; then
    echo "[ERROR] rsync 未安装"
    exit 1
fi

# 检查docker nginx是否运行
if ! docker ps | grep -q "nginx-dev"; then
    echo "[ERROR] nginx-dev 容器未运行"
    exit 1
fi

# 检查docker内的nginx-dev容器是否存在/etc/nginx目录
if ! docker exec nginx-dev test -d /etc/nginx; then
    echo "[ERROR] nginx-dev 容器中不存在 /etc/nginx 目录"
    exit 1
fi

# 同步docker数据到物理机,虽然可以使用docker cp命令，但是如果有多个虚拟机服务器，则使用docker cp命令会很麻烦
# 如果nginx在docker容器中，则使用以下命令
# 示例：将nginx容器内的/etc/nginx复制到宿主机的/tmp/nginx-tmp目录
docker cp nginx-dev:/etc/nginx /tmp/nginx-tmp

# 场景 A：从远程 nginx 服务器直接同步到物理机（推荐，适用于 nginx 在独立服务器 / 虚拟机）
# 语法：rsync -avz [源机器用户]@[源机器IP]:[源路径] [物理机目标路径]
# -a：归档模式（递归同步并保留文件权限、时间等属性）。
# -v：显示同步过程（ verbose）。
# -z：传输时压缩数据（节省带宽）。
# 执行后会提示输入源机器用户（如 root）的密码，验证通过后开始同步。
#rsync -avz root@192.168.1.100:/etc/nginx /opt/nginx-sync

# 场景 B：从 Docker 宿主机同步到物理机（适用于 nginx 在容器中）
# 如果宿主机和物理机是同一台机器，直接同步宿主机的临时目录：
# 同步宿主机的/tmp/nginx-tmp到物理机的/opt/nginx-sync
# 使用--copy-links选项将符号链接替换为实际文件内容
# 使用--exclude排除可能引起问题的目录
rsync -avz --copy-links --exclude=modules /tmp/nginx-tmp/ ${NGINX_DIR}/

# 如果宿主机和物理机是不同机器，先确保宿主机与物理机能 SSH 通信，再执行：
# 从宿主机同步到物理机（在物理机上执行）
#rsync -avz root@宿主机IP:/tmp/nginx-tmp /opt/nginx-sync
