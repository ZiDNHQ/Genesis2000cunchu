package com.wlf.admin.image;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.Getter;

import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.geom.AffineTransform;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;
import java.util.*;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 图片合成服务
 */
public class ImageCompositionService {

    // 使用缓存提高重复渲染效率
    private static final Map<String, BufferedImage> imageCache = new ConcurrentHashMap<>();

    /**
     * 合成多张图片
     *
     * @param layers       图层列表
     * @param canvasWidth  画布宽度
     * @param canvasHeight 画布高度
     * @param outputFormat 输出格式 (e.g., "png", "jpg")
     * @return 合成后的图片
     */
    public static BufferedImage composeImages(List<ImageLayer> layers,
                                              int canvasWidth,
                                              int canvasHeight,
                                              String outputFormat) {
        // 1. 按层级排序（zIndex从小到大）
        layers.sort(Comparator.comparingInt(ImageLayer::getZIndex));

        // 2. 创建目标画布
        BufferedImage canvas = new BufferedImage(
                canvasWidth,
                canvasHeight,
                BufferedImage.TYPE_INT_ARGB); // 支持透明背景

        Graphics2D g2d = canvas.createGraphics();

        try {
            // 3. 设置渲染质量
            g2d.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
            g2d.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
            g2d.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);

            // 4. 绘制所有图层

            renderLayersParallel(g2d, layers);
        } finally {
            g2d.dispose(); // 确保释放资源
        }

        return canvas;
    }

    /**
     * 渲染单个图层
     */
    private static void renderLayer(Graphics2D g2d, ImageLayer layer) {
        BufferedImage original = layer.getImage();

        // 如果需要缩放
        if (layer.getWidth() != original.getWidth() || layer.getHeight() != original.getHeight()) {
            BufferedImage scaled = scaleImage(original, layer.getWidth(), layer.getHeight());
            g2d.drawImage(scaled, layer.getX(), layer.getY(), null);
        } else {
            g2d.drawImage(original, layer.getX(), layer.getY(), null);
        }
    }

    /**
     * 高质量图片缩放
     */
    private static BufferedImage scaleImage(BufferedImage original, int targetWidth, int targetHeight) {
        BufferedImage scaled = new BufferedImage(targetWidth, targetHeight, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g2d = scaled.createGraphics();

        try {
            g2d.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
            g2d.drawImage(original, 0, 0, targetWidth, targetHeight, null);
        } finally {
            g2d.dispose();
        }

        return scaled;
    }

    /**
     * 保存图片到文件
     */
    public static void saveImage(BufferedImage image, String filePath, String format) throws IOException {
        File output = new File(filePath);
        ImageIO.write(image, format, output);
    }

    /**
     * 加载图片
     */
    public static BufferedImage loadImage(String filePath) throws IOException {
        return ImageIO.read(new File(filePath));
    }

    // 根据需求选择最佳图片格式
    public static int getOptimalImageType(boolean hasAlpha) {
        if (hasAlpha) {
            return BufferedImage.TYPE_INT_ARGB;
        } else {
            return GraphicsEnvironment.isHeadless() ?
                    BufferedImage.TYPE_INT_RGB :
                    BufferedImage.TYPE_3BYTE_BGR;
        }
    }

    // 使用并行处理优化图层渲染
    private static void renderLayersParallel(Graphics2D g2d, List<ImageLayer> layers) {
        layers.parallelStream().forEach(layer -> {
            synchronized (g2d) { // 确保线程安全
                renderLayer(g2d, layer);
            }
        });
    }

    public static BufferedImage getCachedImage(String path) throws IOException {
        return imageCache.computeIfAbsent(path, k -> {
            try {
                return loadImage(k);
            } catch (IOException e) {
                throw new RuntimeException("图片加载失败", e);
            }
        });
    }

    // 支持图层透明度
    private static void renderLayerWithAlpha(Graphics2D g2d, ImageLayer layer, float alpha) {
        Composite originalComposite = g2d.getComposite();
        g2d.setComposite(AlphaComposite.getInstance(AlphaComposite.SRC_OVER, alpha));
        renderLayer(g2d, layer);
        g2d.setComposite(originalComposite);
    }

    // 支持图层旋转
    private static void renderRotatedLayer(Graphics2D g2d, ImageLayer layer, double angle) {
        AffineTransform originalTransform = g2d.getTransform();

        // 计算旋转中心点
        int centerX = layer.getX() + layer.getWidth() / 2;
        int centerY = layer.getY() + layer.getHeight() / 2;

        // 应用旋转
        g2d.rotate(Math.toRadians(angle), centerX, centerY);
        renderLayer(g2d, layer);

        // 恢复原始变换
        g2d.setTransform(originalTransform);
    }

    /**
     * 示例用法
     */
    public static void main(String[] args) {
        try {
            // 1. 准备图层
            List<ImageLayer> layers = new ArrayList<>();

            // 背景层 (zIndex=0)
            BufferedImage bg = getCachedImage("C:/Users/wlf18/Downloads/image/background.png");
            layers.add(new ImageLayer(bg, 0, 0, 1000 * 10, 1000 * 10, 0));

            // 中间层 (zIndex=1)
            BufferedImage middle = getCachedImage("C:/Users/wlf18/Downloads/image/middle.png");
            layers.add(new ImageLayer(middle, 100 * 10, 100* 10, 300 * 10, 200 * 10, 1));

            // 前景层 (zIndex=2)
            BufferedImage foreground = getCachedImage("C:/Users/wlf18/Downloads/image/foreground.png");
            layers.add(new ImageLayer(foreground, 200* 10, 200* 10, 300 * 10, 300 * 10, 2));

            // 2. 合成图片
            BufferedImage result = composeImages(layers, 1000* 10, 1000* 10, "png");

            // 3. 保存结果
            saveImage(result, "C:/Users/wlf18/Downloads/image/composite.png", "png");

            System.out.println("图片合成成功！");
        } catch (IOException e) {
            System.err.println("图片处理失败: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * 图片图层参数类
     */
    @Data
    @AllArgsConstructor
    public static class ImageLayer {
        // Getters
        private BufferedImage image;
        private int x;
        private int y;
        private int width;
        private int height;
        private int zIndex;
    }
}