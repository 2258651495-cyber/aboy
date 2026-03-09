#!/bin/bash

# aboy 项目环境设置脚本
# 用法: ./scripts/setup.sh [环境类型]
# 环境类型: dev (默认), prod, test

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

# 检查命令是否存在
check_command() {
    if ! command -v $1 &> /dev/null; then
        log_error "命令 '$1' 未找到，请先安装"
        exit 1
    fi
}

# 显示帮助
show_help() {
    echo "aboy 项目环境设置脚本"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  dev     设置开发环境 (默认)"
    echo "  prod    设置生产环境"
    echo "  test    设置测试环境"
    echo "  help    显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0          # 设置开发环境"
    echo "  $0 prod     # 设置生产环境"
    echo "  $0 test     # 设置测试环境"
}

# 主函数
main() {
    local env_type=${1:-dev}
    
    log_info "开始设置 aboy 项目环境..."
    log_info "环境类型: $env_type"
    log_info "当前目录: $(pwd)"
    
    # 检查必要命令
    log_info "检查系统依赖..."
    check_command python3
    check_command pip3
    check_command git
    
    # 检查Python版本
    python_version=$(python3 --version | cut -d' ' -f2)
    log_info "Python版本: $python_version"
    
    # 检查是否在项目根目录
    if [[ ! -f "README.md" ]]; then
        log_warning "未在项目根目录，尝试自动查找..."
        cd "$(dirname "$0")/.."
        log_info "切换到: $(pwd)"
    fi
    
    # 创建虚拟环境
    log_info "创建虚拟环境..."
    if [[ ! -d "venv" ]]; then
        python3 -m venv venv
        log_success "虚拟环境创建成功"
    else
        log_warning "虚拟环境已存在，跳过创建"
    fi
    
    # 激活虚拟环境
    log_info "激活虚拟环境..."
    if [[ -f "venv/bin/activate" ]]; then
        source venv/bin/activate
    elif [[ -f "venv/Scripts/activate" ]]; then
        source venv/Scripts/activate
    else
        log_error "无法找到虚拟环境激活脚本"
        exit 1
    fi
    
    # 升级pip
    log_info "升级pip..."
    pip install --upgrade pip
    
    # 根据环境类型安装依赖
    case $env_type in
        dev)
            log_info "安装开发依赖..."
            if [[ -f "requirements-dev.txt" ]]; then
                pip install -r requirements-dev.txt
                log_success "开发依赖安装完成"
            else
                log_error "requirements-dev.txt 文件未找到"
                exit 1
            fi
            ;;
        prod)
            log_info "安装生产依赖..."
            if [[ -f "requirements.txt" ]]; then
                pip install -r requirements.txt
                log_success "生产依赖安装完成"
            else
                log_error "requirements.txt 文件未找到"
                exit 1
            fi
            ;;
        test)
            log_info "安装测试依赖..."
            # 安装生产和测试依赖
            if [[ -f "requirements.txt" ]]; then
                pip install -r requirements.txt
            fi
            pip install pytest pytest-cov
            log_success "测试依赖安装完成"
            ;;
        *)
            log_error "未知的环境类型: $env_type"
            show_help
            exit 1
            ;;
    esac
    
    # 安装项目本身
    log_info "安装aboy项目..."
    pip install -e .
    
    # 运行测试（如果是开发或测试环境）
    if [[ "$env_type" == "dev" || "$env_type" == "test" ]]; then
        log_info "运行测试..."
        if python -m pytest tests/ -v; then
            log_success "测试通过"
        else
            log_warning "测试失败，请检查"
        fi
    fi
    
    # 创建必要的目录
    log_info "创建项目目录..."
    mkdir -p logs data/output
    
    # 设置Git钩子（如果是开发环境）
    if [[ "$env_type" == "dev" ]]; then
        log_info "设置Git钩子..."
        if [[ -f ".pre-commit-config.yaml" ]]; then
            pre-commit install
            log_success "Git钩子设置完成"
        else
            log_warning "未找到.pre-commit-config.yaml，跳过Git钩子设置"
        fi
    fi
    
    # 显示完成信息
    log_success "环境设置完成！"
    echo ""
    echo "🎉 aboy 项目环境已准备就绪"
    echo ""
    echo "下一步:"
    echo "1. 激活虚拟环境: source venv/bin/activate (Linux/Mac)"
    echo "                   或 venv\\Scripts\\activate (Windows)"
    echo "2. 运行程序: python -m src.main --help"
    echo "3. 运行测试: python -m pytest"
    echo ""
    echo "环境信息:"
    echo "- Python: $(python --version)"
    echo "- pip: $(pip --version | cut -d' ' -f2)"
    echo "- 虚拟环境: $(which python)"
    echo ""
    
    # 验证安装
    log_info "验证安装..."
    if python -m src.main --name Test --count 1 > /dev/null 2>&1; then
        log_success "项目运行正常"
    else
        log_warning "项目运行测试失败"
    fi
}

# 处理帮助请求
if [[ "$1" == "help" || "$1" == "-h" || "$1" == "--help" ]]; then
    show_help
    exit 0
fi

# 运行主函数
main "$@"