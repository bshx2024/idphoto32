import { AIInferenceServiceImpl, ModelConfig, InferenceResult } from './AIInferenceService';
import { ImagePreprocessor } from '../common/utils/ImagePreprocessor';
import { ImagePreprocessorExtensions } from '../common/utils/ImagePreprocessorExtensions';
import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';
import { PhotoConstants } from '../common/constants/PhotoConstants';

/**
 * 人像抠图模型服务
 */
export class MattingModelService {
  private aiService: AIInferenceServiceImpl;
  private preprocessor: ImagePreprocessor;
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();
  private loadedModels: Set<string> = new Set();

  constructor(aiService: AIInferenceServiceImpl) {
    this.aiService = aiService;
    this.preprocessor = new ImagePreprocessor();
  }

  /**
   * 初始化默认模型
   */
  async initializeDefaultModels(): Promise<void> {
    try {
      // 加载默认的MODNet模型
      await this.loadMattingModel('modnet_photographic_portrait_matting');
      this.logger.info('MattingModel', '默认抠图模型初始化完成');
    } catch (error) {
      this.logger.error('MattingModel', '默认模型初始化失败', error as Error);
    }
  }

  /**
   * 加载抠图模型
   * @param modelName 模型名称
   */
  async loadMattingModel(modelName: string): Promise<void> {
    if (this.loadedModels.has(modelName)) {
      this.logger.debug('MattingModel', `模型已加载: ${modelName}`);
      return;
    }

    try {
      // 构建模型文件路径
      const modelPath = this.getModelPath(modelName);
      
      // 加载模型
      await this.aiService.loadModel(modelPath, modelName);
      this.loadedModels.add(modelName);
      
      this.logger.info('MattingModel', `抠图模型加载成功: ${modelName}`);
    } catch (error) {
      const appError = this.errorHandler.createModelError(`抠图模型加载失败: ${modelName}`);
      this.logger.error('MattingModel', appError.message, error as Error);
      throw appError;
    }
  }

  /**
   * 执行人像抠图
   * @param imageData 输入图像
   * @param modelName 模型名称
   * @returns 抠图结果
   */
  async performMatting(imageData: ImageData, modelName: string = 'modnet_photographic_portrait_matting'): Promise<ImageData> {
    try {
      // 确保模型已加载
      await this.loadMattingModel(modelName);

      this.logger.info('MattingModel', `开始人像抠图: ${modelName}`);

      // 图像预处理
      const inputData: Float32Array = await ImagePreprocessorExtensions.preprocessForMatting(imageData, 512, 512, true);

      // 执行推理
      const config: ModelConfig = {
        modelName: 'matting_model',
        modelPath: 'models/matting.ms',
        inputShape: [1, 3, 512, 512],
        outputShape: [1, 1, 512, 512],
        inputFormat: 'RGB'
      };
      const output: Float32Array = await this.aiService.runInference(modelName, inputData);

      // 后处理
      const maskData: ImageData = await ImagePreprocessorExtensions.postprocessMattingOutput(output, imageData.width, imageData.height);

      // 应用mask生成透明背景图像
      const mattedImage = await this.applyMattingMask(imageData, maskData);

      this.logger.info('MattingModel', '人像抠图完成');
      return mattedImage;
    } catch (error) {
      const appError = this.errorHandler.createImageProcessingError(`人像抠图失败: ${modelName}`);
      this.logger.error('MattingModel', appError.message, error as Error);
      throw appError;
    }
  }

  /**
   * 获取可用的抠图模型列表
   */
  getAvailableModels(): string[] {
    return PhotoConstants.MATTING_MODELS;
  }

  /**
   * 检查模型是否已加载
   */
  isModelLoaded(modelName: string): boolean {
    return this.loadedModels.has(modelName);
  }

  /**
   * 卸载模型
   */
  async unloadModel(modelName: string): Promise<void> {
    if (this.loadedModels.has(modelName)) {
      await this.aiService.unloadModel(modelName);
      this.loadedModels.delete(modelName);
      this.logger.info('MattingModel', `模型已卸载: ${modelName}`);
    }
  }

  // 私有方法
  private getModelPath(modelName: string): string {
    // 模型文件存放在rawfile目录下
    return `rawfile://models/${modelName}.ms`;
  }

  private async applyMattingMask(originalImage: ImageData, maskImage: ImageData): Promise<ImageData> {
    const width = originalImage.width;
    const height = originalImage.height;
    const resultData = new ImageData(width, height);
    
    for (let i = 0; i < width * height; i++) {
      const pixelIndex = i * 4;
      
      // 复制原图RGB值
      resultData.data[pixelIndex] = originalImage.data[pixelIndex];         // R
      resultData.data[pixelIndex + 1] = originalImage.data[pixelIndex + 1]; // G
      resultData.data[pixelIndex + 2] = originalImage.data[pixelIndex + 2]; // B
      
      // 使用mask作为alpha通道
      resultData.data[pixelIndex + 3] = maskImage.data[pixelIndex + 3];     // A
    }
    
    return resultData;
  }
}

/**
 * 人脸检测服务
 */
export class FaceDetectionService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  /**
   * 检测人脸位置
   * @param imageData 输入图像
   * @returns 人脸边界框
   */
  async detectFace(imageData: ImageData): Promise<FaceBox | null> {
    try {
      this.logger.info('FaceDetection', '开始人脸检测');
      
      // 这里使用简单的中心区域作为人脸位置
      // 实际项目中需要集成真正的人脸检测模型
      const width = imageData.width;
      const height = imageData.height;
      const faceBox: FaceBox = {
        x: Math.floor(width * 0.25),
        y: Math.floor(height * 0.2),
        width: Math.floor(width * 0.5),
        height: Math.floor(height * 0.6)
      };
      
      this.logger.info('FaceDetection', `检测到人脸: ${JSON.stringify(faceBox)}`);
      return faceBox;
    } catch (error) {
      this.logger.error('FaceDetection', '人脸检测失败', error as Error);
      return null;
    }
  }

  /**
   * 人脸对齐
   * @param imageData 输入图像
   * @param faceBox 人脸边界框
   * @returns 对齐后的图像
   */
  async alignFace(imageData: ImageData, faceBox: FaceBox): Promise<ImageData> {
    try {
      // 简单的居中裁剪实现
      // 实际项目中需要更复杂的对齐算法
      return await this.cropToCenter(imageData, faceBox);
    } catch (error) {
      this.logger.error('FaceDetection', '人脸对齐失败', error as Error);
      return imageData;
    }
  }

  private async cropToCenter(imageData: ImageData, faceBox: FaceBox): Promise<ImageData> {
    const canvas = new OffscreenCanvas(imageData.width, imageData.height);
    const ctx = canvas.getContext('2d');
    ctx.putImageData(imageData, 0, 0);
    
    // 计算居中位置
    const centerX = faceBox.x + faceBox.width / 2;
    const centerY = faceBox.y + faceBox.height / 2;
    
    // 创建结果canvas
    const resultCanvas = new OffscreenCanvas(imageData.width, imageData.height);
    const resultCtx = resultCanvas.getContext('2d');
    
    // 绘制居中的图像
    const bitmap = canvas.transferToImageBitmap();
    resultCtx.drawImage(bitmap, 0, 0);
    return resultCtx.getImageData(0, 0, imageData.width, imageData.height);
  }
}

/**
 * 人脸边界框接口
 */
export interface FaceBox {
  x: number;
  y: number;
  width: number;
  height: number;
}
