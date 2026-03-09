"""
aboy 项目 - 核心模块
"""

__version__ = "0.1.0"
__author__ = "2258651495-cyber"
__description__ = "一个由Clawdbot助手初始化的示例项目"

from .main import main
from .utils import format_date, calculate_stats, validate_input

__all__ = [
    "main",
    "format_date",
    "calculate_stats",
    "validate_input",
]