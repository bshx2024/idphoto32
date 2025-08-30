import { OptimizedModelManager } from './OptimizedModelManager';
import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';
import { AIInferenceServiceImpl } from './AIInferenceService';

/**
 * 图像处理服务接口
 */
export interface IImageProcessingService {
  /**
   * 人像抠图处理
   * @param imageData 原始图像数据
   * @param modelType 抠图模型类型
   * @returns 处理后的图像数据
   */
  processMatting(imageData: ImageData, modelType?: string): Promise<ImageData>;

  /**
   * 背景替换
   * @param foregroundImage 前景图像（抠图后）
   * @param backgroundColor 背景颜色
   * @param renderMode 渲染模式
   * @returns 合成后的图像
   */
  replaceBackground(
    foregroundImage: ImageData, 
    backgroundColor: string, 
    renderMode?: number
  ): Promise<ImageData>;

  /**
   * 证件照生成
   * @param image 原始图像
   * @param width 目标宽度
   * @param height 目标高度
   * @param dpi 分辨率
   * @returns 标准证件照
   */
  generateIDPhoto(
    image: ImageData, 
    width: number, 
    height: number, 
    dpi?: number
  ): Promise<ImageData>;

  /**
   * 图像增强（美颜）
   * @param image 原始图像
   * @param intensity 增强强度 0-100
   * @returns 增强后的图像
   */
  enhanceImage(image: ImageData, intensity: number): Promise<ImageData>;
}

/**
 * 图像处理服务实现 - 集成AI模型
 */
export class ImageProcessingService implements IImageProcessingService {
  private modelManager: OptimizedModelManager;
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();
  private modelName: string = 'modelName';
  private modelPath: string = 'modelPath';
  private aiService: AIInferenceServiceImpl;

  constructor() {
    this.aiService = new AIInferenceServiceImpl();
    this.modelManager = OptimizedModelManager.getInstance();
    this.initialize();
  }

  private async initialize(): Promise<void> {
    try {
      await this.modelManager.initialize();
      this.logger.info('ImageProcessing', '图像处理服务初始化完成');
    } catch (error) {
      this.logger.error('ImageProcessing', '图像处理服务初始化失败', error as Error);
    }
  }

  async processMatting(imageData: ImageData, modelType?: string): Promise<ImageData> {
    try {
      this.logger.info('ImageProcessing', `开始人像抠图处理: ${modelType || '默认模型'}`);
      
      // 使用优化的模型管理器执行抠图
      const result = await this.modelManager.performMatting(imageData, modelType);
      
      this.logger.info('ImageProcessing', '人像抠图处理完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('人像抠图处理失败');
      this.logger.error('ImageProcessing', appError.message, error as Error);
      throw appError;
    }
  }

  async replaceBackground(
    foregroundImage: ImageData, 
    backgroundColor: string, 
    renderMode: number = 0
  ): Promise<ImageData> {
    try {
      this.logger.info('ImageProcessing', `开始背景替换: 颜色=${backgroundColor}, 模式=${renderMode}`);
      
      // 创建背景图像
      const backgroundImage = await this.createBackground(
        foregroundImage.width, 
        foregroundImage.height, 
        backgroundColor, 
        renderMode
      );
      
      // 合成前景和背景
      const result = await this.compositeImages(foregroundImage, backgroundImage);
      
      this.logger.info('ImageProcessing', '背景替换完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('背景替换失败');
      this.logger.error('ImageProcessing', appError.message, error as Error);
      throw appError;
    }
  }

  async generateIDPhoto(
    image: ImageData, 
    width: number, 
    height: number, 
    dpi: number = 300
  ): Promise<ImageData> {
    try {
      this.logger.info('ImageProcessing', `开始生成证件照: ${width}x${height}, ${dpi}DPI`);
      
      // 人脸检测和对齐
      const alignedImage = await this.modelManager.detectAndAlignFace(image);
      
      // 智能裁剪到目标尺寸
      const croppedImage = await this.smartCrop(alignedImage, width, height);
      
      // 调整DPI
      const result = await this.adjustDPI(croppedImage, dpi);
      
      this.logger.info('ImageProcessing', '证件照生成完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('证件照生成失败');
      this.logger.error('ImageProcessing', appError.message, error as Error);
      throw appError;
    }
  }

  async enhanceImage(image: ImageData, intensity: number): Promise<ImageData> {
    try {
      this.logger.info('ImageProcessing', `开始图像增强: 强度=${intensity}`);
      
      // 应用美颜滤镜
      const result = await this.applyBeautyFilter(image, intensity);
      
      this.logger.info('ImageProcessing', '图像增强完成');
      return result;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError('图像增强失败');
      this.logger.error('ImageProcessing', appError.message, error as Error);
      throw appError;
    }
  }

  // 私有方法实现
  private async createBackground(
    width: number, 
    height: number, 
    color: string, 
    mode: number
  ): Promise<ImageData> {
    const canvas = new OffscreenCanvas(width, height);
    const ctx = canvas.getContext('2d');
    
    if (mode === 0) {
      // 纯色背景
      ctx.fillStyle = `#${color}`;
      ctx.fillRect(0, 0, width, height);
    } else if (mode === 1) {
      // 上下渐变
      const gradient = ctx.createLinearGradient(0, 0, 0, height);
      gradient.addColorStop(0, `#${color}`);
      gradient.addColorStop(1, '#ffffff');
      ctx.fillStyle = gradient;
      ctx.fillRect(0, 0, width, height);
    } else if (mode === 2) {
      // 中心渐变
      const gradient = ctx.createRadialGradient(width/2, height/2, 0, width/2, height/2, Math.max(width, height)/2);
      gradient.addColorStop(0, `#${color}`);
      gradient.addColorStop(1, '#ffffff');
      ctx.fillStyle = gradient;
      ctx.fillRect(0, 0, width, height);
    }
    
    return ctx.getImageData(0, 0, width, height);
  }

  public async compositeImages(foreground: ImageData, background: ImageData): Promise<ImageData> {
    const canvas = new OffscreenCanvas(foreground.width, foreground.height);
    const ctx = canvas.getContext('2d');
    
    // 绘制背景
    ctx.putImageData(background, 0, 0);
    
    // 合成前景图像
    const fgCanvas = new OffscreenCanvas(foreground.width, foreground.height);
    const fgCtx = fgCanvas.getContext('2d');
    fgCtx.putImageData(foreground, 0, 0);
    
    // 手动合成像素
    const bgData = ctx.getImageData(0, 0, foreground.width, foreground.height);
    const fgData = fgCtx.getImageData(0, 0, foreground.width, foreground.height);
    
    for (let i = 0; i < fgData.data.length; i += 4) {
      const alpha = fgData.data[i + 3] / 255;
      if (alpha > 0) {
        bgData.data[i] = fgData.data[i] * alpha + bgData.data[i] * (1 - alpha);
        bgData.data[i + 1] = fgData.data[i + 1] * alpha + bgData.data[i + 1] * (1 - alpha);
        bgData.data[i + 2] = fgData.data[i + 2] * alpha + bgData.data[i + 2] * (1 - alpha);
        bgData.data[i + 3] = 255;
      }
    }
    
    return bgData;
  }

  private async smartCrop(image: ImageData, targetWidth: number, targetHeight: number): Promise<ImageData> {
    const canvas = new OffscreenCanvas(image.width, image.height);
    const ctx = canvas.getContext('2d');
    ctx.putImageData(image, 0, 0);
    
    // 计算裁剪区域（居中裁剪）
    const sourceRatio = image.width / image.height;
    const targetRatio = targetWidth / targetHeight;
    
    let cropX = 0, cropY = 0, cropWidth = image.width, cropHeight = image.height;
    
    if (sourceRatio > targetRatio) {
      // 源图更宽，裁剪宽度
      cropWidth = image.height * targetRatio;
      cropX = (image.width - cropWidth) / 2;
    } else {
      // 源图更高，裁剪高度
      cropHeight = image.width / targetRatio;
      cropY = (image.height - cropHeight) / 2;
    }
    
    // 创建结果canvas
    const resultCanvas = new OffscreenCanvas(targetWidth, targetHeight);
    const resultCtx = resultCanvas.getContext('2d');
    
    // 裁剪并缩放
    const bitmap = canvas.transferToImageBitmap();
    resultCtx.drawImage(
      bitmap, 
      cropX, cropY, cropWidth, cropHeight,
      0, 0, targetWidth, targetHeight
    );
    
    return resultCtx.getImageData(0, 0, targetWidth, targetHeight);
  }

  private async adjustDPI(image: ImageData, dpi: number): Promise<ImageData> {
    // DPI调整主要影响打印输出，这里保持图像数据不变
    // 实际应用中可能需要调整图像元数据
    return image;
  }

  private async applyBeautyFilter(image: ImageData, intensity: number): Promise<ImageData> {
    const canvas = new OffscreenCanvas(image.width, image.height);
    const ctx = canvas.getContext('2d');
    ctx.putImageData(image, 0, 0);
    
    // 简单的美颜效果：亮度和对比度调整
    const normalizedIntensity = Math.max(0, Math.min(100, intensity)) / 100;
    
    // 应用滤镜
    ctx.filter = `brightness(${1 + normalizedIntensity * 0.2}) contrast(${1 + normalizedIntensity * 0.1})`;
    const canvasImageData = ctx.getImageData(0, 0, image.width, image.height);
    ctx.putImageData(canvasImageData, 0, 0);
    
    return ctx.getImageData(0, 0, image.width, image.height);
  }
}
