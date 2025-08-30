import { Logger } from '../common/utils/Logger';
import { ErrorHandler, AppError } from '../common/utils/ErrorHandler';
import { FileManagerService } from './FileManagerService';

/**
 * 结果预览服务接口
 */
export interface ResultPreviewService {
  /**
   * 创建预览图像
   * @param originalImage 原始图像
   * @param processedImage 处理后图像
   * @param options 预览选项
   * @returns 预览图像数据
   */
  createPreview(originalImage: ImageData, processedImage: ImageData, options: PreviewOptions): Promise<PreviewResult>;

  /**
   * 保存处理结果
   * @param image 图像数据
   * @param saveOptions 保存选项
   * @returns 保存路径
   */
  saveResult(image: ImageData, saveOptions: SaveOptions): Promise<string>;

  /**
   * 批量保存
   * @param images 图像数组
   * @param saveOptions 保存选项
   * @returns 保存路径数组
   */
  batchSave(images: ImageData[], saveOptions: SaveOptions): Promise<string[]>;

  /**
   * 生成缩略图
   * @param image 原始图像
   * @param size 缩略图尺寸
   * @returns 缩略图数据
   */
  generateThumbnail(image: ImageData, size: ThumbnailSize): Promise<ImageData>;

  /**
   * 创建对比预览
   * @param beforeImage 处理前图像
   * @param afterImage 处理后图像
   * @returns 对比预览图像
   */
  createComparisonPreview(beforeImage: ImageData, afterImage: ImageData): Promise<ImageData>;
}

/**
 * 预览选项接口
 */
export interface PreviewOptions {
  showOriginal: boolean;
  showProcessed: boolean;
  showComparison: boolean;
  thumbnailSize: ThumbnailSize;
  watermark?: WatermarkConfig;
}

/**
 * 保存选项接口
 */
export interface SaveOptions {
  format: 'JPEG' | 'PNG' | 'WEBP';
  quality: number; // 0-100
  fileName?: string;
  directory?: string;
  addTimestamp: boolean;
  addWatermark: boolean;
  watermarkConfig?: WatermarkConfig;
}

/**
 * 缩略图尺寸接口
 */
export interface ThumbnailSize {
  width: number;
  height: number;
  maintainAspectRatio: boolean;
}

/**
 * 水印配置接口
 */
export interface WatermarkConfig {
  text: string;
  position: 'top-left' | 'top-right' | 'bottom-left' | 'bottom-right' | 'center';
  fontSize: number;
  color: string;
  opacity: number;
  fontFamily?: string;
}

/**
 * 预览结果接口
 */
export interface PreviewResult {
  previewImage: ImageData;
  originalThumbnail?: ImageData;
  processedThumbnail?: ImageData;
  comparisonImage?: ImageData;
  metadata: PreviewMetadata;
}

/**
 * 尺寸接口
 */
export interface Size {
  width: number;
  height: number;
}

/**
 * 预览元数据接口
 */
export interface PreviewMetadata {
  originalSize: Size;
  processedSize: Size;
  fileSize: number;
  processingTime: number;
  timestamp: Date;
}

/**
 * 位置接口
 */
interface Position {
  x: number;
  y: number;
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
 * 结果预览服务实现
 */
export class ResultPreviewServiceImpl implements ResultPreviewService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();
  private fileManager: FileManagerService;

  constructor() {
    this.fileManager = new FileManagerService();
  }

  async createPreview(originalImage: ImageData, processedImage: ImageData, options: PreviewOptions): Promise<PreviewResult> {
    try {
      this.logger.info('ResultPreview', '创建结果预览');

      const startTime = Date.now();
      
      // 生成主预览图像
      let previewImage: ImageData;
      if (options.showComparison) {
        previewImage = await this.createComparisonPreview(originalImage, processedImage);
      } else if (options.showProcessed) {
        previewImage = processedImage;
      } else {
        previewImage = originalImage;
      }

      // 生成缩略图
      const originalThumbnail = options.showOriginal ? 
        await this.generateThumbnail(originalImage, options.thumbnailSize) : undefined;
      
      const processedThumbnail = options.showProcessed ? 
        await this.generateThumbnail(processedImage, options.thumbnailSize) : undefined;

      // 生成对比图像
      const comparisonImage = options.showComparison ? 
        await this.createComparisonPreview(originalImage, processedImage) : undefined;

      // 添加水印
      if (options.watermark) {
        previewImage = await this.addWatermark(previewImage, options.watermark);
      }

      const processingTime = Date.now() - startTime;

      // 创建元数据
      const metadata: PreviewMetadata = {
        originalSize: { width: originalImage.width, height: originalImage.height } as Size,
        processedSize: { width: processedImage.width, height: processedImage.height } as Size,
        fileSize: this.estimateFileSize(processedImage),
        processingTime,
        timestamp: new Date()
      };

      this.logger.info('ResultPreview', `预览创建完成，耗时: ${processingTime}ms`);

      return {
        previewImage,
        originalThumbnail,
        processedThumbnail,
        comparisonImage,
        metadata
      };
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('预览创建失败');
      this.logger.error('ResultPreview', appError.message, error as Error);
      throw appError;
    }
  }

  async saveResult(image: ImageData, saveOptions: SaveOptions): Promise<string> {
    try {
      this.logger.info('ResultPreview', `保存结果，格式: ${saveOptions.format}`);

      // 生成文件名
      const fileName = this.generateFileName(saveOptions);
      
      // 添加水印
      let finalImage = image;
      if (saveOptions.addWatermark && saveOptions.watermarkConfig) {
        finalImage = await this.addWatermark(image, saveOptions.watermarkConfig);
      }

      // 转换为指定格式并保存
      const filePath = await this.saveImageToFile(finalImage, fileName, saveOptions);

      this.logger.info('ResultPreview', `结果已保存: ${filePath}`);
      return filePath;
    } catch (error) {
      const appError = this.errorHandler.createFileError('结果保存失败');
      this.logger.error('ResultPreview', appError.message, error as Error);
      throw appError;
    }
  }

  async batchSave(images: ImageData[], saveOptions: SaveOptions): Promise<string[]> {
    try {
      this.logger.info('ResultPreview', `批量保存 ${images.length} 张图片`);

      const savedPaths: string[] = [];
      
      for (let i = 0; i < images.length; i++) {
        const batchOptions: SaveOptions = {
          format: saveOptions.format,
          quality: saveOptions.quality,
          fileName: saveOptions.fileName,
          directory: saveOptions.directory,
          addTimestamp: saveOptions.addTimestamp,
          addWatermark: saveOptions.addWatermark,
          watermarkConfig: saveOptions.watermarkConfig
        };
        
        // 为批量保存添加序号
        if (batchOptions.fileName) {
          const parts = batchOptions.fileName.split('.');
          if (parts.length > 1) {
            parts[parts.length - 2] += `_${i + 1}`;
            batchOptions.fileName = parts.join('.');
          } else {
            batchOptions.fileName += `_${i + 1}`;
          }
        }

        const savedPath = await this.saveResult(images[i], batchOptions);
        savedPaths.push(savedPath);
      }

      this.logger.info('ResultPreview', `批量保存完成，共保存 ${savedPaths.length} 个文件`);
      return savedPaths;
    } catch (error) {
      const appError = this.errorHandler.createFileError('批量保存失败');
      this.logger.error('ResultPreview', appError.message, error as Error);
      throw appError;
    }
  }

  async generateThumbnail(image: ImageData, size: ThumbnailSize): Promise<ImageData> {
    try {
      let targetWidth = size.width;
      let targetHeight = size.height;

      if (size.maintainAspectRatio) {
        const aspectRatio = image.width / image.height;
        if (aspectRatio > 1) {
          // 宽图
          targetHeight = Math.round(targetWidth / aspectRatio);
        } else {
          // 高图
          targetWidth = Math.round(targetHeight * aspectRatio);
        }
      }

      return await this.resizeImage(image, targetWidth, targetHeight);
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('缩略图生成失败');
      this.logger.error('ResultPreview', appError.message, error as Error);
      throw appError;
    }
  }

  async createComparisonPreview(beforeImage: ImageData, afterImage: ImageData): Promise<ImageData> {
    try {
      // 确保两张图片尺寸一致
      const maxWidth = Math.max(beforeImage.width, afterImage.width);
      const maxHeight = Math.max(beforeImage.height, afterImage.height);

      const resizedBefore = await this.resizeImage(beforeImage, maxWidth, maxHeight);
      const resizedAfter = await this.resizeImage(afterImage, maxWidth, maxHeight);

      // 创建并排对比图像
      const comparisonWidth = maxWidth * 2 + 20; // 中间留20像素间隔
      const comparisonHeight = maxHeight + 60; // 顶部留60像素用于标题

      const comparisonBuffer = new Uint8ClampedArray(comparisonWidth * comparisonHeight * 4);
      const comparison = new ImageData(comparisonWidth, comparisonHeight, comparisonBuffer);
      
      // 填充白色背景
      this.fillBackground(comparison, '#FFFFFF');

      // 添加标题
      await this.drawText(comparison, '处理前', 10, 30, '#333333', 24);
      await this.drawText(comparison, '处理后', maxWidth + 30, 30, '#333333', 24);

      // 放置图像
      await this.placeImage(comparison, resizedBefore, 0, 60);
      await this.placeImage(comparison, resizedAfter, maxWidth + 20, 60);

      // 绘制分割线
      this.drawVerticalLine(comparison, maxWidth + 10, 60, maxHeight, '#CCCCCC', 2);

      return comparison;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('对比预览创建失败');
      this.logger.error('ResultPreview', appError.message, error as Error);
      throw appError;
    }
  }

  // 私有方法
  private async resizeImage(image: ImageData, targetWidth: number, targetHeight: number): Promise<ImageData> {
    if (image.width === targetWidth && image.height === targetHeight) {
      const copyBuffer = new Uint8ClampedArray(image.data);
      return new ImageData(image.width, image.height, copyBuffer);
    }

    const resultBuffer = new Uint8ClampedArray(targetWidth * targetHeight * 4);
    const result = new ImageData(targetWidth, targetHeight, resultBuffer);
    const xRatio = image.width / targetWidth;
    const yRatio = image.height / targetHeight;

    // 双线性插值
    for (let y = 0; y < targetHeight; y++) {
      for (let x = 0; x < targetWidth; x++) {
        const srcX = x * xRatio;
        const srcY = y * yRatio;
        
        const x1 = Math.floor(srcX);
        const y1 = Math.floor(srcY);
        const x2 = Math.min(x1 + 1, image.width - 1);
        const y2 = Math.min(y1 + 1, image.height - 1);
        
        const dx = srcX - x1;
        const dy = srcY - y1;

        const getPixel = (px: number, py: number) => {
          const index = (py * image.width + px) * 4;
          return [
            image.data[index],
            image.data[index + 1],
            image.data[index + 2],
            image.data[index + 3]
          ];
        };

        const p1 = getPixel(x1, y1);
        const p2 = getPixel(x2, y1);
        const p3 = getPixel(x1, y2);
        const p4 = getPixel(x2, y2);

        const dstIndex = (y * targetWidth + x) * 4;
        for (let c = 0; c < 4; c++) {
          const top = p1[c] * (1 - dx) + p2[c] * dx;
          const bottom = p3[c] * (1 - dx) + p4[c] * dx;
          result.data[dstIndex + c] = Math.round(top * (1 - dy) + bottom * dy);
        }
      }
    }

    return result;
  }

  private async addWatermark(image: ImageData, config: WatermarkConfig): Promise<ImageData> {
    const copyBuffer = new Uint8ClampedArray(image.data);
    const result = new ImageData(image.width, image.height, copyBuffer);

    // 计算水印位置
    const position = this.calculateWatermarkPosition(image.width, image.height, config);
    
    // 绘制水印文字
    await this.drawText(result, config.text, position.x, position.y, config.color, config.fontSize, config.opacity);

    return result;
  }

  private calculateWatermarkPosition(imageWidth: number, imageHeight: number, config: WatermarkConfig): Position {
    const margin = 20;
    const textWidth = config.text.length * config.fontSize * 0.6; // 估算文字宽度

    switch (config.position) {
      case 'top-left':
        return { x: margin, y: margin + config.fontSize };
      case 'top-right':
        return { x: imageWidth - textWidth - margin, y: margin + config.fontSize };
      case 'bottom-left':
        return { x: margin, y: imageHeight - margin };
      case 'bottom-right':
        return { x: imageWidth - textWidth - margin, y: imageHeight - margin };
      case 'center':
        return { x: (imageWidth - textWidth) / 2, y: imageHeight / 2 };
      default:
        return { x: margin, y: imageHeight - margin };
    }
  }

  private fillBackground(image: ImageData, color: string): void {
    const rgb = this.parseColor(color);
    
    for (let i = 0; i < image.data.length; i += 4) {
      image.data[i] = rgb.r;
      image.data[i + 1] = rgb.g;
      image.data[i + 2] = rgb.b;
      image.data[i + 3] = 255;
    }
  }

  private async drawText(image: ImageData, text: string, x: number, y: number, color: string, fontSize: number, opacity: number = 1): Promise<void> {
    // 简化的文字绘制实现
    // 实际应用中需要使用Canvas API或字体渲染库
    const rgb = this.parseColor(color);
    const alpha = Math.round(opacity * 255);
    
    // 这里只是一个占位符实现，实际需要更复杂的文字渲染
    this.logger.info('ResultPreview', `绘制文字: ${text} at (${x}, ${y})`);
  }

  private async placeImage(targetImage: ImageData, sourceImage: ImageData, x: number, y: number): Promise<void> {
    for (let sy = 0; sy < sourceImage.height; sy++) {
      for (let sx = 0; sx < sourceImage.width; sx++) {
        const targetX = x + sx;
        const targetY = y + sy;

        if (targetX >= 0 && targetX < targetImage.width && targetY >= 0 && targetY < targetImage.height) {
          const srcIndex = (sy * sourceImage.width + sx) * 4;
          const dstIndex = (targetY * targetImage.width + targetX) * 4;

          targetImage.data[dstIndex] = sourceImage.data[srcIndex];
          targetImage.data[dstIndex + 1] = sourceImage.data[srcIndex + 1];
          targetImage.data[dstIndex + 2] = sourceImage.data[srcIndex + 2];
          targetImage.data[dstIndex + 3] = sourceImage.data[srcIndex + 3];
        }
      }
    }
  }

  private drawVerticalLine(image: ImageData, x: number, y: number, height: number, color: string, width: number): void {
    const rgb = this.parseColor(color);
    
    for (let i = 0; i < height; i++) {
      for (let w = 0; w < width; w++) {
        const px = x + w;
        const py = y + i;
        
        if (px >= 0 && px < image.width && py >= 0 && py < image.height) {
          const index = (py * image.width + px) * 4;
          image.data[index] = rgb.r;
          image.data[index + 1] = rgb.g;
          image.data[index + 2] = rgb.b;
          image.data[index + 3] = 255;
        }
      }
    }
  }

  private parseColor(colorString: string): RGBColor {
    if (colorString.startsWith('#')) {
      const hex = colorString.slice(1);
      if (hex.length === 6) {
        return {
          r: parseInt(hex.slice(0, 2), 16),
          g: parseInt(hex.slice(2, 4), 16),
          b: parseInt(hex.slice(4, 6), 16)
        };
      }
    }
    // 默认返回黑色
    const defaultColor: RGBColor = { r: 0, g: 0, b: 0 };
    return defaultColor;
  }

  private generateFileName(saveOptions: SaveOptions): string {
    let fileName = saveOptions.fileName || 'id_photo';
    
    // 移除现有扩展名
    fileName = fileName.replace(/\.[^/.]+$/, '');
    
    // 添加时间戳
    if (saveOptions.addTimestamp) {
      const timestamp = new Date().toISOString().replace(/[:.]/g, '-').slice(0, -5);
      fileName += `_${timestamp}`;
    }
    
    // 添加扩展名
    const extension = saveOptions.format.toLowerCase();
    fileName += `.${extension}`;
    
    return fileName;
  }

  private async saveImageToFile(image: ImageData, fileName: string, saveOptions: SaveOptions): Promise<string> {
    // 这里需要调用HarmonyOS的文件保存API
    // 实际实现需要将ImageData转换为对应格式并保存到文件系统
    
    try {
      // 使用FileManagerService保存文件
      const filePath = await this.fileManager.saveImageToGallery(image, fileName);
      return filePath;
    } catch (error) {
      this.logger.error('ResultPreview', '文件保存失败', error as Error);
      throw new Error('文件保存失败');
    }
  }

  private estimateFileSize(image: ImageData): number {
    // 估算文件大小（字节）
    const pixelCount = image.width * image.height;
    // JPEG压缩后大约每像素0.5-2字节，这里取1字节估算
    return pixelCount;
  }
}
