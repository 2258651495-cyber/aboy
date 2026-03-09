# API 文档

aboy 项目的 API 文档。

## 模块概览

### src 模块

#### `src.main`
主程序模块，包含命令行接口。

**函数：**
- `main(args: Optional[list] = None) -> int` - 主函数，处理命令行参数

**命令行参数：**
- `--name` - 问候的名称 (默认: "World")
- `--count` - 重复次数 (默认: 1)
- `--date` - 日期字符串 (格式: YYYY-MM-DD)
- `--numbers` - 逗号分隔的数字列表
- `--verbose` - 详细输出模式

#### `src.utils`
工具函数模块。

**函数：**

##### `format_date(date_str: str, format_in: str = "%Y-%m-%d", format_out: str = "%Y年%m月%d日") -> str`
格式化日期字符串。

**参数：**
- `date_str` - 日期字符串
- `format_in` - 输入日期格式 (默认: "%Y-%m-%d")
- `format_out` - 输出日期格式 (默认: "%Y年%m月%d日")

**返回：**
格式化后的日期字符串

**异常：**
- `ValueError` - 如果日期格式无效

**示例：**
```python
>>> format_date("2026-03-09")
'2026年03月09日'

>>> format_date("09/03/2026", "%d/%m/%Y", "%d-%m-%Y")
'09-03-2026'
```

##### `calculate_stats(numbers: List[float]) -> Dict[str, float]`
计算数字列表的统计信息。

**参数：**
- `numbers` - 数字列表

**返回：**
包含统计信息的字典，包含以下键：
- `count` - 数量
- `sum` - 总和
- `mean` - 平均值
- `median` - 中位数
- `min` - 最小值
- `max` - 最大值
- `stddev` - 标准差

**异常：**
- `ValueError` - 如果数字列表为空

**示例：**
```python
>>> calculate_stats([1, 2, 3, 4, 5])
{
    'count': 5,
    'sum': 15,
    'mean': 3,
    'median': 3,
    'min': 1,
    'max': 5,
    'stddev': 1.5811388300841898
}
```

##### `validate_input(text: str, min_length: int = 1, max_length: int = 100) -> bool`
验证输入文本。

**参数：**
- `text` - 要验证的文本
- `min_length` - 最小长度 (默认: 1)
- `max_length` - 最大长度 (默认: 100)

**返回：**
如果验证通过返回 `True`，否则返回 `False`

**验证规则：**
1. 必须是字符串类型
2. 长度在指定范围内
3. 只包含允许的字符（字母、数字、空格、常用标点、中文）

**示例：**
```python
>>> validate_input("Hello World")
True

>>> validate_input("test@example.com")
False  # @符号不允许

>>> validate_input("")
False  # 太短
```

##### `safe_divide(numerator: float, denominator: float, default: float = 0.0) -> float`
安全的除法运算，避免除零错误。

**参数：**
- `numerator` - 分子
- `denominator` - 分母
- `default` - 分母为零时返回的默认值 (默认: 0.0)

**返回：**
除法结果

**示例：**
```python
>>> safe_divide(10, 2)
5.0

>>> safe_divide(10, 0)
0.0

>>> safe_divide(10, 0, default=999)
999.0
```

##### `format_file_size(size_bytes: int) -> str`
格式化文件大小。

**参数：**
- `size_bytes` - 字节大小

**返回：**
格式化后的文件大小字符串（自动选择合适的单位）

**单位：** B, KB, MB, GB, TB, PB

**示例：**
```python
>>> format_file_size(500)
'500.00 B'

>>> format_file_size(2048)
'2.00 KB'

>>> format_file_size(5 * 1024 * 1024)
'5.00 MB'
```

##### `get_timestamp(format_str: str = "%Y-%m-%d %H:%M:%S") -> str`
获取当前时间戳。

**参数：**
- `format_str` - 时间格式字符串 (默认: "%Y-%m-%d %H:%M:%S")

**返回：**
格式化后的时间戳

**示例：**
```python
>>> get_timestamp()
'2026-03-09 14:30:00'

>>> get_timestamp("%Y/%m/%d")
'2026/03/09'
```

##### `log_message(message: str, level: str = "INFO") -> None`
记录日志消息。

**参数：**
- `message` - 日志消息
- `level` - 日志级别 (DEBUG, INFO, WARNING, ERROR, CRITICAL) (默认: "INFO")

**示例：**
```python
>>> log_message("程序启动", "INFO")
[2026-03-09 14:30:00] [INFO] 程序启动

>>> log_message("发生错误", "ERROR")
[2026-03-09 14:30:00] [ERROR] 发生错误
```

## 使用示例

### 基本使用
```python
from src import main, format_date, calculate_stats

# 运行主程序
exit_code = main(["--name", "User", "--count", "3"])

# 使用工具函数
date_str = format_date("2026-03-09")
stats = calculate_stats([1, 2, 3, 4, 5])
```

### 命令行使用
```bash
# 基本问候
python -m src.main --name World

# 带日期和统计
python -m src.main --date 2026-03-09 --numbers "10,20,30,40,50"

# 详细模式
python -m src.main --name Test --count 3 --verbose
```

## 错误处理

所有函数都包含适当的错误处理：

1. **输入验证** - `validate_input()` 函数验证用户输入
2. **异常处理** - 关键操作都有 try-except 块
3. **默认值** - 使用安全函数避免崩溃（如 `safe_divide()`）
4. **详细错误信息** - 提供清晰的错误消息

## 版本兼容性

- Python 3.8+
- 跨平台兼容（Windows, Linux, macOS）
- 无外部依赖（除了标准库）