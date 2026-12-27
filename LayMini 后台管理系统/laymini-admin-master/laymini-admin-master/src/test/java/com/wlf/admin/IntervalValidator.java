package com.wlf.admin;

import java.util.Arrays;
import java.util.Comparator;

public class IntervalValidator {

    public static boolean validateIntervals(int[][] intervals) {
        // 1. 检查每个区间是否满足 start < end
        for (int[] interval : intervals) {
            if (interval[0] >= interval[1]) {
                return false;
            }
        }

        // 2. 按区间起点升序排序
        Arrays.sort(intervals, Comparator
                .comparingInt((int[] a) -> a[0])
                .thenComparingInt(a -> a[1]));

        // 3. 检查第一个区间起点是否为1（唯一性）
        if (intervals[0][0] != 1) {
            return false;
        }
        
        // 检查是否还有其它起点为1的区间
        for (int i = 1; i < intervals.length; i++) {
            if (intervals[i][0] == 1) {
                return false;
            }
        }

        // 4. 检查连续性和连续性要求
        int prevEnd = intervals[0][1]; // 第一个区间的终点
        for (int i = 1; i < intervals.length; i++) {
            int currStart = intervals[i][0];
            int currEnd = intervals[i][1];
            
            // 核心要求：当前起点 = 前一个终点 + 1
            if (currStart != prevEnd + 1) {
                return false;
            }
            
            prevEnd = currEnd; // 更新前一个终点
        }

        return true;
    }

    public static void main(String[] args) {
        // 修正后的测试用例
        int[][] validCase1 = {{1, 2}, {3, 4}};        // ✅ 有效：3 = 2 + 1
        int[][] validCase2 = {{1, 3}, {4, 5}, {6, 8}};// ✅ 有效：4=3+1, 6=5+1
        int[][] invalidGap = {{1, 3}, {5, 7}};        // ❌ 无效：5 != 3+1
        int[][] invalidStart = {{2, 3}, {4, 5}};      // ❌ 无效：第一个不是1
        int[][] multipleOnes = {{1, 2}, {1, 3}};      // ❌ 无效：多个起点1

        System.out.println("连续用例1: " + validateIntervals(validCase1));   // true
        System.out.println("连续用例2: " + validateIntervals(validCase2));   // true
        System.out.println("间隔无效: " + validateIntervals(invalidGap));     // false
        System.out.println("起点无效: " + validateIntervals(invalidStart));   // false
        System.out.println("多个起点: " + validateIntervals(multipleOnes));   // false
    }
}