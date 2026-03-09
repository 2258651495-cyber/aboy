#!/bin/bash

# aboy 项目部署脚本
# 用法: ./scripts/deploy.sh [环境]
# 环境: staging (默认), production

set -e  # 遇到错误时退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 显示帮助
show_help() {
    echo "aboy 项目部署脚本"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  staging     部署到测试环境 (默认)"
    echo "  production  部署到生产环境"
    echo "  help        显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0               # 部署到测试环境"
    echo "  $0 production    # 部署到生产环境"
}

# 检查部署前提条件
check_prerequisites() {
    log_info "检查部署前提条件..."
    
    # 检查是否在项目根目录
    if [[ ! -f "README.md" ]]; then
        log_error "未在项目根目录"
        exit 1
    fi
    
    # 检查Git状态
    if ! git status &> /dev/null; then
        log_error "当前目录不是Git仓库"
        exit 1
    fi
    
    # 检查是否有未提交的更改
    if [[ -n $(git status --porcelain) ]]; then
        log_warning "有未提交的更改，建议先提交"
        read -p "是否继续部署? (y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "部署取消"
            exit 0
        fi
    fi
    
    # 检查Python环境
    if ! command -v python3 &> /dev/null; then
        log_error "Python3 未安装"
        exit 1
    fi
    
    log_success "前提条件检查通过"
}

# 运行测试
run_tests() {
    log_info "运行测试..."
    
    # 激活虚拟环境（如果存在）
    if [[ -f "venv/bin/activate" ]]; then
        source venv/bin/activate
    fi
    
    # 运行测试
    if python -m pytest tests/ -v --cov=src --cov-report=html; then
        log_success "测试通过"
        
        # 显示测试覆盖率
        coverage=$(python -m pytest --cov=src --cov-report=term-missing | grep "TOTAL" | awk '{print $4}')
        log_info "测试覆盖率: ${coverage}"
    else
        log_error "测试失败，部署中止"
        exit 1
    fi
}

# 构建项目
build_project() {
    local env=$1
    
    log_info "构建项目 (环境: $env)..."
    
    # 创建构建目录
    BUILD_DIR="build/$env"
    rm -rf "$BUILD_DIR"
    mkdir -p "$BUILD_DIR"
    
    # 复制必要文件
    log_info "复制项目文件..."
    cp -r src/ "$BUILD_DIR/src/"
    cp -r scripts/ "$BUILD_DIR/scripts/" 2>/dev/null || true
    cp requirements.txt "$BUILD_DIR/"
    cp README.md "$BUILD_DIR/"
    cp LICENSE "$BUILD_DIR/"
    
    # 根据环境调整配置
    case $env in
        staging)
            echo "ENVIRONMENT=staging" > "$BUILD_DIR/.env"
            ;;
        production)
            echo "ENVIRONMENT=production" > "$BUILD_DIR/.env"
            # 生产环境不包含测试文件
            rm -rf "$BUILD_DIR/src/__pycache__" 2>/dev/null || true
            ;;
    esac
    
    # 创建版本文件
    VERSION=$(date +%Y%m%d_%H%M%S)
    echo "VERSION=$VERSION" >> "$BUILD_DIR/.env"
    echo "BUILD_DATE=$(date)" >> "$BUILD_DIR/.env"
    
    # 创建启动脚本
    cat > "$BUILD_DIR/run.sh" << 'EOF'
#!/bin/bash
# aboy 项目启动脚本

set -e

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 加载环境变量
if [[ -f .env ]]; then
    source .env
fi

# 设置Python路径
export PYTHONPATH="$SCRIPT_DIR:$PYTHONPATH"

# 检查虚拟环境
if [[ -d "venv" ]]; then
    if [[ -f "venv/bin/activate" ]]; then
        source venv/bin/activate
    fi
fi

# 运行主程序
exec python -m src.main "$@"
EOF
    
    chmod +x "$BUILD_DIR/run.sh"
    
    # 创建Dockerfile（如果支持Docker）
    if command -v docker &> /dev/null; then
        cat > "$BUILD_DIR/Dockerfile" << EOF
FROM python:3.9-slim

WORKDIR /app

# 复制项目文件
COPY . .

# 安装依赖
RUN pip install --no-cache-dir -r requirements.txt

# 创建非root用户
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

# 设置环境变量
ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1

# 运行程序
ENTRYPOINT ["python", "-m", "src.main"]
EOF
        log_info "Dockerfile 已创建"
    fi
    
    log_success "项目构建完成: $BUILD_DIR"
    echo "版本: $VERSION"
    echo "构建时间: $(date)"
}

# 部署到环境
deploy_to_environment() {
    local env=$1
    local build_dir="build/$env"
    
    log_info "部署到 $env 环境..."
    
    case $env in
        staging)
            # 测试环境部署逻辑
            log_info "执行测试环境部署..."
            
            # 这里可以添加具体的部署逻辑，例如：
            # - 复制文件到测试服务器
            # - 重启测试服务
            # - 运行健康检查
            
            log_success "测试环境部署完成"
            ;;
            
        production)
            # 生产环境部署逻辑
            log_info "执行生产环境部署..."
            
            # 生产环境需要更严格的检查
            log_info "执行生产环境检查..."
            
            # 检查配置文件
            if [[ ! -f "$build_dir/.env" ]]; then
                log_error "环境配置文件缺失"
                exit 1
            fi
            
            # 验证构建
            log_info "验证构建..."
            if ! "$build_dir/run.sh" --help &> /dev/null; then
                log_error "构建验证失败"
                exit 1
            fi
            
            # 这里可以添加具体的生产部署逻辑，例如：
            # - 备份当前版本
            # - 部署新版本
            # - 运行数据库迁移
            # - 重启服务
            # - 运行健康检查
            
            log_success "生产环境部署完成"
            ;;
    esac
    
    # 记录部署日志
    echo "$(date): 部署到 $env 环境，版本: $(cat "$build_dir/.env" | grep VERSION | cut -d= -f2)" >> deploy.log
}

# 运行健康检查
health_check() {
    local env=$1
    
    log_info "运行健康检查..."
    
    # 简单的健康检查：运行程序并检查退出码
    if build/$env/run.sh --name HealthCheck --count 1 > /dev/null 2>&1; then
        log_success "健康检查通过"
        return 0
    else
        log_error "健康检查失败"
        return 1
    fi
}

# 显示部署摘要
show_deployment_summary() {
    local env=$1
    
    log_success "部署完成！"
    echo ""
    echo "📋 部署摘要"
    echo "================"
    echo "环境: $env"
    echo "版本: $(cat build/$env/.env 2>/dev/null | grep VERSION | cut -d= -f2 || echo "未知")"
    echo "时间: $(date)"
    echo "目录: $(pwd)/build/$env"
    echo ""
    echo "🚀 下一步:"
    echo "1. 测试部署: cd build/$env && ./run.sh --help"
    echo "2. 查看日志: tail -f deploy.log"
    echo "3. 验证功能: ./run.sh --name Test --verbose"
    echo ""
}

# 主函数
main() {
    local env=${1:-staging}
    
    log_info "开始 aboy 项目部署..."
    log_info "目标环境: $env"
    log_info "开始时间: $(date)"
    
    # 检查参数
    if [[ "$env" != "staging" && "$env" != "production" ]]; then
        log_error "未知的环境: $env"
        show_help
        exit 1
    fi
    
    # 执行部署流程
    check_prerequisites
    run_tests
    build_project "$env"
    deploy_to_environment "$env"
    
    # 健康检查
    if health_check "$env"; then
        show_deployment_summary "$env"
    else
        log_error "部署后健康检查失败"
        exit 1
    fi
}

# 处理帮助请求
if [[ "$1" == "help" || "$1" == "-h" || "$1" == "--help" ]]; then
    show_help
    exit 0
fi

# 运行主函数
main "$@"