#!/bin/bash

# ====================== 初始化检查 ======================
# 加载环境变量
source "$(dirname "$0")/dotenv.sh" || {
    echo "[ERROR] 无法加载环境变量"
    exit 1
}

source "$(dirname "$0")/functions.sh" || {
    echo "[ERROR] 无法加载函数库"
    exit 1
}

# ====================== 容器启动命令定义 ======================
# 定义所有容器启动命令变量（集中管理，便于维护）
NGINX_START_CMD="docker run -d -p ${NGINX_HOST_PORT}:80 --name tmp_nginx nginx:${NGINX_VERSION}"
MYSQL57_START_CMD="docker run -d -p ${MYSQL57_HOST_PORT}:3306 -e MYSQL_ROOT_PASSWORD=${MYSQL57_ROOT_PASSWORD} --name tmp_mysql57 mysql:${MYSQL57_VERSION}"
PHP84_START_CMD="docker run -d -p ${PHP84_HOST_PORT}:9000 --name tmp_php84 php:${PHP84_VERSION}"
PHP70_START_CMD="docker run -d -p ${PHP70_HOST_PORT}:9000 --name tmp_php70 php:${PHP70_VERSION}"
REDIS_START_CMD="docker run -d --name tmp_redis -p ${REDIS_HOST_PORT}:6379 redis:${REDIS_VERSION} redis-server /usr/local/etc/redis/redis.conf"

# 打印分隔线
echo "========================================"
echo "== 开始执行容器初始化检测脚本 =="
echo "========================================"

# 判断docker服务是否启动
if ! docker info >/dev/null 2>&1; then
    echo "[ERROR] Docker服务未启动"
    exit 1
fi

# ====================== 容器状态检查 ======================
echo "[INFO] 正在检查容器状态..."

# 定义需要检查的容器数组（使用实际临时容器名称）
declare -A CONTAINER_CHECKS=(
    ["Nginx"]="tmp_nginx"
    ["MySQL57"]="tmp_mysql57"
    ["PHP70"]="tmp_php70"
    ["PHP84"]="tmp_php84"
    ["Redis"]="tmp_redis"
)

# 检查容器是否已运行
for desc in "${!CONTAINER_CHECKS[@]}"; do
    container_name=${CONTAINER_CHECKS[$desc]}
    if docker ps -a --filter "name=${container_name}" | grep "${container_name}" ; then
        echo "[INFO] docker ps -a --filter 'name=${container_name}' | grep '${container_name}' "
        echo "[WARNING] ${desc}临时容器(${container_name})已经在运行中"
        echo "[WARNING] 请先停止并删除已存在的临时容器后再运行此脚本"
        exit 1
    fi
done

echo "[SUCCESS] 没有检测到冲突的临时容器运行"

# ====================== 目录状态检查 ======================
echo "[INFO] 正在检查目录状态..."

# 定义需要检查的目录数组
declare -A DIR_CHECKS=(
    ["Nginx日志"]="${NGINX_LOG_DIR}"
    ["Nginx配置"]="${NGINX_CONF_DIR}"
    ["MySQL57日志"]="${MYSQL57_LOG_DIR}"
    ["MySQL57配置"]="${MYSQL57_CONF_DIR}"
    ["MySQL57数据"]="${MYSQL57_DATA_DIR}"
    ["PHP84配置"]="${PHP84_CONF_DIR}"
    ["PHP84日志"]="${PHP84_LOG_DIR}"
    ["PHP70配置"]="${PHP70_CONF_DIR}"
    ["PHP70日志"]="${PHP70_LOG_DIR}"
)

# 执行目录检查.
# ! 在这里表示"获取数组的键而非值"
# [@] 表示获取所有元素（对于关联数组就是所有键）
# 组合起来就是：获取 DIR_CHECKS 关联数组中的所有键名
for desc in "${!DIR_CHECKS[@]}"; do
  #输出目录路径
  echo "[INFO] 检查目录: ${desc} ${DIR_CHECKS[$desc]}"
  check_dir_status "${DIR_CHECKS[$desc]}" "$desc" || exit 1
done

echo "[SUCCESS] 所有目录检查通过"

# ====================== Nginx容器处理 ======================
echo "[INFO] 正在启动临时Nginx容器..."
echo "[DEBUG] 执行命令: ${NGINX_START_CMD}"
eval "${NGINX_START_CMD}"

if docker ps --filter "name=tmp_nginx" --format "{{.Status}}" | grep -q "Up"; then
    echo "[SUCCESS] Nginx容器启动成功"
else
    echo "[ERROR] Nginx容器启动失败"
    docker logs tmp_nginx
    exit 1
fi

# 复制Nginx配置文件
echo "[INFO] 正在复制Nginx配置文件..."
if ! docker exec tmp_nginx [ -f /etc/nginx/conf.d/default.conf ]; then
    echo "[ERROR] tmp_nginx容器中缺少Nginx配置文件"
    exit 1
fi
docker cp tmp_nginx:/etc/nginx/conf.d/default.conf "${NGINX_CONF_DIR}/default.conf"
echo "[SUCCESS] Nginx配置文件复制完成"

# 清理临时Nginx容器
echo "[INFO] 正在清理临时Nginx容器..."
docker rm -f tmp_nginx
echo "[SUCCESS] 临时Nginx容器已清理"

# ====================== MySQL容器处理 ======================
echo "[INFO] 正在复制MySQL配置文件..."
if [ ! -f ./services/mysql57/mysql.cnf ]; then
    echo "[ERROR] 缺少MySQL配置文件"
    exit 1
fi
cp ./services/mysql57/mysql.cnf "${MYSQL57_CONF_DIR}/mysql.cnf"
echo "[SUCCESS] MySQL配置文件复制完成"

echo "[INFO] 正在启动临时MySQL容器..."
echo "[DEBUG] 执行命令: ${MYSQL57_START_CMD}"
eval "${MYSQL57_START_CMD}"

if docker ps --filter "name=tmp_mysql57" --format "{{.Status}}" | grep -q "Up"; then
    echo "[SUCCESS] MySQL57容器启动成功"
else
    echo "[ERROR] MySQL57容器启动失败"
    docker logs tmp_mysql57
    exit 1
fi

# 清理临时MySQL容器
echo "[INFO] 停止并删除临时MySQL容器..."
docker rm -f tmp_mysql57
echo "[SUCCESS] MySQL临时容器已清理"

# ====================== PHP84容器处理 ======================
echo "[INFO] 正在启动临时PHP84容器..."
echo "[DEBUG] 执行命令: ${PHP84_START_CMD}"
eval "${PHP84_START_CMD}"

if docker ps --filter "name=tmp_php84" --format "{{.Status}}" | grep -q "Up"; then
    echo "[SUCCESS] PHP84容器启动成功"
else
    echo "[ERROR] PHP84容器启动失败"
    docker logs tmp_php84
    exit 1
fi

# 复制PHP配置文件
echo "[INFO] 正在复制PHP配置文件..."
if ! docker exec tmp_php84 [ -f /usr/local/etc/php-fpm.d/www.conf ]; then
    echo "[ERROR] tmp_php容器中缺少PHP配置文件"
    exit 1
fi

if ! docker exec tmp_php84 [ -f /usr/local/etc/php/php.ini-production ]; then
    echo "[ERROR] 缺少PHP配置文件"
    exit 1
fi

docker cp tmp_php84:/usr/local/etc/php-fpm.d/www.conf "${PHP84_CONF_DIR}/www.conf"
docker cp tmp_php84:/usr/local/etc/php/php.ini-production "${PHP84_CONF_DIR}/php.ini"
echo "[SUCCESS] PHP配置文件复制完成"

# 清理临时PHP容器
echo "[INFO] 正在清理临时PHP容器..."
docker rm -f tmp_php84
echo "[SUCCESS] 临时PHP容器已清理"

# ====================== PHP70容器处理 ======================
echo "[INFO] 正在启动临时PHP70容器..."
echo "[DEBUG] 执行命令: ${PHP70_START_CMD}"
eval "${PHP70_START_CMD}"

if docker ps --filter "name=tmp_php70" --format "{{.Status}}" | grep -q "Up"; then
    echo "[SUCCESS] php70容器启动成功"
else
    echo "[ERROR] php70容器启动失败"
    docker logs tmp_php70
    exit 1
fi

# 复制PHP配置文件
echo "[INFO] 正在复制PHP配置文件..."
if ! docker exec tmp_php70 [ -f /usr/local/etc/php-fpm.d/www.conf ]; then
    echo "[ERROR] tmp_php70容器中缺少PHP配置文件"
    exit 1
fi

if ! docker exec tmp_php70 [ -f /usr/local/etc/php/php.ini-production ]; then
    echo "[ERROR] 缺少php70配置文件"
    exit 1
fi

docker cp tmp_php70:/usr/local/etc/php-fpm.d/www.conf "${PHP70_CONF_DIR}/www.conf"
docker cp tmp_php70:/usr/local/etc/php/php.ini-production "${PHP70_CONF_DIR}/php.ini"
echo "[SUCCESS] PHP配置文件复制完成"

# 清理临时PHP容器
echo "[INFO] 正在清理临时php70容器..."
docker rm -f tmp_php70
echo "[SUCCESS] 临时php70容器已清理"

# ====================== Redis容器处理 ======================
echo "[INFO] 正在复制Redis配置文件..."
if [ ! -f ./services/redis/redis.conf ]; then
    echo "[ERROR] 缺少Redis配置文件"
    exit 1
fi
cp ./services/redis/redis.conf "${REDIS_CONF_DIR}/redis.conf"
echo "[SUCCESS] Redis配置文件复制完成"

echo "[INFO] 正在启动临时Redis容器..."
echo "[DEBUG] 执行命令: ${REDIS_START_CMD}"
eval "${REDIS_START_CMD}"

if docker ps --filter "name=tmp_redis" --format "{{.Status}}" | grep -q "Up"; then
    echo "[SUCCESS] Redis容器启动成功"
else
    echo "[ERROR] Redis容器启动失败"
    docker logs tmp_redis
    exit 1
fi

# 清理临时Redis容器
echo "[INFO] 正在清理临时Redis容器..."
docker rm -f tmp_redis
echo "[SUCCESS] 临时Redis容器已清理"

# ====================== 脚本结束 ======================
echo "========================================"
echo "== 所有容器初始化完成！ =="
echo "========================================"

exit 0
