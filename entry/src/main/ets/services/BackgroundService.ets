import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';
import { ConfigService } from './ConfigService';
import { BackgroundConfig } from '../common/types/PhotoTypes';

/**
 * 渐变配置接口
 */
interface GradientConfig {
  colors: string[];
  direction: string;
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
 * 颜色值接口
 */
interface ColorValue {
  r: number;
  g: number;
  b: number;
  a?: number;
}

/**
 * 背景处理服务接口
 */
export interface BackgroundService {
  /**
   * 替换背景颜色
   * @param originalImage 原始图像
   * @param maskImage 抠图mask
   * @param backgroundColor 背景颜色
   * @returns 处理后的图像
   */
  replaceBackgroundColor(originalImage: ImageData, maskImage: ImageData, backgroundColor: string): Promise<ImageData>;

  /**
   * 替换背景图片
   * @param originalImage 原始图像
   * @param maskImage 抠图mask
   * @param backgroundImage 背景图片
   * @returns 处理后的图像
   */
  replaceBackgroundImage(originalImage: ImageData, maskImage: ImageData, backgroundImage: ImageData): Promise<ImageData>;

  /**
   * 生成渐变背景
   * @param originalImage 原始图像
   * @param maskImage 抠图mask
   * @param gradientColors 渐变颜色数组
   * @param direction 渐变方向
   * @returns 处理后的图像
   */
  replaceBackgroundGradient(originalImage: ImageData, maskImage: ImageData, gradientColors: string[], direction: GradientDirection): Promise<ImageData>;

  /**
   * 模糊背景
   * @param originalImage 原始图像
   * @param maskImage 抠图mask
   * @param blurRadius 模糊半径
   * @returns 处理后的图像
   */
  blurBackground(originalImage: ImageData, maskImage: ImageData, blurRadius: number): Promise<ImageData>;

  /**
   * 生成背景图像
   * @param backgroundConfig 背景配置
   * @param width 图像宽度
   * @param height 图像高度
   * @returns 生成的背景图像
   */
  generateBackground(backgroundConfig: BackgroundConfig, width: number, height: number): Promise<ImageData>;
}

/**
 * 渐变方向枚举
 */
export enum GradientDirection {
  HORIZONTAL = 'horizontal',
  VERTICAL = 'vertical',
  DIAGONAL = 'diagonal',
  RADIAL = 'radial'
}

/**
 * 背景处理服务实现
 */
export class BackgroundServiceImpl implements BackgroundService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  async replaceBackgroundColor(originalImage: ImageData, maskImage: ImageData, backgroundColor: string): Promise<ImageData> {
    try {
      this.logger.info('Background', `开始替换背景颜色: ${backgroundColor}`);

      // 验证输入参数
      this.validateInputs(originalImage, maskImage);

      // 解析背景颜色
      const bgColor: RGBColor = this.parseColor(backgroundColor);

      // 创建结果图像
      const result = new ImageData(
        originalImage.width,
        originalImage.height,
        new Uint8ClampedArray(originalImage.data)
      );

      // 应用背景替换
      for (let i = 0; i < maskImage.data.length; i += 4) {
        const alpha = maskImage.data[i + 3]; // mask的alpha通道
        const maskValue = alpha / 255; // 归一化到0-1

        if (maskValue < 0.5) { // 背景区域
          result.data[i] = bgColor.r;     // R
          result.data[i + 1] = bgColor.g; // G
          result.data[i + 2] = bgColor.b; // B
          result.data[i + 3] = 255;       // A
        }
        // 前景区域保持原样
      }

      this.logger.info('Background', '背景颜色替换完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('背景颜色替换失败');
      this.logger.error('Background', appError.message, error as Error);
      throw appError;
    }
  }

  async replaceBackgroundImage(originalImage: ImageData, maskImage: ImageData, backgroundImage: ImageData): Promise<ImageData> {
    try {
      this.logger.info('Background', '开始替换背景图片');

      // 验证输入参数
      this.validateInputs(originalImage, maskImage);

      // 调整背景图片尺寸
      const resizedBackground: ImageData = await this.resizeImage(backgroundImage, originalImage.width, originalImage.height);

      // 创建结果图像
      const result = new ImageData(
        originalImage.width,
        originalImage.height,
        new Uint8ClampedArray(originalImage.data)
      );

      // 应用背景替换
      for (let i = 0; i < maskImage.data.length; i += 4) {
        const alpha = maskImage.data[i + 3];
        const maskValue = alpha / 255;

        if (maskValue < 0.5) { // 背景区域
          result.data[i] = resizedBackground.data[i];         // R
          result.data[i + 1] = resizedBackground.data[i + 1]; // G
          result.data[i + 2] = resizedBackground.data[i + 2]; // B
          result.data[i + 3] = 255;                           // A
        }
        // 前景区域保持原样
      }

      this.logger.info('Background', '背景图片替换完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('背景图片替换失败');
      this.logger.error('Background', appError.message, error as Error);
      throw appError;
    }
  }

  async replaceBackgroundGradient(originalImage: ImageData, maskImage: ImageData, gradientColors: string[], direction: GradientDirection): Promise<ImageData> {
    try {
      this.logger.info('Background', `开始生成渐变背景: ${direction}`);

      // 验证输入参数
      this.validateInputs(originalImage, maskImage);

      if (gradientColors.length < 2) {
        throw this.errorHandler.createValidationError('渐变需要至少2种颜色');
      }

      // 生成渐变背景
      const gradientBackground: ImageData = this.generateGradientBackground(
        originalImage.width,
        originalImage.height,
        gradientColors,
        direction
      );

      // 应用背景替换
      return await this.replaceBackgroundImage(originalImage, maskImage, gradientBackground);
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('渐变背景生成失败');
      this.logger.error('Background', appError.message, error as Error);
      throw appError;
    }
  }

  async blurBackground(originalImage: ImageData, maskImage: ImageData, blurRadius: number): Promise<ImageData> {
    try {
      this.logger.info('Background', `开始模糊背景，半径: ${blurRadius}`);

      // 验证输入参数
      this.validateInputs(originalImage, maskImage);

      // 创建模糊后的背景
      const blurredImage: ImageData = await this.applyGaussianBlur(originalImage, blurRadius);

      // 创建结果图像
      const result = new ImageData(
        originalImage.width,
        originalImage.height,
        new Uint8ClampedArray(originalImage.data)
      );

      // 应用背景模糊
      for (let i = 0; i < maskImage.data.length; i += 4) {
        const alpha = maskImage.data[i + 3];
        const maskValue = alpha / 255;

        if (maskValue < 0.5) { // 背景区域使用模糊图像
          result.data[i] = blurredImage.data[i];         // R
          result.data[i + 1] = blurredImage.data[i + 1]; // G
          result.data[i + 2] = blurredImage.data[i + 2]; // B
          result.data[i + 3] = 255;                      // A
        }
        // 前景区域保持原样
      }

      this.logger.info('Background', '背景模糊完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('背景模糊失败');
      this.logger.error('Background', appError.message, error as Error);
      throw appError;
    }
  }

  // 私有方法
  private validateInputs(originalImage: ImageData, maskImage: ImageData): void {
    if (!originalImage || !maskImage) {
      throw this.errorHandler.createValidationError('图像数据不能为空');
    }

    if (originalImage.width !== maskImage.width || originalImage.height !== maskImage.height) {
      throw this.errorHandler.createValidationError('原图和mask尺寸不匹配');
    }
  }


  private parseColor(colorString: string): RGBColor {
    // 支持多种颜色格式
    if (colorString.startsWith('#')) {
      // 十六进制格式
      const hex = colorString.slice(1);
      if (hex.length === 3) {
        const rgbColor: RGBColor = {
          r: parseInt(hex[0] + hex[0], 16),
          g: parseInt(hex[1] + hex[1], 16),
          b: parseInt(hex[2] + hex[2], 16)
        };
        return rgbColor;
      } else if (hex.length === 6) {
        const rgbColor: RGBColor = {
          r: parseInt(hex.slice(0, 2), 16),
          g: parseInt(hex.slice(2, 4), 16),
          b: parseInt(hex.slice(4, 6), 16)
        };
        return rgbColor;
      }
    } else if (colorString.startsWith('rgb')) {
      // RGB格式
      const match = colorString.match(/rgb\((\d+),\s*(\d+),\s*(\d+)\)/);
      if (match) {
        const rgbColor: RGBColor = {
          r: parseInt(match[1]),
          g: parseInt(match[2]),
          b: parseInt(match[3])
        };
        return rgbColor;
      }
    }

    // 默认白色
    const defaultColor: RGBColor = { r: 255, g: 255, b: 255 };
    return defaultColor;
  }

  private async resizeImage(image: ImageData, targetWidth: number, targetHeight: number): Promise<ImageData> {
    // 简单的最近邻插值调整尺寸
    const result = new ImageData(targetWidth, targetHeight);
    const xRatio = image.width / targetWidth;
    const yRatio = image.height / targetHeight;

    for (let y = 0; y < targetHeight; y++) {
      for (let x = 0; x < targetWidth; x++) {
        const srcX = Math.floor(x * xRatio);
        const srcY = Math.floor(y * yRatio);
        
        const srcIndex = (srcY * image.width + srcX) * 4;
        const dstIndex = (y * targetWidth + x) * 4;

        result.data[dstIndex] = image.data[srcIndex];         // R
        result.data[dstIndex + 1] = image.data[srcIndex + 1]; // G
        result.data[dstIndex + 2] = image.data[srcIndex + 2]; // B
        result.data[dstIndex + 3] = image.data[srcIndex + 3]; // A
      }
    }

    return result;
  }

  private generateGradientBackground(width: number, height: number, colors: string[], direction: GradientDirection): ImageData {
    const buffer = new Uint8ClampedArray(width * height * 4);
    const imageData = new ImageData(width, height, buffer);
    const parsedColors: RGBColor[] = colors.map((color: string): RGBColor => this.parseColor(color));

    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        let t = 0; // 插值参数

        switch (direction) {
          case GradientDirection.HORIZONTAL:
            t = x / (width - 1);
            break;
          case GradientDirection.VERTICAL:
            t = y / (height - 1);
            break;
          case GradientDirection.DIAGONAL:
            t = (x + y) / (width + height - 2);
            break;
          case GradientDirection.RADIAL:
            const centerX = width / 2;
            const centerY = height / 2;
            const maxDistance = Math.sqrt(centerX * centerX + centerY * centerY);
            const distance = Math.sqrt((x - centerX) * (x - centerX) + (y - centerY) * (y - centerY));
            t = distance / maxDistance;
            break;
        }

        // 计算颜色插值
        const colorIndex = Math.min(Math.floor(t * (parsedColors.length - 1)), parsedColors.length - 2);
        const localT = (t * (parsedColors.length - 1)) - colorIndex;
        
        const color1: RGBColor = parsedColors[colorIndex];
        const color2: RGBColor = parsedColors[colorIndex + 1];

        const r = Math.round(color1.r + (color2.r - color1.r) * localT);
        const g = Math.round(color1.g + (color2.g - color1.g) * localT);
        const b = Math.round(color1.b + (color2.b - color1.b) * localT);

        const index = (y * width + x) * 4;
        buffer[index] = r;
        buffer[index + 1] = g;
        buffer[index + 2] = b;
        buffer[index + 3] = 255;
      }
    }

    // Copy buffer data to imageData
    for (let i = 0; i < buffer.length; i++) {
      imageData.data[i] = buffer[i];
    }
    return imageData;
  }

  private async applyGaussianBlur(image: ImageData, radius: number): Promise<ImageData> {
    // 简化的高斯模糊实现
    const result = new ImageData(
      image.width,
      image.height,
      new Uint8ClampedArray(image.data)
    );

    const kernelSize = Math.ceil(radius * 2) * 2 + 1;
    const kernel = this.generateGaussianKernel(kernelSize, radius);

    // 水平模糊
    const temp = new Uint8ClampedArray(image.data);
    this.applyConvolution(image.data, temp, image.width, image.height, kernel, true);

    // 垂直模糊
    this.applyConvolution(temp, result.data, image.width, image.height, kernel, false);

    return result;
  }

  private generateGaussianKernel(size: number, sigma: number): number[] {
    const kernel: number[] = new Array(size);
    const center = Math.floor(size / 2);
    let sum = 0;

    for (let i = 0; i < size; i++) {
      const x = i - center;
      kernel[i] = Math.exp(-(x * x) / (2 * sigma * sigma));
      sum += kernel[i];
    }

    // 归一化
    for (let i = 0; i < size; i++) {
      kernel[i] /= sum;
    }

    return kernel;
  }

  private applyConvolution(src: Uint8ClampedArray, dst: Uint8ClampedArray, width: number, height: number, kernel: number[], horizontal: boolean): void {
    const kernelSize = kernel.length;
    const radius = Math.floor(kernelSize / 2);

    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        let r = 0, g = 0, b = 0, a = 0;

        for (let k = 0; k < kernelSize; k++) {
          let sampleX = x;
          let sampleY = y;

          if (horizontal) {
            sampleX = Math.max(0, Math.min(width - 1, x + k - radius));
          } else {
            sampleY = Math.max(0, Math.min(height - 1, y + k - radius));
          }

          const sampleIndex = (sampleY * width + sampleX) * 4;
          const weight = kernel[k];

          r += src[sampleIndex] * weight;
          g += src[sampleIndex + 1] * weight;
          b += src[sampleIndex + 2] * weight;
          a += src[sampleIndex + 3] * weight;
        }

        const dstIndex = (y * width + x) * 4;
        dst[dstIndex] = Math.round(r);
        dst[dstIndex + 1] = Math.round(g);
        dst[dstIndex + 2] = Math.round(b);
        dst[dstIndex + 3] = Math.round(a);
      }
    }
  }

  async generateBackground(backgroundConfig: BackgroundConfig, width: number, height: number): Promise<ImageData> {
    try {
      this.logger.info('Background', `生成背景图像: ${width}x${height}`);
      
      // 创建背景图像数据
      const imageDataArray = new Uint8ClampedArray(width * height * 4);
      
      // 根据配置类型生成不同背景
      if (backgroundConfig && backgroundConfig.type === 'solid') {
        const color: RGBColor = this.parseColor(backgroundConfig.solidColor || '#FFFFFF');
        for (let i = 0; i < imageDataArray.length; i += 4) {
          imageDataArray[i] = color.r;
          imageDataArray[i + 1] = color.g;
          imageDataArray[i + 2] = color.b;
          imageDataArray[i + 3] = 255;
        }
      } else if (backgroundConfig && backgroundConfig.type === 'gradient') {
        const gradientImage: ImageData = this.generateGradientBackground(width, height, backgroundConfig.gradientColors || ['#FFFFFF', '#000000'], GradientDirection.VERTICAL);
        for (let i = 0; i < imageDataArray.length; i++) {
          imageDataArray[i] = gradientImage.data[i];
        }
      } else {
        // 默认白色背景
        for (let i = 0; i < imageDataArray.length; i += 4) {
          imageDataArray[i] = 255;
          imageDataArray[i + 1] = 255;
          imageDataArray[i + 2] = 255;
          imageDataArray[i + 3] = 255;
        }
      }
      
      return new ImageData(width, height, imageDataArray);
    } catch (error) {
      this.logger.error('Background', '生成背景失败', error as Error);
      throw new Error('生成背景图像失败');
    }
  }
}
