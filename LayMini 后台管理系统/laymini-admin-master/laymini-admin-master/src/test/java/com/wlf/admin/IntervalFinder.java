package com.wlf.admin;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class IntervalFinder {
    // 定义区间数组的内部表示
    static class Interval {
        final int start;
        final int end;
        final Object array; // 可以存储任意类型的数组对象

        Interval(int start, int end, Object array) {
            this.start = start;
            this.end = end;
            this.array = array;
        }
    }

    public static Object findInterval(List<Interval> intervals, int x) {
        if (intervals == null || intervals.isEmpty()) {
            return null;
        }

        // 按起始位置排序
        intervals.sort(Comparator.comparingInt(a -> a.start));
        
        // 二分查找
        int low = 0;
        int high = intervals.size() - 1;
        int candidateIndex = -1;
        
        while (low <= high) {
            int mid = low + (high - low) / 2;
            Interval current = intervals.get(mid);
            
            if (current.start <= x) {
                candidateIndex = mid;
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        
        // 检查是否找到候选区间
        if (candidateIndex == -1) {
            return null;
        }
        
        Interval candidate = intervals.get(candidateIndex);
        if (x <= candidate.end) {
            return candidate.array;
        }
        return null;
    }

    public static void main(String[] args) {
        // 创建测试数据
        List<Interval> intervals = new ArrayList<>();
        intervals.add(new Interval(10, 20, "Array1"));
        intervals.add(new Interval(30, 40, "Array2"));
        intervals.add(new Interval(50, 60, "Array3"));
        
        // 测试查找
        System.out.println(findInterval(intervals, 15));  // Array1
        System.out.println(findInterval(intervals, 35));  // Array2
        System.out.println(findInterval(intervals, 60));  // Array3
        System.out.println(findInterval(intervals, 40));  // null
        System.out.println(findInterval(intervals, 5));   // null
        System.out.println(findInterval(intervals, 65));  // null
        
        // 测试空输入
        System.out.println(findInterval(new ArrayList<>(), 10));  // null
    }
}