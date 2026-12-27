package com.wlf.admin;

import cn.hutool.core.date.DateTime;
import cn.hutool.core.date.DateUtil;
import cn.hutool.core.thread.ExecutorBuilder;
import cn.hutool.core.thread.ThreadUtil;
import cn.hutool.core.util.CharsetUtil;
import lombok.Data;
import lombok.extern.slf4j.Slf4j;
import org.junit.jupiter.api.Test;
import org.quartz.TriggerUtils;
import org.quartz.impl.triggers.CronTriggerImpl;
import org.quartz.spi.OperableTrigger;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.regex.Pattern;
import java.util.stream.Collectors;


@Slf4j
public class MyTest {


    public static List<String> cronExpression2executeDates(String cronExpression) throws ParseException {

        CronTriggerImpl cronTriggerImpl = new CronTriggerImpl();
        cronTriggerImpl.setCronExpression(cronExpression);//这里写要准备猜测的cron表达式
        List<Date> dates = TriggerUtils.computeFireTimesBetween(cronTriggerImpl, null, DateUtil.date(), DateUtil.offsetYear(DateUtil.date(), 2));//这个是重点，一行代码搞定~~
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        List<String> resultList = new ArrayList<>();
        for (int i = 0; i < dates.size(); i++) {
            if (i > 19) {//这个是提示的日期个数
                break;
            }
            resultList.add(dateFormat.format(dates.get(i)));
        }
        return resultList;
    }


    /**
     * 描述: 根据cron表达式推算最近20次执行的时间
     *
     * @author wlf 2024/12/20 16:00
     */
    public static void cronExpressionToExecuteDates(String cronExpression) throws ParseException {

        CronTriggerImpl cronTriggerImpl = new CronTriggerImpl();
        cronTriggerImpl.setCronExpression(cronExpression);//这里写要准备猜测的cron表达式

        LinkedList<Date> lst = new LinkedList<Date>();

        OperableTrigger t = (OperableTrigger) cronTriggerImpl.clone();

        DateTime form = DateUtil.date();
        DateTime to = DateUtil.offsetYear(form, 2);
        if (t.getNextFireTime() == null) {
            t.setStartTime(form);
            t.setEndTime(to);
            t.computeFirstFireTime(null);
        }

        while (true) {
            Date d = t.getNextFireTime();
            if (d != null && lst.size() < 20) {
                if (d.before(form)) {
                    t.triggered(null);
                    continue;
                }
                if (d.after(to)) {
                    break;
                }
                lst.add(d);
                t.triggered(null);
            } else {
                break;
            }
        }

        System.out.println(lst.size());
        for (Date date : lst) {
            System.out.println(DateUtil.format(date, "yyyy-MM-dd HH:mm:ss"));
        }

    }

    public static void main(String[] args) throws ParseException {
        Integer totalImage = 35;    //用户上传的图片
        Integer albmPage = 8;      //相册页数
        //所有的模板图片数量集合
        List<Integer> modulList = Arrays.asList(1,2,3,4);
        System.out.println("模板数量：" + modulList);
        //获取最小的模板图片数量
        int modulMin = Collections.min(modulList);
        System.out.println("模板最小图片数量: " + modulMin);
        if (modulMin * albmPage > totalImage) {
            System.out.println("======用户传图数量不足=====");
        }

        //初始化 albmPage 个，每个项的值是 modulMin
        List<Integer> resultList = new ArrayList<>(Collections.nCopies(albmPage, modulMin));
        Integer shengyuImage = totalImage - modulMin * albmPage;
        System.out.println("初次分配: " + resultList + "    剩余图片：" + shengyuImage);

        //记录每页是否还可以分配，默认可分配
        List<Boolean> canAllocation = new ArrayList<>(Collections.nCopies(albmPage, true));

        int fenpeiCount = 0;
        while (shengyuImage > 0) {
            for (int i = 0; i < resultList.size(); i++) {
                if (!canAllocation.get(i)) {
                    continue;
                }

                Integer pageImageSize = resultList.get(i);//当前页现在的数量
                Integer pageImageSize_shengyuImage = resultList.get(i) + shengyuImage;//当前页现在的数量+剩余数量

                //记录是否可分配，
                boolean canAll = modulList.stream().anyMatch(imgNum -> (imgNum > pageImageSize && imgNum <= pageImageSize_shengyuImage));
                canAllocation.set(i, canAll);
                if (!canAll) {
                    System.out.println("分配:" + i + "    已分配:" + resultList.get(i) + "   剩余:" + shengyuImage + "     =====不可再分配");
                    continue;
                }

                //根据模板的传图数量，计算可分配的数量，限制最小是0
                List<Integer> randomList = modulList.stream().map(imgNum -> (pageImageSize > imgNum ? 0 : imgNum - pageImageSize)).collect(Collectors.toList());
//                System.out.println("随机数量集合: " + randomList);

                //开始分配
                int randomValue = 999999;
                while (randomValue > shengyuImage) {
                    randomValue = randomList.get(new Random().nextInt(randomList.size()));
                }
                System.out.println("分配:" + i + "    已分配:" + resultList.get(i) + "   剩余:" + shengyuImage + "     可分配数量集合: " + randomList + "   分配数量：" + randomValue);
                resultList.set(i, resultList.get(i) + randomValue);
                shengyuImage = shengyuImage - randomValue;

                //分配完退出
                if (shengyuImage <= 0) {
                    //分配完退出
                    break;
                }
            }
            fenpeiCount++;
            if (shengyuImage > 0) {
                //检查是否有不可分配
                boolean allNo = canAllocation.stream().allMatch(canAll -> !canAll);
                if (allNo) {
                    System.out.println("=============全部都无法分配了，不再继续分配=============");
                    break;
                }
            }
//            if(fenpeiCount > 10){
//                //canAllocation 可分配的小于等于2
//                if (canAlloc)
//            }
        }
        System.out.println("分配完成: " + resultList + "    剩余图片：" + shengyuImage + "      总共分配了：" + fenpeiCount + "次");
    }

    public static String getGbkStr(byte[] bytes, int start, int end) {
        byte[] count = new byte[end - start];
        System.arraycopy(bytes, start, count, 0, end - start);
        return new String(count, CharsetUtil.CHARSET_GBK);
    }

    static boolean isPalindrome(int num) {
        if (num < 0) {
            return false;
        }
        if (num == 0) {
            return true;
        }
        if (num < 10) {
            return true;
        }
        String a = num + "";
        char[] charArray = a.toCharArray();
        if (charArray.length == 2) {
            return charArray[0] == charArray[1];
        }
        if (charArray.length % 2 == 0) {
            // 直接取中间两位数看是否一样
            int i = charArray.length / 2;
            return charArray[i - 1] == charArray[i];
        }
        // 双指针
        for (int i = 0; i < charArray.length; i++) {
            if (i == charArray.length / 2) {
                return true;
            }
            if (i < charArray.length / 2) {
                if (charArray[i] != charArray[charArray.length - 1 - i]) {
                    return false;
                }
            }
        }

        return true;
    }

    public static void Permutation(int[] chs, int start) {
        if (start == chs.length - 1) {

            System.out.println(Arrays.toString(chs));
            //如果已经到了数组的最后一个元素，前面的元素已经排好，输出。
        }
        for (int i = start; i <= chs.length - 1; i++) {
            //把第一个元素分别与后面的元素进行交换，递归的调用其子数组进行排序
            Swap(chs, i, start);
            Permutation(chs, start + 1);
            Swap(chs, i, start);
        }
    }

    public static void Swap(int[] chs, int i, int j) {
        int temp;
        temp = chs[i];
        chs[i] = chs[j];
        chs[j] = temp;
    }

    /**
     * 蛇形转小驼峰 goods_amount => goodsAmount
     */
    @Test
    public void snakeToCamel() {
        String snakeCase = "goods_amount_boss";
        String camel = Pattern.compile("_([a-z])")
                .matcher(snakeCase)
                .replaceAll(m -> m.group(1).toUpperCase());

        log.debug(String.format("源字符串：%s  替换后：%s", snakeCase, Character.toUpperCase(camel.charAt(0)) + camel.substring(1)));
    }

    /**
     * 小驼峰转蛇形
     * goodsAmount => goods_amount
     */
    @Test
    public void camelToKebab() {
        String camel = "GoodsAmountBoss";
        String camel2 = Character.toLowerCase(camel.charAt(0)) + camel.substring(1);
        String snakeCase = Pattern.compile("([A-Z])")
                .matcher(camel2)
                .replaceAll(m -> "_" + m.group(1).toLowerCase());

        log.debug(String.format("源字符串：%s  替换后：%s", camel, snakeCase));
        //Assert.isTrue(snakeCase.equals("goods_amount"),"2233");
    }

    @Test
    void test1() throws InterruptedException {

        ExecutorService executor = ExecutorBuilder.create()
                .setCorePoolSize(10)
                .setMaxPoolSize(10)
                .setWorkQueue(new LinkedBlockingQueue<>())
                .useSynchronousQueue()
                .build();
        CountDownLatch countDownLatch = new CountDownLatch(10);
        for (int i = 0; i < 10; i++) {
            executor.submit(new Runnable() {
                @Override
                public void run() {
                    log.warn("22");
                    ThreadUtil.safeSleep(1000L);
                    log.warn("33");
                    countDownLatch.countDown();
                }
            });
        }
        countDownLatch.await();
    }

    ThreadPoolTaskExecutor initExecutor(int coreSize, int maxSize, int queueSize, String prefix) {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        //配置核心线程数
        executor.setCorePoolSize(coreSize);
        //配置最大线程数
        executor.setMaxPoolSize(maxSize);
        //配置队列大小
        executor.setQueueCapacity(queueSize);
        //配置线程池中的线程的名称前缀
        executor.setThreadNamePrefix(prefix);
        //AbortPolicy（默认）：放弃任务并抛出RejectedExecutionException异常。
        //CallerRunsPolicy：由调用线程处理该任务。
        //DiscardPolicy：放弃任务，但是不抛出异常。可以配合这种模式进行自定义的处理方式。
        //DiscardOldestPolicy：放弃队列最早的未处理任务，然后重新尝试执行任务。
        executor.setRejectedExecutionHandler(new ThreadPoolExecutor.AbortPolicy());
        //执行初始化
        executor.initialize();
        return executor;
    }

    @Test
    void test2() throws InterruptedException {

        ThreadPoolTaskExecutor threadPoolTaskExecutor = initExecutor(10, 10, 50000, "---test");


        ExecutorService executor = ExecutorBuilder.create()
                .setCorePoolSize(10)
                .setWorkQueue(new LinkedBlockingQueue<>())
                .build();

        ArrayList<String> arrayList = new ArrayList<>();
        for (int i = 0; i < 10000; i++) {
            arrayList.add(String.valueOf(i));
        }
        CountDownLatch countDownLatch = new CountDownLatch(arrayList.size());
        for (String idex : arrayList) {
            // 处理
            try {
                executor.submit(() -> {
                    log.warn(idex);
                    countDownLatch.countDown();
                });
            } catch (TaskRejectedException e) {
                log.error(e.getMessage());
                countDownLatch.countDown();
            }
        }
        //主线程阻塞等待，等待处理结束
        countDownLatch.await();
    }

    @Data
    public static class Demo {
        private String name;
        private Integer age;
        private String address;
    }

}
