#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
工具函数测试
"""

import pytest
from datetime import datetime
from src.utils import (
    format_date,
    calculate_stats,
    validate_input,
    safe_divide,
    format_file_size,
    get_timestamp,
    log_message,
)


class TestFormatDate:
    """测试日期格式化函数"""
    
    def test_format_date_valid(self):
        """测试有效的日期格式化"""
        result = format_date("2026-03-09")
        assert result == "2026年03月09日"
    
    def test_format_date_custom_format(self):
        """测试自定义日期格式"""
        result = format_date("09/03/2026", "%d/%m/%Y", "%d-%m-%Y")
        assert result == "09-03-2026"
    
    def test_format_date_invalid(self):
        """测试无效的日期"""
        with pytest.raises(ValueError):
            format_date("invalid-date")


class TestCalculateStats:
    """测试统计计算函数"""
    
    def test_calculate_stats_basic(self):
        """测试基本统计计算"""
        numbers = [1, 2, 3, 4, 5]
        result = calculate_stats(numbers)
        
        assert result["count"] == 5
        assert result["sum"] == 15
        assert result["mean"] == 3
        assert result["median"] == 3
        assert result["min"] == 1
        assert result["max"] == 5
    
    def test_calculate_stats_single(self):
        """测试单个数字的统计"""
        numbers = [42]
        result = calculate_stats(numbers)
        
        assert result["count"] == 1
        assert result["sum"] == 42
        assert result["mean"] == 42
        assert result["median"] == 42
        assert result["stddev"] == 0.0
    
    def test_calculate_stats_empty(self):
        """测试空列表"""
        with pytest.raises(ValueError):
            calculate_stats([])


class TestValidateInput:
    """测试输入验证函数"""
    
    def test_validate_input_valid(self):
        """测试有效的输入"""
        assert validate_input("Hello World") is True
        assert validate_input("测试中文") is True
        assert validate_input("123") is True
    
    def test_validate_input_invalid_length(self):
        """测试无效长度"""
        assert validate_input("") is False  # 太短
        assert validate_input("a" * 101) is False  # 太长
    
    def test_validate_input_invalid_chars(self):
        """测试无效字符"""
        assert validate_input("test@example.com") is False  # @符号不允许
        assert validate_input("test$money") is False  # $符号不允许


class TestSafeDivide:
    """测试安全除法函数"""
    
    def test_safe_divide_normal(self):
        """测试正常除法"""
        assert safe_divide(10, 2) == 5
        assert safe_divide(7, 3) == pytest.approx(2.33333, rel=1e-5)
    
    def test_safe_divide_by_zero(self):
        """测试除零"""
        assert safe_divide(10, 0) == 0
        assert safe_divide(10, 0, default=999) == 999


class TestFormatFileSize:
    """测试文件大小格式化函数"""
    
    def test_format_file_size_bytes(self):
        """测试字节"""
        assert format_file_size(500) == "500.00 B"
    
    def test_format_file_size_kb(self):
        """测试千字节"""
        assert format_file_size(2048) == "2.00 KB"
    
    def test_format_file_size_mb(self):
        """测试兆字节"""
        assert format_file_size(5 * 1024 * 1024) == "5.00 MB"


class TestGetTimestamp:
    """测试时间戳函数"""
    
    def test_get_timestamp_default(self):
        """测试默认时间戳"""
        timestamp = get_timestamp()
        # 验证格式
        assert len(timestamp) == 19  # YYYY-MM-DD HH:MM:SS
        assert timestamp[4] == "-"
        assert timestamp[7] == "-"
        assert timestamp[10] == " "
        assert timestamp[13] == ":"
        assert timestamp[16] == ":"
    
    def test_get_timestamp_custom(self):
        """测试自定义时间戳"""
        timestamp = get_timestamp("%Y/%m/%d")
        assert len(timestamp) == 10  # YYYY/MM/DD
        assert timestamp[4] == "/"
        assert timestamp[7] == "/"


class TestLogMessage:
    """测试日志函数"""
    
    def test_log_message_info(self, capsys):
        """测试INFO级别日志"""
        log_message("测试消息", "INFO")
        captured = capsys.readouterr()
        assert "测试消息" in captured.out
        assert "[INFO]" in captured.out
    
    def test_log_message_error(self, capsys):
        """测试ERROR级别日志"""
        log_message("错误消息", "ERROR")
        captured = capsys.readouterr()
        assert "错误消息" in captured.out
        assert "[ERROR]" in captured.out