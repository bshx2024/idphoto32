import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';

/**
 * RGB颜色接口
 */
import { PhotoSize } from '../common/types/PhotoTypes';

interface RGBColor {
  r: number;
  g: number;
  b: number;
}

/**
 * 打印排版服务接口
 */
export interface PrintLayoutService {
  /**
   * 生成排版
   * @param photo 证件照
   * @param paperSize 纸张尺寸
   * @param copies 份数
   * @returns 排版后的图像
   */
  generateLayout(photo: ImageData, paperSize: PaperSize, copies: number): Promise<ImageData>;

  /**
   * 创建标准排版
   * @param photo 证件照
   * @param photoSize 照片尺寸
   * @param paperSize 纸张尺寸
   * @param copies 份数
   * @returns 排版后的图像
   */
  createStandardLayout(photo: ImageData, photoSize: PhotoSize, paperSize: PaperSize, copies: number): Promise<ImageData>;

  /**
   * 创建自定义排版
   * @param photo 证件照
   * @param layout 排版配置
   * @returns 排版后的图像
   */
  createCustomLayout(photo: ImageData, layout: LayoutConfig): Promise<ImageData>;

  /**
   * 添加裁切线
   * @param layoutImage 排版图像
   * @param config 裁切线配置
   * @returns 添加裁切线后的图像
   */
  addCutLines(layoutImage: ImageData, config: CutLineConfig): Promise<ImageData>;

  /**
   * 计算最佳排版
   * @param photoSize 照片尺寸
   * @param paperSize 纸张尺寸
   * @param margin 边距
   * @returns 排版配置
   */
  calculateOptimalLayout(photoSize: PhotoSize, paperSize: PaperSize, margin: number): LayoutConfig;
}

/**
 * 纸张尺寸接口
 */
export interface PaperSize {
  name: string;
  width: number;
  height: number;
  dpi: number;
}

/**
 * 排版配置接口
 */
export interface LayoutConfig {
  paperSize: PaperSize;
  photoSize: PhotoSize;
  rows: number;
  cols: number;
  marginTop: number;
  marginBottom: number;
  marginLeft: number;
  marginRight: number;
  spacingX: number;
  spacingY: number;
  totalCopies: number;
}

/**
 * 裁切线配置接口
 */
export interface CutLineConfig {
  enabled: boolean;
  color: string;
  width: number;
  style: 'solid' | 'dashed' | 'dotted';
  opacity: number;
}

/**
 * 打印排版服务实现
 */
export class PrintLayoutServiceImpl implements PrintLayoutService {
  
  // 添加缺失的方法
  getAllSizes(): PaperSize[] {
    return PaperSizeManager.getAllSizes();
  }
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  async generateLayout(photo: ImageData, paperSize: PaperSize, copies: number): Promise<ImageData> {
    // 使用默认照片尺寸
    const defaultPhotoSize: PhotoSize = {
      name: '1寸',
      width: 25,
      height: 35,
      widthPx: 295,
      heightPx: 413,
      dpi: 300,
      category: 'standard'
    };
    return this.createStandardLayout(photo, defaultPhotoSize, paperSize, copies);
  }

  async createStandardLayout(photo: ImageData, photoSize: PhotoSize, paperSize: PaperSize, copies: number): Promise<ImageData> {
    try {
      this.logger.info('PrintLayout', `创建标准排版: ${paperSize.name}, ${copies}份`);

      // 计算最佳排版
      const layout = this.calculateOptimalLayout(photoSize, paperSize, 10); // 10mm边距
      layout.totalCopies = Math.min(copies, layout.rows * layout.cols);

      // 创建排版
      return await this.createCustomLayout(photo, layout);
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('标准排版创建失败');
      this.logger.error('PrintLayout', appError.message, error as Error);
      throw appError;
    }
  }

  async createCustomLayout(photo: ImageData, layout: LayoutConfig): Promise<ImageData> {
    try {
      this.logger.info('PrintLayout', `创建自定义排版: ${layout.rows}x${layout.cols}`);

      // 计算纸张像素尺寸
      const paperWidthPx = Math.round((layout.paperSize.width / 25.4) * layout.paperSize.dpi);
      const paperHeightPx = Math.round((layout.paperSize.height / 25.4) * layout.paperSize.dpi);

      // 创建白色背景
      const layoutImage = new ImageData(paperWidthPx, paperHeightPx);
      this.fillBackground(layoutImage, '#FFFFFF');

      // 计算照片在纸张上的像素尺寸
      const photoWidthPx = Math.round((layout.photoSize.width / 25.4) * layout.paperSize.dpi / 300 * layout.photoSize.dpi);
      const photoHeightPx = Math.round((layout.photoSize.height / 25.4) * layout.paperSize.dpi / 300 * layout.photoSize.dpi);

      // 调整照片尺寸
      const resizedPhoto = await this.resizePhoto(photo, photoWidthPx, photoHeightPx);

      // 计算边距像素值
      const marginTopPx = Math.round((layout.marginTop / 25.4) * layout.paperSize.dpi);
      const marginLeftPx = Math.round((layout.marginLeft / 25.4) * layout.paperSize.dpi);
      const spacingXPx = Math.round((layout.spacingX / 25.4) * layout.paperSize.dpi);
      const spacingYPx = Math.round((layout.spacingY / 25.4) * layout.paperSize.dpi);

      // 放置照片
      let placedCopies = 0;
      for (let row = 0; row < layout.rows && placedCopies < layout.totalCopies; row++) {
        for (let col = 0; col < layout.cols && placedCopies < layout.totalCopies; col++) {
          const x = marginLeftPx + col * (photoWidthPx + spacingXPx);
          const y = marginTopPx + row * (photoHeightPx + spacingYPx);

          await this.placePhoto(layoutImage, resizedPhoto, x, y);
          placedCopies++;
        }
      }

      this.logger.info('PrintLayout', `排版完成，放置了${placedCopies}张照片`);
      return layoutImage;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('自定义排版创建失败');
      this.logger.error('PrintLayout', appError.message, error as Error);
      throw appError;
    }
  }

  async addCutLines(layoutImage: ImageData, config: CutLineConfig): Promise<ImageData> {
    try {
      if (!config.enabled) {
        return layoutImage;
      }

      this.logger.info('PrintLayout', '添加裁切线');

      const result = new ImageData(
        layoutImage.width,
        layoutImage.height,
        new Uint8ClampedArray(layoutImage.data)
      );

      const color = this.parseColor(config.color);
      const alpha = Math.round(config.opacity * 255);

      // 这里简化实现，实际需要根据排版信息绘制裁切线
      // 绘制边框裁切线
      this.drawRectangle(result, 0, 0, result.width, result.height, color, alpha, config.width);

      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('添加裁切线失败');
      this.logger.error('PrintLayout', appError.message, error as Error);
      throw appError;
    }
  }

  calculateOptimalLayout(photoSize: PhotoSize, paperSize: PaperSize, margin: number): LayoutConfig {
    // 转换为像素尺寸进行计算
    const paperWidthMm = paperSize.width;
    const paperHeightMm = paperSize.height;
    const photoWidthMm = photoSize.width * 25.4 / photoSize.dpi;
    const photoHeightMm = photoSize.height * 25.4 / photoSize.dpi;

    // 可用区域
    const availableWidth = paperWidthMm - 2 * margin;
    const availableHeight = paperHeightMm - 2 * margin;

    // 计算可放置的行列数
    const cols = Math.floor(availableWidth / photoWidthMm);
    const rows = Math.floor(availableHeight / photoHeightMm);

    // 计算间距
    const spacingX = cols > 1 ? (availableWidth - cols * photoWidthMm) / (cols - 1) : 0;
    const spacingY = rows > 1 ? (availableHeight - rows * photoHeightMm) / (rows - 1) : 0;

    return {
      paperSize,
      photoSize,
      rows: Math.max(1, rows),
      cols: Math.max(1, cols),
      marginTop: margin,
      marginBottom: margin,
      marginLeft: margin,
      marginRight: margin,
      spacingX: Math.max(0, spacingX),
      spacingY: Math.max(0, spacingY),
      totalCopies: Math.max(1, rows * cols)
    };
  }

  // 私有方法
  private fillBackground(image: ImageData, color: string): void {
    const rgb = this.parseColor(color);
    
    for (let i = 0; i < image.data.length; i += 4) {
      image.data[i] = rgb.r;
      image.data[i + 1] = rgb.g;
      image.data[i + 2] = rgb.b;
      image.data[i + 3] = 255;
    }
  }

  private async resizePhoto(photo: ImageData, targetWidth: number, targetHeight: number): Promise<ImageData> {
    const layoutBuffer = new Uint8ClampedArray(targetWidth * targetHeight * 4);
    const layoutWidth = targetWidth;
    const layoutHeight = targetHeight;

    const xRatio = photo.width / targetWidth;
    const yRatio = photo.height / targetHeight;

    for (let y = 0; y < targetHeight; y++) {
      for (let x = 0; x < targetWidth; x++) {
        const srcX = Math.floor(x * xRatio);
        const srcY = Math.floor(y * yRatio);
        const srcIndex = (srcY * photo.width + srcX) * 4;
        const dstIndex = (y * targetWidth + x) * 4;

        layoutBuffer[dstIndex] = photo.data[srcIndex];
        layoutBuffer[dstIndex + 1] = photo.data[srcIndex + 1];
        layoutBuffer[dstIndex + 2] = photo.data[srcIndex + 2];
        layoutBuffer[dstIndex + 3] = photo.data[srcIndex + 3];
      }
    }

    return new ImageData(targetWidth, targetHeight, layoutBuffer);
  }

  private async placePhoto(layoutImage: ImageData, photo: ImageData, x: number, y: number): Promise<void> {
    for (let py = 0; py < photo.height; py++) {
      for (let px = 0; px < photo.width; px++) {
        const layoutX = x + px;
        const layoutY = y + py;

        if (layoutX >= 0 && layoutX < layoutImage.width && layoutY >= 0 && layoutY < layoutImage.height) {
          const photoIndex = (py * photo.width + px) * 4;
          const layoutIndex = (layoutY * layoutImage.width + layoutX) * 4;

          // 复制像素，考虑alpha混合
          const alpha = photo.data[photoIndex + 3] / 255;
          const invAlpha = 1 - alpha;

          layoutImage.data[layoutIndex] = Math.round(
            photo.data[photoIndex] * alpha + layoutImage.data[layoutIndex] * invAlpha
          );
          layoutImage.data[layoutIndex + 1] = Math.round(
            photo.data[photoIndex + 1] * alpha + layoutImage.data[layoutIndex + 1] * invAlpha
          );
          layoutImage.data[layoutIndex + 2] = Math.round(
            photo.data[photoIndex + 2] * alpha + layoutImage.data[layoutIndex + 2] * invAlpha
          );
          layoutImage.data[layoutIndex + 3] = Math.round(
            photo.data[photoIndex + 3] * alpha + layoutImage.data[layoutIndex + 3] * invAlpha
          );
        }
      }
    }
  }

  private parseColor(colorString: string): RGBColor {
    if (colorString.startsWith('#')) {
      const hex = colorString.slice(1);
      if (hex.length === 6) {
        const rgbColor: RGBColor = {
          r: parseInt(hex.slice(0, 2), 16),
          g: parseInt(hex.slice(2, 4), 16),
          b: parseInt(hex.slice(4, 6), 16)
        };
        return rgbColor;
      }
    }
    const defaultColor: RGBColor = { r: 0, g: 0, b: 0 }; // 默认黑色
    return defaultColor;
  }

  private drawRectangle(image: ImageData, x: number, y: number, width: number, height: number, color: RGBColor, alpha: number, lineWidth: number): void {
    // 绘制矩形边框
    for (let i = 0; i < lineWidth; i++) {
      // 上边
      this.drawLine(image, x + i, y + i, x + width - i, y + i, color, alpha);
      // 下边
      this.drawLine(image, x + i, y + height - i, x + width - i, y + height - i, color, alpha);
      // 左边
      this.drawLine(image, x + i, y + i, x + i, y + height - i, color, alpha);
      // 右边
      this.drawLine(image, x + width - i, y + i, x + width - i, y + height - i, color, alpha);
    }
  }

  private drawLine(image: ImageData, x1: number, y1: number, x2: number, y2: number, color: RGBColor, alpha: number): void {
    // 简化的直线绘制算法
    const dx = Math.abs(x2 - x1);
    const dy = Math.abs(y2 - y1);
    const sx = x1 < x2 ? 1 : -1;
    const sy = y1 < y2 ? 1 : -1;
    let err = dx - dy;

    let x = x1;
    let y = y1;

    while (true) {
      if (x >= 0 && x < image.width && y >= 0 && y < image.height) {
        const index = (y * image.width + x) * 4;
        const a = alpha / 255;
        const invA = 1 - a;

        image.data[index] = Math.round(color.r * a + image.data[index] * invA);
        image.data[index + 1] = Math.round(color.g * a + image.data[index + 1] * invA);
        image.data[index + 2] = Math.round(color.b * a + image.data[index + 2] * invA);
      }

      if (x === x2 && y === y2) break;

      const e2 = 2 * err;
      if (e2 > -dy) {
        err -= dy;
        x += sx;
      }
      if (e2 < dx) {
        err += dx;
        y += sy;
      }
    }
  }
}

/**
 * 标准纸张尺寸管理器
 */
export class PaperSizeManager {
  private static readonly STANDARD_SIZES: PaperSize[] = [
    { name: 'A4', width: 210, height: 297, dpi: 300 },
    { name: 'A5', width: 148, height: 210, dpi: 300 },
    { name: 'A6', width: 105, height: 148, dpi: 300 },
    { name: '4寸', width: 102, height: 152, dpi: 300 },
    { name: '5寸', width: 127, height: 178, dpi: 300 },
    { name: '6寸', width: 152, height: 203, dpi: 300 },
    { name: '7寸', width: 178, height: 254, dpi: 300 },
    { name: '8寸', width: 203, height: 254, dpi: 300 }
  ];

  static getAllSizes(): PaperSize[] {
    return PaperSizeManager.STANDARD_SIZES.slice();
  }

  static getSizeByName(name: string): PaperSize | undefined {
    return PaperSizeManager.STANDARD_SIZES.find((size: PaperSize) => size.name === name);
  }

  static createCustomSize(name: string, width: number, height: number, dpi: number = 300): PaperSize {
    return { name, width, height, dpi };
  }
}
