import { Logger } from '../common/utils/Logger';
import { ErrorHandler, AppError } from '../common/utils/ErrorHandler';
import { PhotoConstants } from '../common/constants/PhotoConstants';

/**
 * 照片裁剪服务接口
 */
export interface PhotoCropService {
  /**
   * 裁剪证件照
   * @param image 原始图像
   * @param targetSize 目标尺寸
   * @param faceRect 人脸区域（可选）
   * @returns 裁剪后的图像
   */
  cropIDPhoto(image: ImageData, targetSize: PhotoSize, faceRect?: FaceRect): Promise<ImageData>;

  /**
   * 智能裁剪（基于人脸检测）
   * @param image 原始图像
   * @param targetSize 目标尺寸
   * @param faces 检测到的人脸
   * @returns 裁剪后的图像
   */
  smartCrop(image: ImageData, targetSize: PhotoSize, faces: FaceRect[]): Promise<ImageData>;

  /**
   * 手动裁剪
   * @param image 原始图像
   * @param cropRect 裁剪区域
   * @param targetSize 目标尺寸
   * @returns 裁剪后的图像
   */
  manualCrop(image: ImageData, cropRect: CropRect, targetSize: PhotoSize): Promise<ImageData>;

  /**
   * 计算最佳裁剪区域
   * @param imageSize 图像尺寸
   * @param faceRect 人脸区域
   * @param targetSize 目标尺寸
   * @returns 裁剪区域
   */
  calculateOptimalCropRect(imageSize: Size, faceRect: FaceRect, targetSize: PhotoSize): CropRect;
}

/**
 * 尺寸接口
 */
export interface Size {
  width: number;
  height: number;
}

/**
 * 照片尺寸接口
 */
export interface PhotoSize extends Size {
  name: string;
  widthPx: number;
  heightPx: number;
  dpi: number;
  category: string;
}

/**
 * 人脸区域接口
 */
export interface FaceRect {
  x: number;
  y: number;
  width: number;
  height: number;
  confidence: number;
  landmarks?: FaceLandmark[];
}

/**
 * 人脸关键点接口
 */
export interface FaceLandmark {
  x: number;
  y: number;
  type: LandmarkType;
}

/**
 * 关键点类型枚举
 */
export enum LandmarkType {
  LEFT_EYE = 'left_eye',
  RIGHT_EYE = 'right_eye',
  NOSE = 'nose',
  MOUTH_LEFT = 'mouth_left',
  MOUTH_RIGHT = 'mouth_right'
}

/**
 * 裁剪区域接口
 */
export interface CropRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

/**
 * 照片裁剪服务实现
 */
export class PhotoCropServiceImpl implements PhotoCropService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  async cropIDPhoto(image: ImageData, targetSize: PhotoSize, faceRect?: FaceRect): Promise<ImageData> {
    try {
      this.logger.info('PhotoCrop', `开始裁剪证件照，目标尺寸: ${targetSize.name}`);

      // 验证输入参数
      this.validateInputs(image, targetSize);

      let cropRect: CropRect;

      if (faceRect) {
        // 基于人脸区域计算裁剪区域
        cropRect = this.calculateOptimalCropRect(
          { width: image.width, height: image.height },
          faceRect,
          targetSize
        );
      } else {
        // 居中裁剪
        cropRect = this.calculateCenterCropRect(
          { width: image.width, height: image.height },
          targetSize
        );
      }

      // 执行裁剪
      const croppedImage = await this.performCrop(image, cropRect);

      // 调整到目标尺寸
      const finalImage = await this.resizeToTarget(croppedImage, targetSize);

      this.logger.info('PhotoCrop', '证件照裁剪完成');
      return finalImage;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('证件照裁剪失败');
      this.logger.error('PhotoCrop', appError.message, error as Error);
      throw appError;
    }
  }

  async smartCrop(image: ImageData, targetSize: PhotoSize, faces: FaceRect[]): Promise<ImageData> {
    try {
      this.logger.info('PhotoCrop', '开始智能裁剪');

      if (faces.length === 0) {
        throw this.errorHandler.createValidationError('未检测到人脸');
      }

      // 选择置信度最高的人脸
      const bestFace = faces.reduce((prev, current) => 
        current.confidence > prev.confidence ? current : prev
      );

      // 验证人脸区域合理性
      if (!this.isValidFaceRect(bestFace, image.width, image.height)) {
        throw this.errorHandler.createValidationError('人脸区域无效');
      }

      return await this.cropIDPhoto(image, targetSize, bestFace);
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('智能裁剪失败');
      this.logger.error('PhotoCrop', appError.message, error as Error);
      throw appError;
    }
  }

  async manualCrop(image: ImageData, cropRect: CropRect, targetSize: PhotoSize): Promise<ImageData> {
    try {
      this.logger.info('PhotoCrop', '开始手动裁剪');

      // 验证裁剪区域
      if (!this.isValidCropRect(cropRect, image.width, image.height)) {
        throw this.errorHandler.createValidationError('裁剪区域无效');
      }

      // 执行裁剪
      const croppedImage = await this.performCrop(image, cropRect);

      // 调整到目标尺寸
      const finalImage = await this.resizeToTarget(croppedImage, targetSize);

      this.logger.info('PhotoCrop', '手动裁剪完成');
      return finalImage;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('手动裁剪失败');
      this.logger.error('PhotoCrop', appError.message, error as Error);
      throw appError;
    }
  }

  calculateOptimalCropRect(imageSize: Size, faceRect: FaceRect, targetSize: PhotoSize): CropRect {
    const targetRatio = targetSize.width / targetSize.height;
    
    // 证件照标准：头部占照片高度的70-80%
    const headHeightRatio = 0.75;
    const faceToHeadRatio = 0.8; // 人脸占头部的比例
    
    // 计算理想的头部高度
    const idealHeadHeight = faceRect.height / faceToHeadRatio;
    
    // 计算照片高度
    const photoHeight = idealHeadHeight / headHeightRatio;
    
    // 计算照片宽度
    const photoWidth = photoHeight * targetRatio;
    
    // 计算人脸中心点
    const faceCenterX = faceRect.x + faceRect.width / 2;
    const faceCenterY = faceRect.y + faceRect.height / 2;
    
    // 头部应该在照片上部1/3处
    const headCenterY = faceCenterY;
    const photoCenterY = headCenterY + photoHeight * 0.15; // 稍微下移
    
    // 计算裁剪区域
    let cropX = faceCenterX - photoWidth / 2;
    let cropY = photoCenterY - photoHeight / 2;
    let cropWidth = photoWidth;
    let cropHeight = photoHeight;
    
    // 确保裁剪区域在图像范围内
    if (cropX < 0) {
      cropX = 0;
    }
    if (cropY < 0) {
      cropY = 0;
    }
    if (cropX + cropWidth > imageSize.width) {
      cropX = imageSize.width - cropWidth;
    }
    if (cropY + cropHeight > imageSize.height) {
      cropY = imageSize.height - cropHeight;
    }
    
    // 如果裁剪区域超出图像，按比例缩小
    if (cropWidth > imageSize.width || cropHeight > imageSize.height) {
      const scale = Math.min(
        imageSize.width / cropWidth,
        imageSize.height / cropHeight
      );
      cropWidth *= scale;
      cropHeight *= scale;
      
      // 重新居中
      cropX = (imageSize.width - cropWidth) / 2;
      cropY = Math.max(0, photoCenterY - cropHeight / 2);
    }
    
    return {
      x: Math.round(cropX),
      y: Math.round(cropY),
      width: Math.round(cropWidth),
      height: Math.round(cropHeight)
    };
  }

  // 私有方法
  private validateInputs(image: ImageData, targetSize: PhotoSize): void {
    if (!image || !image.data) {
      throw this.errorHandler.createValidationError('图像数据无效');
    }

    if (!targetSize || targetSize.width <= 0 || targetSize.height <= 0) {
      throw this.errorHandler.createValidationError('目标尺寸无效');
    }
  }

  private calculateCenterCropRect(imageSize: Size, targetSize: PhotoSize): CropRect {
    const targetRatio = targetSize.width / targetSize.height;
    const imageRatio = imageSize.width / imageSize.height;

    let cropWidth: number;
    let cropHeight: number;

    if (imageRatio > targetRatio) {
      // 图像更宽，以高度为准
      cropHeight = imageSize.height;
      cropWidth = cropHeight * targetRatio;
    } else {
      // 图像更高，以宽度为准
      cropWidth = imageSize.width;
      cropHeight = cropWidth / targetRatio;
    }

    return {
      x: (imageSize.width - cropWidth) / 2,
      y: (imageSize.height - cropHeight) / 2,
      width: cropWidth,
      height: cropHeight
    };
  }

  private isValidFaceRect(faceRect: FaceRect, imageWidth: number, imageHeight: number): boolean {
    return faceRect.x >= 0 &&
           faceRect.y >= 0 &&
           faceRect.x + faceRect.width <= imageWidth &&
           faceRect.y + faceRect.height <= imageHeight &&
           faceRect.width > 0 &&
           faceRect.height > 0 &&
           faceRect.confidence > 0.5;
  }

  private isValidCropRect(cropRect: CropRect, imageWidth: number, imageHeight: number): boolean {
    return cropRect.x >= 0 &&
           cropRect.y >= 0 &&
           cropRect.x + cropRect.width <= imageWidth &&
           cropRect.y + cropRect.height <= imageHeight &&
           cropRect.width > 0 &&
           cropRect.height > 0;
  }

  private async performCrop(image: ImageData, cropRect: CropRect): Promise<ImageData> {
    const croppedWidth = Math.round(cropRect.width);
    const croppedHeight = Math.round(cropRect.height);
    const result = new ImageData(croppedWidth, croppedHeight);

    const startX = Math.round(cropRect.x);
    const startY = Math.round(cropRect.y);

    for (let y = 0; y < croppedHeight; y++) {
      for (let x = 0; x < croppedWidth; x++) {
        const srcX = startX + x;
        const srcY = startY + y;
        
        if (srcX < image.width && srcY < image.height) {
          const srcIndex = (srcY * image.width + srcX) * 4;
          const dstIndex = (y * croppedWidth + x) * 4;

          result.data[dstIndex] = image.data[srcIndex];         // R
          result.data[dstIndex + 1] = image.data[srcIndex + 1]; // G
          result.data[dstIndex + 2] = image.data[srcIndex + 2]; // B
          result.data[dstIndex + 3] = image.data[srcIndex + 3]; // A
        }
      }
    }

    return result;
  }

  private async resizeToTarget(image: ImageData, targetSize: PhotoSize): Promise<ImageData> {
    if (image.width === targetSize.width && image.height === targetSize.height) {
      return image;
    }

    const result = new ImageData(targetSize.width, targetSize.height);
    const xRatio = image.width / targetSize.width;
    const yRatio = image.height / targetSize.height;

    // 双线性插值调整尺寸
    for (let y = 0; y < targetSize.height; y++) {
      for (let x = 0; x < targetSize.width; x++) {
        const srcX = x * xRatio;
        const srcY = y * yRatio;
        
        const x1 = Math.floor(srcX);
        const y1 = Math.floor(srcY);
        const x2 = Math.min(x1 + 1, image.width - 1);
        const y2 = Math.min(y1 + 1, image.height - 1);
        
        const dx = srcX - x1;
        const dy = srcY - y1;

        // 获取四个邻近像素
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

        // 双线性插值
        const dstIndex = (y * targetSize.width + x) * 4;
        for (let c = 0; c < 4; c++) {
          const top = p1[c] * (1 - dx) + p2[c] * dx;
          const bottom = p3[c] * (1 - dx) + p4[c] * dx;
          result.data[dstIndex + c] = Math.round(top * (1 - dy) + bottom * dy);
        }
      }
    }

    return result;
  }
}

/**
 * 证件照规格管理器
 */
export class PhotoSpecManager {
  private static readonly STANDARD_SPECS: PhotoSize[] = [
    { name: '1寸', width: 25, height: 35, dpi: 300, category: '证件照', widthPx: 295, heightPx: 413 },
    { name: '2寸', width: 35, height: 49, dpi: 300, category: '证件照', widthPx: 413, heightPx: 579 },
    { name: '小2寸', width: 33, height: 48, dpi: 300, category: '证件照', widthPx: 390, heightPx: 567 },
    { name: '大1寸', width: 33, height: 48, dpi: 300, category: '证件照', widthPx: 390, heightPx: 567 },
    { name: '5寸', width: 89, height: 127, dpi: 300, category: '生活照', widthPx: 1051, heightPx: 1500 },
    { name: '6寸', width: 102, height: 152, dpi: 300, category: '生活照', widthPx: 1205, heightPx: 1795 },
    { name: '7寸', width: 127, height: 178, dpi: 300, category: '生活照', widthPx: 1500, heightPx: 2102 },
    { name: '8寸', width: 152, height: 203, dpi: 300, category: '生活照', widthPx: 1795, heightPx: 2398 },
    { name: '10寸', width: 203, height: 254, dpi: 300, category: '生活照', widthPx: 2398, heightPx: 3000 }
  ];

  static getAllSpecs(): PhotoSize[] {
    return PhotoSpecManager.STANDARD_SPECS.slice();
  }

  static getSpecByName(name: string): PhotoSize | undefined {
    return PhotoSpecManager.STANDARD_SPECS.find((spec: PhotoSize) => spec.name === name);
  }

  static getSpecsByCategory(category: string): PhotoSize[] {
    return PhotoSpecManager.STANDARD_SPECS.filter((spec: PhotoSize) => spec.category === category);
  }

  static createCustomSpec(name: string, width: number, height: number, dpi: number = 300): PhotoSize {
    return {
      name,
      width,
      height,
      dpi,
      category: '自定义',
      widthPx: Math.round(width * dpi / 25.4),
      heightPx: Math.round(height * dpi / 25.4)
    };
  }
}
