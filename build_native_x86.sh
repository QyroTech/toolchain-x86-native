#!/bin/bash
set -e

# 从项目根目录执行
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

TOTAL_STEPS=4
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

step() {
    local n=$1 desc=$2
    local pct=$((n * 100 / TOTAL_STEPS))
    local filled=$((pct / 5))
    local empty=$((20 - filled))
    local bar=$(printf '█%.0s' $(seq 1 $filled 2>/dev/null) ; seq 1 $empty 2>/dev/null | while read; do printf '░'; done)
    printf "\n${BOLD}${CYAN}[Step %d/%d]${NC} ${GREEN}[%s %3d%%]${NC} %s\n" "$n" "$TOTAL_STEPS" "$bar" "$pct" "$desc"
}

# 清理可能残留的同名容器
step 1 "清理旧容器"
sudo docker rm -f native_container_x86 2>/dev/null || true

# 准备专属工作目录（用户需自行将源码复制到该目录）
WORKSPACE_DIR="$HOME/native_x86_workspace"
if [ ! -d "$WORKSPACE_DIR" ]; then
    step 2 "创建专属工作目录"
    mkdir -p "$WORKSPACE_DIR"
    echo "已创建 $WORKSPACE_DIR，请将源码复制到该目录"
fi

# 构建镜像
step 3 "构建 Docker 镜像 (native-x86)"
sudo docker build -f Dockerfile.native -t native-x86 .

# 运行容器
step 4 "启动编译容器"
printf "\n${BOLD}${GREEN}✅ 构建完成 [100%%]，进入容器...${NC}\n\n"
sudo docker run -it --rm --name native_container_x86 --net=host -v ~/native_x86_workspace:/native_x86_workspace -w /native_x86_workspace native-x86 bash
