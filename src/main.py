#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
aboy 项目主模块
"""

import sys
import argparse
from typing import Optional
from datetime import datetime

from .utils import format_date, calculate_stats, validate_input


def main(args: Optional[list] = None) -> int:
    """
    主函数
    
    Args:
        args: 命令行参数列表，如果为None则使用sys.argv
        
    Returns:
        退出代码
    """
    parser = argparse.ArgumentParser(
        description="aboy 项目 - 一个示例Python项目",
        epilog="示例: python -m src.main --name World --count 5"
    )
    
    parser.add_argument(
        "--name",
        type=str,
        default="World",
        help="问候的名称 (默认: World)"
    )
    
    parser.add_argument(
        "--count",
        type=int,
        default=1,
        help="重复次数 (默认: 1)"
    )
    
    parser.add_argument(
        "--date",
        type=str,
        default=None,
        help="日期字符串 (格式: YYYY-MM-DD)"
    )
    
    parser.add_argument(
        "--numbers",
        type=str,
        default="1,2,3,4,5",
        help="逗号分隔的数字列表 (示例: 1,2,3,4,5)"
    )
    
    parser.add_argument(
        "--verbose",
        "-v",
        action="store_true",
        help="详细输出模式"
    )
    
    parsed_args = parser.parse_args(args)
    
    # 验证输入
    if not validate_input(parsed_args.name):
        print(f"错误: 名称 '{parsed_args.name}' 无效")
        return 1
    
    # 格式化日期
    if parsed_args.date:
        formatted_date = format_date(parsed_args.date)
        print(f"格式化日期: {formatted_date}")
    else:
        current_date = format_date(datetime.now().strftime("%Y-%m-%d"))
        print(f"当前日期: {current_date}")
    
    # 问候
    for i in range(parsed_args.count):
        print(f"Hello, {parsed_args.name}! ({i + 1}/{parsed_args.count})")
    
    # 计算统计信息
    try:
        numbers = [float(x.strip()) for x in parsed_args.numbers.split(",")]
        stats = calculate_stats(numbers)
        
        if parsed_args.verbose:
            print("\n统计信息:")
            for key, value in stats.items():
                print(f"  {key}: {value}")
        else:
            print(f"\n平均值: {stats['mean']:.2f}, 总和: {stats['sum']:.2f}")
            
    except ValueError as e:
        print(f"错误: 无法解析数字列表 - {e}")
        return 1
    
    print(f"\n程序执行完成!")
    return 0


if __name__ == "__main__":
    sys.exit(main())