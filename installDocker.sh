#!/bin/bash

#判断是否已经安装了docker
if command -v docker &> /dev/null; then
    echo "Docker已安装，请勿重复安装。"
    exit 0
fi

echo "开始安装Docker..."

echo "步骤1: 移除旧版本docker"
sudo dnf remove docker \
                  docker-client \
                  docker-client-latest \
                  docker-common \
                  docker-latest \
                  docker-latest-logrotate \
                  docker-logrotate \
                  docker-engine

echo "步骤2: 安装dnf-plugins-core"
sudo dnf -y install dnf-plugins-core

echo "步骤3: 添加阿里云Docker仓库"
sudo dnf config-manager --add-repo http://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo

echo "步骤4: 安装Docker引擎和相关组件"
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
exit

echo "步骤5: 创建Docker配置目录"
if [ ! -d "/etc/docker" ]; then
    echo "目录 /etc/docker 不存在，正在创建..."
    sudo mkdir -p /etc/docker
else
    echo "目录 /etc/docker 已存在，跳过创建步骤"
fi

echo "步骤6: 配置Docker镜像加速器"
sudo tee /etc/docker/daemon.json <<-'EOF'
{
    "registry-mirrors": [
        "https://dockercf.jsdelivr.fyi",
        "https://docker.jsdelivr.fyi",
        "https://dockertest.jsdelivr.fyi",
        "https://docker.m.daocloud.io",
        "https://docker.nju.edu.cn",
        "https://mirror.iscas.ac.cn",
        "https://dc.j8.work",
        "https://gst6rzl9.mirror.aliyuncs.com",
        "http://mirrors.ustc.edu.cn/",
        "https://mirrors.tuna.tsinghua.edu.cn/",
        "http://mirrors.sohu.com/",
        "https://docker.xuanyuan.me/",
        "https://docker.1ms.run",
        "https://hub.rat.dev"
    ],
    "insecure-registries": [
        "docker.mirrors.ustc.edu.cn"
    ],
    "debug": true,
    "experimental": false
}
EOF

echo "步骤7: 启动Docker服务"
sudo systemctl start docker

echo "步骤8: 设置Docker开机自启"
sudo systemctl enable docker

echo "Docker安装和配置完成！"
