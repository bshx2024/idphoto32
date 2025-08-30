import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';

/**
 * HSL颜色接口
 */
interface HSLColor {
  h: number;
  s: number;
  l: number;
}

/**
 * RGB颜色接口
 */
interface RGBColor {
  r: number;
  g: number;
  b: number;
}

/**
 * 直方图接口
 */
interface Histogram {
  r: number[];
  g: number[];
  b: number[];
}

/**
 * 滤镜核心接口
 */
interface FilterKernel {
  matrix: number[];
  size: number;
}

/**
 * 颜色调整参数接口
 */
interface ColorAdjustmentParams {
  brightness: number;
  contrast: number;
  saturation: number;
  hue: number;
}

/**
 * 图像增强服务接口
 */
export interface ImageEnhancementService {
  /**
   * 美颜处理
   * @param image 原始图像
   * @param intensity 强度 (0-1)
   * @returns 美颜后的图像
   */
  beautify(image: ImageData, intensity: number): Promise<ImageData>;

  /**
   * 亮度调整
   * @param image 原始图像
   * @param brightness 亮度调整值 (-100 到 100)
   * @returns 调整后的图像
   */
  adjustBrightness(image: ImageData, brightness: number): Promise<ImageData>;

  /**
   * 对比度调整
   * @param image 原始图像
   * @param contrast 对比度调整值 (-100 到 100)
   * @returns 调整后的图像
   */
  adjustContrast(image: ImageData, contrast: number): Promise<ImageData>;

  /**
   * 饱和度调整
   * @param image 原始图像
   * @param saturation 饱和度调整值 (-100 到 100)
   * @returns 调整后的图像
   */
  adjustSaturation(image: ImageData, saturation: number): Promise<ImageData>;

  /**
   * 锐化处理
   * @param image 原始图像
   * @param intensity 锐化强度 (0-1)
   * @returns 锐化后的图像
   */
  sharpen(image: ImageData, intensity: number): Promise<ImageData>;

  /**
   * 降噪处理
   * @param image 原始图像
   * @param strength 降噪强度 (0-1)
   * @returns 降噪后的图像
   */
  denoise(image: ImageData, strength: number): Promise<ImageData>;

  /**
   * 自动色彩校正
   * @param image 原始图像
   * @returns 校正后的图像
   */
  autoColorCorrection(image: ImageData): Promise<ImageData>;

  /**
   * 肤色优化
   * @param image 原始图像
   * @param faceRect 人脸区域
   * @returns 优化后的图像
   */
  optimizeSkinTone(image: ImageData, faceRect?: FaceRect): Promise<ImageData>;
}

/**
 * 人脸区域接口
 */
interface FaceRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

/**
 * 图像增强服务实现
 */
export class ImageEnhancementServiceImpl implements ImageEnhancementService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  async beautify(image: ImageData, intensity: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `开始美颜处理，强度: ${intensity}`);

      // 验证参数
      this.validateIntensity(intensity);

      // 创建结果图像
      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      // 美颜处理：磨皮 + 提亮
      await this.applySkinSmoothing(result, intensity * 0.6);
      await this.adjustBrightness(result, intensity * 10);
      await this.adjustContrast(result, intensity * 5);

      this.logger.info('Enhancement', '美颜处理完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('美颜处理失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async adjustBrightness(image: ImageData, brightness: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `调整亮度: ${brightness}`);

      // 验证参数
      this.validateAdjustmentValue(brightness);

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      const adjustment = brightness * 2.55; // 转换为0-255范围

      for (let i = 0; i < result.data.length; i += 4) {
        result.data[i] = this.clamp(result.data[i] + adjustment);     // R
        result.data[i + 1] = this.clamp(result.data[i + 1] + adjustment); // G
        result.data[i + 2] = this.clamp(result.data[i + 2] + adjustment); // B
        // Alpha通道保持不变
      }

      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('亮度调整失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async adjustContrast(image: ImageData, contrast: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `调整对比度: ${contrast}`);

      this.validateAdjustmentValue(contrast);

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      const factor = (259 * (contrast + 255)) / (255 * (259 - contrast));

      for (let i = 0; i < result.data.length; i += 4) {
        result.data[i] = this.clamp(factor * (result.data[i] - 128) + 128);
        result.data[i + 1] = this.clamp(factor * (result.data[i + 1] - 128) + 128);
        result.data[i + 2] = this.clamp(factor * (result.data[i + 2] - 128) + 128);
      }

      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('对比度调整失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async adjustSaturation(image: ImageData, saturation: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `调整饱和度: ${saturation}`);

      this.validateAdjustmentValue(saturation);

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      const factor = (saturation + 100) / 100;

      for (let i = 0; i < result.data.length; i += 4) {
        const r = result.data[i];
        const g = result.data[i + 1];
        const b = result.data[i + 2];

        // 转换为HSL
        const hsl = this.rgbToHsl(r, g, b);
        
        // 调整饱和度
        hsl.s = this.clamp(hsl.s * factor, 0, 1);
        
        // 转换回RGB
        const rgb = this.hslToRgb(hsl.h, hsl.s, hsl.l);
        
        result.data[i] = rgb.r;
        result.data[i + 1] = rgb.g;
        result.data[i + 2] = rgb.b;
      }

      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('饱和度调整失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async sharpen(image: ImageData, intensity: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `锐化处理，强度: ${intensity}`);

      this.validateIntensity(intensity);

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      // 锐化卷积核
      const kernel = this.createSharpenKernel();

      this.applyConvolution(image.data, result.data, image.width, image.height, kernel.matrix, kernel.size);

      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('锐化处理失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async denoise(image: ImageData, strength: number): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', `降噪处理，强度: ${strength}`);

      this.validateIntensity(strength);

      // 使用双边滤波进行降噪
      return await this.applyBilateralFilter(image, strength);
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('降噪处理失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async autoColorCorrection(image: ImageData): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', '开始自动色彩校正');

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      // 计算直方图
      const histogram = this.calculateHistogram(image);
      
      // 自动白平衡
      await this.autoWhiteBalance(result, histogram);
      
      // 自动曝光校正
      await this.autoExposureCorrection(result, histogram);

      this.logger.info('Enhancement', '自动色彩校正完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('自动色彩校正失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  async optimizeSkinTone(image: ImageData, faceRect?: FaceRect): Promise<ImageData> {
    try {
      this.logger.info('Enhancement', '开始肤色优化');

      const result = new ImageData(
        image.width,
        image.height,
        new Uint8ClampedArray(image.data)
      );

      // 如果有人脸区域，重点优化该区域
      if (faceRect) {
        await this.optimizeFaceRegion(result, faceRect);
      } else {
        // 全图肤色优化
        await this.optimizeGlobalSkinTone(result);
      }

      this.logger.info('Enhancement', '肤色优化完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('肤色优化失败');
      this.logger.error('Enhancement', appError.message, error as Error);
      throw appError;
    }
  }

  // 私有方法
  private validateIntensity(intensity: number): void {
    if (intensity < 0 || intensity > 1) {
      throw this.errorHandler.createValidationError('强度值必须在0-1之间');
    }
  }

  private validateAdjustmentValue(value: number): void {
    if (value < -100 || value > 100) {
      throw this.errorHandler.createValidationError('调整值必须在-100到100之间');
    }
  }

  private clamp(value: number, min: number = 0, max: number = 255): number {
    return Math.max(min, Math.min(max, Math.round(value)));
  }

  private rgbToHsl(r: number, g: number, b: number): HSLColor {
    r /= 255;
    g /= 255;
    b /= 255;

    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    let h: number, s: number;
    const l = (max + min) / 2;

    if (max === min) {
      h = s = 0;
    } else {
      const d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);

      switch (max) {
        case r: h = (g - b) / d + (g < b ? 6 : 0); break;
        case g: h = (b - r) / d + 2; break;
        case b: h = (r - g) / d + 4; break;
        default: h = 0;
      }
      h /= 6;
    }

    const hslColor: HSLColor = { h, s, l };
    return hslColor;
  }

  private hslToRgb(h: number, s: number, l: number): RGBColor {
    let r: number, g: number, b: number;

    if (s === 0) {
      r = g = b = l;
    } else {
      const hue2rgb = (p: number, q: number, t: number) => {
        if (t < 0) t += 1;
        if (t > 1) t -= 1;
        if (t < 1/6) return p + (q - p) * 6 * t;
        if (t < 1/2) return q;
        if (t < 2/3) return p + (q - p) * (2/3 - t) * 6;
        return p;
      };

      const q = l < 0.5 ? l * (1 + s) : l + s - l * s;
      const p = 2 * l - q;
      r = hue2rgb(p, q, h + 1/3);
      g = hue2rgb(p, q, h);
      b = hue2rgb(p, q, h - 1/3);
    }

    const rgbColor: RGBColor = { r: Math.round(r * 255), g: Math.round(g * 255), b: Math.round(b * 255) };
    return rgbColor;
  }

  private applyConvolution(src: Uint8ClampedArray, dst: Uint8ClampedArray, width: number, height: number, kernel: number[], kernelSize: number): void {
    const half = Math.floor(kernelSize / 2);

    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        let r = 0, g = 0, b = 0;

        for (let ky = 0; ky < kernelSize; ky++) {
          for (let kx = 0; kx < kernelSize; kx++) {
            const px = Math.max(0, Math.min(width - 1, x + kx - half));
            const py = Math.max(0, Math.min(height - 1, y + ky - half));
            const srcIndex = (py * width + px) * 4;
            const kernelValue = kernel[ky * kernelSize + kx];

            r += src[srcIndex] * kernelValue;
            g += src[srcIndex + 1] * kernelValue;
            b += src[srcIndex + 2] * kernelValue;
          }
        }

        const dstIndex = (y * width + x) * 4;
        const totalWeight = r + g + b;
        if (totalWeight > 0) {
          dst[dstIndex] = Math.round(r / totalWeight);
          dst[dstIndex + 1] = Math.round(g / totalWeight);
          dst[dstIndex + 2] = Math.round(b / totalWeight);
        }
        dst[dstIndex + 3] = src[dstIndex + 3]; // 保持alpha
      }
    }
  }

  private async applySkinSmoothing(image: ImageData, intensity: number): Promise<void> {
    // 简化的磨皮算法：双边滤波
    const smoothed = await this.applyBilateralFilter(image, intensity);
    
    // 将结果复制回原图像
    for (let i = 0; i < image.data.length; i++) {
      image.data[i] = smoothed.data[i];
    }
  }

  private async applyBilateralFilter(image: ImageData, strength: number): Promise<ImageData> {
    const result = new ImageData(
      image.width,
      image.height,
      new Uint8ClampedArray(image.data)
    );

    const radius = Math.ceil(strength * 5);
    const sigmaColor = strength * 50;
    const sigmaSpace = strength * 50;

    for (let y = 0; y < image.height; y++) {
      for (let x = 0; x < image.width; x++) {
        let totalWeight = 0;
        let r = 0, g = 0, b = 0;

        const centerIndex = (y * image.width + x) * 4;
        const centerR = image.data[centerIndex];
        const centerG = image.data[centerIndex + 1];
        const centerB = image.data[centerIndex + 2];

        for (let dy = -radius; dy <= radius; dy++) {
          for (let dx = -radius; dx <= radius; dx++) {
            const nx = Math.max(0, Math.min(image.width - 1, x + dx));
            const ny = Math.max(0, Math.min(image.height - 1, y + dy));
            const nIndex = (ny * image.width + nx) * 4;

            const nR = image.data[nIndex];
            const nG = image.data[nIndex + 1];
            const nB = image.data[nIndex + 2];

            // 空间权重
            const spatialWeight = Math.exp(-(dx * dx + dy * dy) / (2 * sigmaSpace * sigmaSpace));
            
            // 颜色权重
            const colorDiff = Math.sqrt(
              (centerR - nR) * (centerR - nR) +
              (centerG - nG) * (centerG - nG) +
              (centerB - nB) * (centerB - nB)
            );
            const colorWeight = Math.exp(-(colorDiff * colorDiff) / (2 * sigmaColor * sigmaColor));

            const weight = spatialWeight * colorWeight;
            totalWeight += weight;

            r += nR * weight;
            g += nG * weight;
            b += nB * weight;
          }
        }

        if (totalWeight > 0) {
          result.data[centerIndex] = Math.round(r / totalWeight);
          result.data[centerIndex + 1] = Math.round(g / totalWeight);
          result.data[centerIndex + 2] = Math.round(b / totalWeight);
        }
      }
    }

    return result;
  }

  private calculateHistogram(image: ImageData): Histogram {
    const histogram: Histogram = {
      r: new Array(256).fill(0),
      g: new Array(256).fill(0),
      b: new Array(256).fill(0)
    };

    for (let i = 0; i < image.data.length; i += 4) {
      histogram.r[image.data[i]]++;
      histogram.g[image.data[i + 1]]++;
      histogram.b[image.data[i + 2]]++;
    }

    return histogram;
  }

  private async autoWhiteBalance(image: ImageData, histogram: Histogram): Promise<void> {
    // 计算各通道的平均值
    const totalPixels = image.width * image.height;
    let avgR = 0, avgG = 0, avgB = 0;

    for (let i = 0; i < 256; i++) {
      avgR += i * histogram.r[i];
      avgG += i * histogram.g[i];
      avgB += i * histogram.b[i];
    }

    avgR /= totalPixels;
    avgG /= totalPixels;
    avgB /= totalPixels;

    // 计算调整系数
    const grayTarget = (avgR + avgG + avgB) / 3;
    const rFactor = grayTarget / avgR;
    const gFactor = grayTarget / avgG;
    const bFactor = grayTarget / avgB;

    // 应用白平衡
    for (let i = 0; i < image.data.length; i += 4) {
      image.data[i] = this.clamp(image.data[i] * rFactor);
      image.data[i + 1] = this.clamp(image.data[i + 1] * gFactor);
      image.data[i + 2] = this.clamp(image.data[i + 2] * bFactor);
    }
  }

  private async autoExposureCorrection(image: ImageData, histogram: Histogram): Promise<void> {
    // 计算亮度直方图
    const luminanceHist: number[] = new Array(256).fill(0);
    
    for (let i = 0; i < image.data.length; i += 4) {
      const luminance = Math.round(0.299 * image.data[i] + 0.587 * image.data[i + 1] + 0.114 * image.data[i + 2]);
      luminanceHist[luminance]++;
    }

    // 计算累积分布
    const cdf: number[] = new Array(256);
    cdf[0] = luminanceHist[0];
    for (let i = 1; i < 256; i++) {
      cdf[i] = cdf[i - 1] + luminanceHist[i];
    }

    // 直方图均衡化
    const totalPixels = image.width * image.height;
    for (let i = 0; i < image.data.length; i += 4) {
      const luminance = Math.round(0.299 * image.data[i] + 0.587 * image.data[i + 1] + 0.114 * image.data[i + 2]);
      const newLuminance = Math.round((cdf[luminance] / totalPixels) * 255);
      
      if (luminance > 0) {
        const factor = newLuminance / luminance;
        image.data[i] = this.clamp(image.data[i] * factor);
        image.data[i + 1] = this.clamp(image.data[i + 1] * factor);
        image.data[i + 2] = this.clamp(image.data[i + 2] * factor);
      }
    }
  }

  private async optimizeFaceRegion(image: ImageData, faceRect: FaceRect): Promise<void> {
    // 在人脸区域应用肤色优化
    for (let y = faceRect.y; y < faceRect.y + faceRect.height && y < image.height; y++) {
      for (let x = faceRect.x; x < faceRect.x + faceRect.width && x < image.width; x++) {
        const index = (y * image.width + x) * 4;
        
        // 检测是否为肤色
        if (this.isSkinColor(image.data[index], image.data[index + 1], image.data[index + 2])) {
          // 应用肤色优化
          const optimized = this.optimizeSkinPixel(image.data[index], image.data[index + 1], image.data[index + 2]);
          image.data[index] = optimized.r;
          image.data[index + 1] = optimized.g;
          image.data[index + 2] = optimized.b;
        }
      }
    }
  }

  private async optimizeGlobalSkinTone(image: ImageData): Promise<void> {
    for (let i = 0; i < image.data.length; i += 4) {
      if (this.isSkinColor(image.data[i], image.data[i + 1], image.data[i + 2])) {
        const optimized = this.optimizeSkinPixel(image.data[i], image.data[i + 1], image.data[i + 2]);
        image.data[i] = optimized.r;
        image.data[i + 1] = optimized.g;
        image.data[i + 2] = optimized.b;
      }
    }
  }

  private isSkinColor(r: number, g: number, b: number): boolean {
    // 简化的肤色检测算法
    const rg = r - g;
    const rb = r - b;
    const gb = g - b;
    
    return r > 95 && g > 40 && b > 20 &&
           Math.max(r, g, b) - Math.min(r, g, b) > 15 &&
           Math.abs(rg) > 15 && r > g && r > b;
  }

  private optimizeSkinPixel(r: number, g: number, b: number): RGBColor {
    // 肤色优化：略微增加红色和黄色，减少青色
    const hsl = this.rgbToHsl(r, g, b);
    
    // 调整色相，使肤色更自然
    if (hsl.h >= 0.02 && hsl.h <= 0.1) { // 肤色色相范围
      hsl.s = Math.min(1, hsl.s * 1.1); // 略微增加饱和度
      hsl.l = Math.min(1, hsl.l * 1.05); // 略微提亮
    }
    
    return this.hslToRgb(hsl.h, hsl.s, hsl.l);
  }

  private createSharpenKernel(): FilterKernel {
    return {
      matrix: [
        0, -1, 0,
        -1, 5, -1,
        0, -1, 0
      ],
      size: 3
    };
  }
}
