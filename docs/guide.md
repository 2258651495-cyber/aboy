# 使用指南

aboy 项目的完整使用指南。

## 快速开始

### 环境要求
- Python 3.8 或更高版本
- Git（用于版本控制）
- 文本编辑器或IDE（推荐VS Code、PyCharm）

### 安装步骤

1. **克隆仓库**
   ```bash
   git clone https://github.com/2258651495-cyber/aboy.git
   cd aboy
   ```

2. **创建虚拟环境**（推荐）
   ```bash
   # Linux/Mac
   python -m venv venv
   source venv/bin/activate
   
   # Windows
   python -m venv venv
   venv\Scripts\activate
   ```

3. **安装依赖**
   ```bash
   pip install -r requirements.txt
   
   # 安装开发依赖（可选）
   pip install -r requirements-dev.txt
   ```

4. **验证安装**
   ```bash
   python -m src.main --help
   ```

## 项目结构

```
aboy/
├── .github/workflows/    # GitHub Actions工作流
├── src/                  # 源代码
│   ├── __init__.py      # 包初始化
│   ├── main.py          # 主程序
│   └── utils.py         # 工具函数
├── tests/               # 测试文件
├── docs/                # 文档
├── scripts/             # 脚本文件
├── requirements.txt     # 生产依赖
├── requirements-dev.txt # 开发依赖
├── .gitignore          # Git忽略规则
├── LICENSE             # 许可证
└── README.md           # 项目说明
```

## 基本使用

### 命令行接口

aboy 项目提供了一个命令行接口，可以通过以下方式使用：

```bash
# 显示帮助信息
python -m src.main --help

# 基本问候
python -m src.main --name "Your Name"

# 指定重复次数
python -m src.main --name User --count 3

# 处理日期
python -m src.main --date 2026-03-09

# 计算统计信息
python -m src.main --numbers "1,2,3,4,5"

# 详细输出模式
python -m src.main --name Test --numbers "10,20,30" --verbose
```

### 作为模块使用

你也可以将 aboy 作为Python模块导入：

```python
# 导入模块
from src import main, format_date, calculate_stats

# 使用工具函数
formatted_date = format_date("2026-03-09")
print(f"日期: {formatted_date}")

# 计算统计
numbers = [1, 2, 3, 4, 5]
stats = calculate_stats(numbers)
print(f"平均值: {stats['mean']}")

# 运行主程序（以编程方式）
exit_code = main(["--name", "Programmatic", "--count", "2"])
```

## 开发指南

### 代码规范

项目遵循以下代码规范：

1. **PEP 8** - Python官方代码风格指南
2. **类型注解** - 所有函数都包含类型提示
3. **文档字符串** - 使用Google风格的文档字符串
4. **测试覆盖** - 所有功能都有对应的测试

### 开发工作流

1. **创建功能分支**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **编写代码和测试**
   ```bash
   # 运行测试
   python -m pytest tests/
   
   # 检查代码风格
   black src/ tests/
   flake8 src/ tests/
   ```

3. **提交更改**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```

4. **推送到GitHub**
   ```bash
   git push origin feature/your-feature-name
   ```

5. **创建Pull Request**

### 测试

项目使用 pytest 作为测试框架：

```bash
# 运行所有测试
python -m pytest

# 运行特定测试文件
python -m pytest tests/test_utils.py

# 运行特定测试类
python -m pytest tests/test_utils.py::TestFormatDate

# 运行特定测试方法
python -m pytest tests/test_utils.py::TestFormatDate::test_format_date_valid

# 生成测试覆盖率报告
python -m pytest --cov=src tests/
```

### 代码质量工具

项目配置了多个代码质量工具：

```bash
# 代码格式化
black src/ tests/

# 导入排序
isort src/ tests/

# 代码检查
flake8 src/ tests/
pylint src/

# 类型检查
mypy src/

# 安全检查
bandit -r src/
```

## 部署

### 本地部署

1. **安装依赖**
   ```bash
   pip install -r requirements.txt
   ```

2. **运行程序**
   ```bash
   python -m src.main [参数]
   ```

### 容器化部署（Docker）

项目包含 Docker 支持：

```bash
# 构建Docker镜像
docker build -t aboy .

# 运行容器
docker run aboy --name DockerUser
```

### CI/CD 部署

项目配置了 GitHub Actions，每次推送到 main 分支时会自动：

1. 运行测试
2. 检查代码质量
3. 构建Docker镜像
4. 部署到测试环境

## 故障排除

### 常见问题

1. **导入错误**
   ```
   ModuleNotFoundError: No module named 'src'
   ```
   **解决方案**：确保在项目根目录运行，或设置PYTHONPATH
   ```bash
   export PYTHONPATH=$(pwd):$PYTHONPATH
   ```

2. **依赖安装失败**
   **解决方案**：使用虚拟环境，或尝试更新pip
   ```bash
   pip install --upgrade pip
   pip install -r requirements.txt
   ```

3. **测试失败**
   **解决方案**：检查Python版本和依赖
   ```bash
   python --version
   pip list
   ```

### 调试技巧

1. **启用详细日志**
   ```bash
   python -m src.main --verbose
   ```

2. **使用调试器**
   ```python
   import pdb
   pdb.set_trace()  # 在代码中插入断点
   ```

3. **查看帮助**
   ```bash
   python -m src.main --help
   ```

## 贡献指南

### 报告问题

如果你发现bug或有功能建议：

1. 检查是否已有相关issue
2. 创建新的issue，包含：
   - 问题描述
   - 重现步骤
   - 期望行为
   - 实际行为
   - 环境信息

### 提交代码

1. Fork仓库
2. 创建功能分支
3. 编写代码和测试
4. 确保所有测试通过
5. 提交Pull Request

### 代码审查

所有提交都需要通过代码审查：
- 至少需要一个审查者批准
- 所有测试必须通过
- 代码必须符合项目规范

## 学习资源

### 项目相关
- [API文档](api.md) - 详细的API参考
- [GitHub仓库](https://github.com/2258651495-cyber/aboy) - 源代码

### 技术学习
- [Python官方文档](https://docs.python.org/)
- [pytest文档](https://docs.pytest.org/)
- [GitHub Actions文档](https://docs.github.com/actions)

## 更新日志

### v0.1.0 (2026-03-09)
- 项目初始化
- 基础功能实现
- 完整的测试套件
- GitHub Actions配置
- 详细文档

---

*本指南由Clawdbot助手自动生成*