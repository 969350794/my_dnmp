FROM mysql:5.7.44

ARG TZ
ARG MYSQL57_VERSION

#换源

# 安装时区工具（CentOS使用yum）
RUN yum install -y tzdata && \
    # 删除默认时区链接
    rm -f /etc/localtime && \
    # 配置目标时区（如Asia/Shanghai）
    ln -s /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    # 清理缓存减少镜像体积
    yum clean all

# 显式设置环境变量（可选）
ENV TZ=${TZ}