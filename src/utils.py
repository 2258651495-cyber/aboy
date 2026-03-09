#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
工具函数模块
"""

import re
from datetime import datetime
from typing import List, Dict, Any, Optional
import statistics


def format_date(date_str: str, format_in: str = "%Y-%m-%d", format_out: str = "%Y年%m月%d日") -> str:
    """
    格式化日期字符串
    
    Args:
        date_str: 日期字符串
        format_in: 输入日期格式
        format_out: 输出日期格式
        
    Returns:
        格式化后的日期字符串
        
    Raises:
        ValueError: 如果日期格式无效
    """
    try:
        date_obj = datetime.strptime(date_str, format_in)
        return date_obj.strftime(format_out)
    except ValueError as e:
        raise ValueError(f"无效的日期格式: {date_str} (期望格式: {format_in})") from e


def calculate_stats(numbers: List[float]) -> Dict[str, float]:
    """
    计算数字列表的统计信息
    
    Args:
        numbers: 数字列表
        
    Returns:
        包含统计信息的字典
        
    Raises:
        ValueError: 如果数字列表为空
    """
    if not numbers:
        raise ValueError("数字列表不能为空")
    
    return {
        "count": len(numbers),
        "sum": sum(numbers),
        "mean": statistics.mean(numbers),
        "median": statistics.median(numbers),
        "min": min(numbers),
        "max": max(numbers),
        "stddev": statistics.stdev(numbers) if len(numbers) > 1 else 0.0,
    }


def validate_input(text: str, min_length: int = 1, max_length: int = 100) -> bool:
    """
    验证输入文本
    
    Args:
        text: 要验证的文本
        min_length: 最小长度
        max_length: 最大长度
        
    Returns:
        如果验证通过返回True，否则返回False
    """
    if not isinstance(text, str):
        return False
    
    if len(text) < min_length or len(text) > max_length:
        return False
    
    # 检查是否只包含允许的字符（字母、数字、空格、常用标点）
    if not re.match(r'^[a-zA-Z0-9\s\-_,.!?()\u4e00-\u9fff]+$', text):
        return False
    
    return True


def safe_divide(numerator: float, denominator: float, default: float = 0.0) -> float:
    """
    安全的除法运算，避免除零错误
    
    Args:
        numerator: 分子
        denominator: 分母
        default: 分母为零时返回的默认值
        
    Returns:
        除法结果
    """
    if denominator == 0:
        return default
    return numerator / denominator


def format_file_size(size_bytes: int) -> str:
    """
    格式化文件大小
    
    Args:
        size_bytes: 字节大小
        
    Returns:
        格式化后的文件大小字符串
    """
    for unit in ['B', 'KB', 'MB', 'GB', 'TB']:
        if size_bytes < 1024.0:
            return f"{size_bytes:.2f} {unit}"
        size_bytes /= 1024.0
    return f"{size_bytes:.2f} PB"


def get_timestamp(format_str: str = "%Y-%m-%d %H:%M:%S") -> str:
    """
    获取当前时间戳
    
    Args:
        format_str: 时间格式字符串
        
    Returns:
        格式化后的时间戳
    """
    return datetime.now().strftime(format_str)


def log_message(message: str, level: str = "INFO") -> None:
    """
    记录日志消息
    
    Args:
        message: 日志消息
        level: 日志级别 (DEBUG, INFO, WARNING, ERROR, CRITICAL)
    """
    timestamp = get_timestamp()
    print(f"[{timestamp}] [{level}] {message}")