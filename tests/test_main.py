#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
主模块测试
"""

import pytest
from unittest.mock import patch
from src.main import main


class TestMain:
    """测试主函数"""
    
    def test_main_default(self, capsys):
        """测试默认参数"""
        exit_code = main(["--name", "Test"])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        assert "Hello, Test!" in captured.out
        assert "程序执行完成!" in captured.out
    
    def test_main_with_count(self, capsys):
        """测试重复次数"""
        exit_code = main(["--name", "User", "--count", "3"])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        # 应该出现3次问候
        assert captured.out.count("Hello, User!") == 3
    
    def test_main_with_date(self, capsys):
        """测试日期参数"""
        exit_code = main(["--date", "2026-03-09"])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        assert "格式化日期: 2026年03月09日" in captured.out
    
    def test_main_with_numbers(self, capsys):
        """测试数字列表"""
        exit_code = main(["--numbers", "10,20,30"])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        assert "平均值: 20.00" in captured.out
        assert "总和: 60.00" in captured.out
    
    def test_main_verbose(self, capsys):
        """测试详细模式"""
        exit_code = main(["--numbers", "1,2,3", "--verbose"])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        assert "统计信息:" in captured.out
        assert "count:" in captured.out
        assert "mean:" in captured.out
        assert "sum:" in captured.out
    
    def test_main_invalid_name(self, capsys):
        """测试无效名称"""
        # 使用包含无效字符的名称
        exit_code = main(["--name", "Test@Invalid"])
        captured = capsys.readouterr()
        
        assert exit_code == 1
        assert "错误:" in captured.out
    
    def test_main_invalid_numbers(self, capsys):
        """测试无效数字列表"""
        exit_code = main(["--numbers", "1,2,abc"])
        captured = capsys.readouterr()
        
        assert exit_code == 1
        assert "错误:" in captured.out
    
    @patch('sys.argv', ['main.py', '--help'])
    def test_main_help(self, capsys):
        """测试帮助信息"""
        with pytest.raises(SystemExit) as exc_info:
            main()
        
        assert exc_info.value.code == 0
        captured = capsys.readouterr()
        assert "usage:" in captured.out.lower()
        assert "--name" in captured.out
        assert "--count" in captured.out
    
    def test_main_no_args(self, capsys):
        """测试无参数"""
        exit_code = main([])
        captured = capsys.readouterr()
        
        assert exit_code == 0
        assert "Hello, World!" in captured.out
        assert "当前日期:" in captured.out