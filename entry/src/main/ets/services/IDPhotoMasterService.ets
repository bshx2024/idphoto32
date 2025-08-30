import { Logger } from '../common/utils/Logger';
// 1. Kit模块导入
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';

// 2. 项目内部服务导入
import { BackgroundService } from './BackgroundService';
import { ImageEnhancementService } from './ImageEnhancementService';
import { PrintLayoutService, PaperSize, LayoutConfig } from './PrintLayoutService';
import { ResultPreviewService, ThumbnailSize, PreviewOptions, PreviewResult, PreviewMetadata } from './ResultPreviewService';
import { FileManagerService } from './FileManagerService';
import { ImageProcessingService } from './ImageProcessingServiceV2';
import { MattingModelService } from './MattingModelService';
import { PhotoCropService } from './PhotoCropService';

// 3. 公共类型导入
import { 
  PhotoSize, 
  IDPhotoConfig, 
  IDPhotoResult, 
  BackgroundConfig, 
  EnhancementConfig,
  IDPhotoMetadata,
  SaveOptions
} from '../common/types/PhotoTypes';
import { ErrorHandler } from '../common/utils/ErrorHandler';

// 类型定义
export interface ModelStatusResult {
  isReady: boolean;
  loadedModels: string[];
}

export interface CutLineConfig {
  enabled: boolean;
  color: string;
  width: number;
}

export interface ServiceStatus {
  aiModelsLoaded: boolean;
  cameraPermission: boolean;
  storagePermission: boolean;
  isReady: boolean;
}

export interface MattingResult {
  success: boolean;
  quality: number;
}

export interface CropRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

// BackgroundConfig已在PhotoTypes中定义

// 移除重复的类型定义，使用PhotoTypes中的定义

/**
 * 人脸矩形接口
 */
export interface FaceRect {
  x: number;
  y: number;
  width: number;
  height: number;
  confidence: number;
}

/**
 * 人脸检测结果接口
 */
export interface FaceDetectionResult {
  count: number;
  faces: FaceRect[];
}

/**
 * 人脸检测服务接口
 */
export interface FaceDetectionService {
  detectFaces(image: ImageData): Promise<FaceDetectionResult>;
}

/**
 * 预览结果接口
 */
export interface PreviewResultInterface {
  previewImage: ImageData;
  metadata: Map<string, string | number>;
  thumbnailUrl?: string;
  originalSize: Size;
  processedSize: Size;
}

/**
export interface PhotoPickerService {
  selectPhoto(): Promise<ImageData>;
  checkStoragePermissions(): Promise<boolean>;
}

/**
 * 预览选项接口
 */
export interface PreviewOptionsInterface {
  showOriginal?: boolean;
  showProcessed?: boolean;
  showLayout?: boolean;
}

// PhotoPickerService接口定义
interface PhotoPickerService {
  selectPhoto(): Promise<ImageData>;
}

// 占位符实现类
class PhotoPickerServiceImpl implements PhotoPickerService {
  async selectPhoto(): Promise<ImageData> {
    return new ImageData(1, 1, new Uint8ClampedArray(4));
  }
  
  async checkStoragePermissions(): Promise<boolean> {
    return true;
  }
}

class FaceDetectionServiceImpl implements FaceDetectionService {
  async detectFaces(image: ImageData): Promise<FaceDetectionResult> {
    class FaceDetectionResultImpl implements FaceDetectionResult {
      count: number;
      faces: FaceRect[];
      
      constructor(count: number, faces: FaceRect[]) {
        this.count = count;
        this.faces = faces;
      }
    }
    
    return new FaceDetectionResultImpl(1, []);
  }
}

class CameraServiceImpl {
  async takePicture(): Promise<ImageData> {
    return new ImageData(1, 1, new Uint8ClampedArray(4));
  }
  
  async checkPermissions(): Promise<boolean> {
    return true;
  }

  async initialize(): Promise<void> {
    // 初始化实现
  }

  async capturePhoto(): Promise<ImageData> {
    return this.takePicture();
  }

  release(): void {
    // 释放资源
  }
}

class BackgroundServiceImpl implements BackgroundService {
  async generateBackground(backgroundConfig: BackgroundConfig, width: number, height: number): Promise<ImageData> {
    return new ImageData(width, height, new Uint8ClampedArray(width * height * 4));
  }

  async replaceBackgroundColor(originalImage: ImageData, maskImage: ImageData, backgroundColor: string): Promise<ImageData> {
    return originalImage;
  }

  async replaceBackgroundImage(originalImage: ImageData, maskImage: ImageData, backgroundImage: ImageData): Promise<ImageData> {
    return originalImage;
  }

  async replaceBackgroundGradient(originalImage: ImageData, maskImage: ImageData, gradientColors: string[], direction: import('./BackgroundService').GradientDirection): Promise<ImageData> {
    return originalImage;
  }

  async blurBackground(originalImage: ImageData, maskImage: ImageData, blurRadius: number): Promise<ImageData> {
    return originalImage;
  }
}

class ImageEnhancementServiceImpl implements ImageEnhancementService {
  async beautify(image: ImageData, intensity: number): Promise<ImageData> {
    return image;
  }

  async autoColorCorrection(image: ImageData): Promise<ImageData> {
    return image;
  }

  async optimizeSkinTone(image: ImageData, faceRect: FaceRect): Promise<ImageData> {
    return image;
  }

  async adjustBrightness(image: ImageData, brightness: number): Promise<ImageData> {
    return image;
  }

  async adjustContrast(image: ImageData, contrast: number): Promise<ImageData> {
    return image;
  }

  async adjustSaturation(image: ImageData, saturation: number): Promise<ImageData> {
    return image;
  }

  async sharpen(image: ImageData, intensity: number): Promise<ImageData> {
    return image;
  }

  async denoise(image: ImageData, intensity: number): Promise<ImageData> {
    return image;
  }
}

class ResultPreviewServiceImpl implements ResultPreviewService {
  async batchSave(images: ImageData[], saveOptions: SaveOptions): Promise<string[]> {
    return [];
  }

  async createPreview(originalImage: ImageData, processedImage: ImageData, options: PreviewOptions): Promise<PreviewResult> {
    class PreviewResultImpl implements PreviewResult {
      previewImage: ImageData;
      originalThumbnail?: ImageData;
      processedThumbnail?: ImageData;
      comparisonImage?: ImageData;
      metadata: PreviewMetadata;
      
      constructor(previewImage: ImageData, originalSize: Size, processedSize: Size) {
        this.previewImage = previewImage;
        class PreviewMetadataImpl implements PreviewMetadata {
          originalSize: Size;
          processedSize: Size;
          fileSize: number;
          processingTime: number;
          timestamp: Date;
          format: string;
          quality: number;
          
          constructor(originalSize: Size, processedSize: Size) {
            this.originalSize = originalSize;
            this.processedSize = processedSize;
            this.fileSize = 0;
            this.processingTime = 0;
            this.timestamp = new Date();
            this.format = 'JPEG';
            this.quality = 95;
          }
        }
        
        this.metadata = new PreviewMetadataImpl(originalSize, processedSize);
      }
    }
    
    class SizeImpl implements Size {
      width: number;
      height: number;
      
      constructor(width: number, height: number) {
        this.width = width;
        this.height = height;
      }
    }
    
    return new PreviewResultImpl(
      processedImage,
      new SizeImpl(originalImage.width, originalImage.height),
      new SizeImpl(processedImage.width, processedImage.height)
    );
  }

  async saveResult(image: ImageData, saveOptions: SaveOptions): Promise<string> {
    return '/mock/path/image.jpg';
  }

  async generateThumbnail(image: ImageData, size: ThumbnailSize): Promise<ImageData> {
    return image;
  }

  async createComparisonPreview(originalImage: ImageData, processedImage: ImageData): Promise<ImageData> {
    return processedImage;
  }
}

class PrintLayoutServiceImpl implements PrintLayoutService {
  async createStandardLayout(image: ImageData, photoSize: PhotoSize, paperSize: PaperSize, copies: number): Promise<ImageData> {
    return image;
  }

  async generateLayout(image: ImageData, paperSize: PaperSize, copies: number): Promise<ImageData> {
    return image;
  }

  async createCustomLayout(photo: ImageData, layout: LayoutConfig): Promise<ImageData> {
    return photo;
  }

  async addCutLines(layoutImage: ImageData, config: CutLineConfig): Promise<ImageData> {
    return layoutImage;
  }

  calculateOptimalLayout(photoSize: PhotoSize, paperSize: PaperSize, margin: number): LayoutConfig {
    class LayoutConfigImpl implements LayoutConfig {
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
      
      constructor(paperSize: PaperSize, photoSize: PhotoSize, rows: number, cols: number) {
        this.paperSize = paperSize;
        this.photoSize = photoSize;
        this.rows = rows;
        this.cols = cols;
        this.marginTop = margin;
        this.marginBottom = margin;
        this.marginLeft = margin;
        this.marginRight = margin;
        this.spacingX = margin;
        this.spacingY = margin;
        this.totalCopies = rows * cols;
      }
    }
    
    return new LayoutConfigImpl(paperSize, photoSize, 2, 2);
  }

  getAllSizes(): PaperSize[] {
    class PaperSizeImpl {
      name: string;
      width: number;
      height: number;
      dpi: number;
      
      constructor(name: string, width: number, height: number, dpi: number) {
        this.name = name;
        this.width = width;
        this.height = height;
        this.dpi = dpi;
      }
    }
    
    return [
      new PaperSizeImpl('A4', 210, 297, 300),
      new PaperSizeImpl('A5', 148, 210, 300)
    ];
  }
}

class PhotoCropServiceImpl implements PhotoCropService {
  async smartCrop(image: ImageData, targetSize: PhotoSize, faceRects: FaceRect[]): Promise<ImageData> {
    return image;
  }

  async cropIDPhoto(image: ImageData, targetSize: PhotoSize, faceRect?: FaceRect): Promise<ImageData> {
    return image;
  }

  async manualCrop(image: ImageData, cropRect: import('./PhotoCropService').CropRect, targetSize: PhotoSize): Promise<ImageData> {
    return image;
  }

  calculateOptimalCropRect(imageSize: Size, faceRect: FaceRect, targetSize: PhotoSize): CropRect {
    class CropRectImpl {
      x: number;
      y: number;
      width: number;
      height: number;
      
      constructor(x: number, y: number, width: number, height: number) {
        this.x = x;
        this.y = y;
        this.width = width;
        this.height = height;
      }
    }
    
    return new CropRectImpl(0, 0, targetSize.widthPx || 0, targetSize.heightPx || 0);
  }
}

class OptimizedModelManager {
  private static instance: OptimizedModelManager;
  
  public static getInstance(): OptimizedModelManager {
    if (!OptimizedModelManager.instance) {
      OptimizedModelManager.instance = new OptimizedModelManager();
    }
    return OptimizedModelManager.instance;
  }
  
  async loadModel(modelName: string): Promise<boolean> {
    return true;
  }

  getModelStatus(): ModelStatusResult {
    class ModelStatusResultImpl {
      isReady: boolean;
      loadedModels: string[];
      
      constructor(isReady: boolean, loadedModels: string[]) {
        this.isReady = isReady;
        this.loadedModels = loadedModels;
      }
    }
    
    return new ModelStatusResultImpl(true, ['matting_model', 'face_detection_model']);
  }

  setBeastMode(enabled: boolean): void {
    // 实现
  }

  cleanup(): void {
    // 清理实现
  }
}

/**
 * 证件照制作主服务 - 整合所有功能模块
 */
export class IDPhotoMasterService {
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();
  
  // 核心服务实例
  private imageProcessingService: ImageProcessingService = new ImageProcessingService();
  private cameraService: CameraServiceImpl = new CameraServiceImpl();
  private photoPickerService: PhotoPickerServiceImpl = new PhotoPickerServiceImpl();
  private backgroundService: BackgroundServiceImpl = new BackgroundServiceImpl();
  private cropService: PhotoCropServiceImpl = new PhotoCropServiceImpl();
  private enhancementService: ImageEnhancementServiceImpl = new ImageEnhancementServiceImpl();
  public previewService: ResultPreviewServiceImpl = new ResultPreviewServiceImpl();
  public layoutService: PrintLayoutServiceImpl = new PrintLayoutServiceImpl();
  private faceDetectionService: FaceDetectionService = new FaceDetectionServiceImpl();
  private modelManager: OptimizedModelManager = OptimizedModelManager.getInstance();

  // 处理状态
  private isProcessing: boolean = false;
  private currentProgress: number = 0;
  private progressCallback?: (progress: number, message: string) => void;

  constructor() {
    try {
      this.logger.info('IDPhotoMasterService', '正在初始化证件照服务');
      // Services are initialized directly in the property declarations
      // 添加基本的初始化验证
      if (!this.logger) {
        throw new Error('Logger初始化失败');
      }
      this.logger.info('IDPhotoMasterService', '证件照服务初始化完成');
    } catch (error) {
      console.error('IDPhotoMasterService构造函数异常:', error);
      // 不重新抛出异常，避免应用崩溃
    }
  }

  /**
   * 设置进度回调
   */
  setProgressCallback(callback: (progress: number, message: string) => void): void {
    this.progressCallback = callback;
  }

  /**
   * 更新进度
   */
  private updateProgress(progress: number, message: string): void {
    this.currentProgress = progress;
    if (this.progressCallback) {
      this.progressCallback(progress, message);
    }
    this.logger.info('IDPhotoMaster', `进度: ${progress}% - ${message}`);
  }

  /**
   * 完整的证件照制作流程
   */
  async createIDPhoto(originalImage: ImageData, config: IDPhotoConfig): Promise<IDPhotoResult> {
    this.updateProgress(0, '开始处理');
    const startTime = Date.now();
    
    try {
      this.isProcessing = true;
      this.updateProgress(0, '开始处理证件照');

      // 1. 人脸检测和分析
      this.updateProgress(50, '人脸检测和分析');
      const faceDetectionResult = await this.faceDetectionService.detectFaces(originalImage);

      // 2. AI人像抠图
      this.updateProgress(10, 'AI人像抠图中');
      const mattedImage = await this.imageProcessingService.processMatting(originalImage, config.mattingModel || 'modnet');
      const mattingSuccessValue = true;

      // 3. 智能裁剪
      this.updateProgress(20, '智能裁剪证件照');
      const photoSizeWithCategory: PhotoSize = {
        name: config.photoSize.name,
        width: config.photoSize.width,
        height: config.photoSize.height,
        widthPx: config.photoSize.width * 300 / 25.4, // 转换为像素
        heightPx: config.photoSize.height * 300 / 25.4, // 转换为像素
        dpi: 300,
        category: config.photoSize.category || '证件照'
      };
      const croppedImage: ImageData = await this.cropService.smartCrop(
        originalImage,
        photoSizeWithCategory,
        [] as FaceRect[]
      );

      // 3. 生成背景
      this.updateProgress(30, '生成背景');
      
      class DefaultBackgroundConfig implements BackgroundConfig {
        type: 'solid' | 'gradient' | 'image';
        solidColor?: string;
        gradientColors?: string[];
        imageUrl?: string;
        opacity?: number;
        
        constructor() {
          this.type = 'solid';
          this.solidColor = '#FFFFFF';
        }
      }
      
      const backgroundConfig: BackgroundConfig = config?.backgroundConfig || new DefaultBackgroundConfig();
      const backgroundImage: ImageData = await this.backgroundService.generateBackground(
        backgroundConfig,
        config?.photoSize?.widthPx || 295,
        config?.photoSize?.heightPx || 413
      );

      // 4. 合成最终图像
      this.updateProgress(60, '合成图像');
      const compositeImage = await this.imageProcessingService.compositeImages(
        mattedImage,
        backgroundImage
      );
      
      let processedImage = compositeImage;

      // 5. 图像增强
      this.updateProgress(80, '图像增强处理');
      if (config?.enhancementConfig?.enabled) {
        if (config?.enhancementConfig?.beautify) {
          processedImage = await this.enhancementService.beautify(
            processedImage,
            config?.enhancementConfig?.beautifyIntensity || 0.3
          );
        }
        
        if (config?.enhancementConfig?.autoColorCorrection) {
          processedImage = await this.enhancementService.autoColorCorrection(processedImage);
        }

        if (config?.enhancementConfig?.skinOptimization) {
          const faceRect = faceDetectionResult?.faces?.[0];
          if (faceRect) {
            processedImage = await this.enhancementService.optimizeSkinTone(
              processedImage,
              faceRect
            );
          }
        }
      }

      // 7. 生成预览
      this.updateProgress(70, '生成预览');
      const previewResult: PreviewResultInterface = {
        previewImage: processedImage,
        metadata: new Map<string, string | number>(),
        thumbnailUrl: '',
        originalSize: { width: originalImage.width, height: originalImage.height },
        processedSize: { width: processedImage.width, height: processedImage.height }
      };

      // 6. 排版处理
      let layoutImage: ImageData | undefined = undefined;
      if (config?.layoutConfig) {
        this.updateProgress(85, '生成排版');
        const paperSize: PaperSize = {
          name: config?.layoutConfig?.paperSize?.name || 'A4',
          width: config?.layoutConfig?.paperSize?.width || 210,
          height: config?.layoutConfig?.paperSize?.height || 297,
          dpi: config?.layoutConfig?.paperSize?.dpi || 300
        };
        layoutImage = await this.layoutService.createStandardLayout(
          processedImage,
          config?.photoSize,
          paperSize,
          config?.layoutConfig?.copies || 1
        );
      }

      // 7. 保存处理
      let savedPaths: string[] = [];
      if (config?.saveConfig) {
        this.updateProgress(90, '保存处理结果');
        const imagesToSave = [processedImage];
        if (layoutImage) {
          imagesToSave.push(layoutImage);
        }
        
        // 类型转换
        class SaveOptionsImpl implements SaveOptions {
          format: 'JPEG' | 'PNG' | 'WEBP';
          quality: number;
          fileName?: string;
          directory?: string;
          addTimestamp: boolean;
          
          constructor(format: 'JPEG' | 'PNG' | 'WEBP', quality: number, fileName?: string, directory?: string) {
            this.format = format;
            this.quality = quality;
            this.fileName = fileName;
            this.directory = directory;
            this.addTimestamp = true;
          }
        }
        
        const saveOptions = new SaveOptionsImpl(
          config.saveConfig.format === 'JPEG' ? 'JPEG' : 'PNG',
          config.saveConfig.quality,
          config.saveConfig.fileName,
          config.saveConfig.directory
        );
        
        savedPaths = await this.previewService.batchSave(imagesToSave, saveOptions);
      }
      // 8. 生成结果
      this.updateProgress(90, '生成最终结果');
      const endTime = Date.now();
      
      class ResultMetadata {
        private data: Map<string, string | number | object> = new Map();
        
        set(key: string, value: string | number | object): void {
          this.data.set(key, value);
        }
        
        get(key: string): string | number | object | undefined {
          return this.data.get(key);
        }
        
        toMap(): Map<string, string | number | object> {
          return this.data;
        }
      }
      
      const resultMetadata = new ResultMetadata();
      resultMetadata.set('photoSize', config.photoSize);
      resultMetadata.set('backgroundConfig', backgroundConfig);
      interface EnhancementConfigDefault {
        enabled: boolean;
      }
      const defaultEnhancement: EnhancementConfigDefault = { enabled: false };
      resultMetadata.set('enhancementConfig', config?.enhancementConfig || defaultEnhancement);
      resultMetadata.set('processingTime', endTime - startTime);
      resultMetadata.set('faceCount', String(faceDetectionResult.count));
      resultMetadata.set('mattingSuccess', String(mattingSuccessValue));
      resultMetadata.set('createdAt', new Date().toISOString());
      
      class IDPhotoResultImpl implements IDPhotoResult {
        originalImage: ImageData;
        processedImage: ImageData;
        metadata: Map<string, string | number | object> | IDPhotoMetadata;
        previewResult: PreviewResultInterface;
        faceDetectionResult: FaceDetectionResult;
        mattingResult: MattingResult;
        savedPaths: string[];
        processingTime: number;
        success: boolean;
        layoutImage?: ImageData;
        
        constructor(
          originalImage: ImageData,
          processedImage: ImageData,
          metadata: Map<string, string | number | object>,
          savedPaths: string[],
          processingTime: number,
          layoutImage?: ImageData
        ) {
          this.originalImage = originalImage;
          this.processedImage = processedImage;
          this.metadata = metadata;
          this.savedPaths = savedPaths;
          this.processingTime = processingTime;
          this.success = true;
          this.layoutImage = layoutImage;
          
          class PreviewResultImplInner implements PreviewResultInterface {
            previewImage: ImageData;
            metadata: Map<string, string | number>;
            thumbnailUrl?: string;
            originalSize: Size;
            processedSize: Size;
            
            constructor(previewImage: ImageData, originalSize: Size, processedSize: Size) {
              this.previewImage = previewImage;
              this.metadata = new Map<string, string | number>([['format', 'jpg'], ['quality', 95], ['size', previewImage.width * previewImage.height]]);
              this.thumbnailUrl = '';
              this.originalSize = originalSize;
              this.processedSize = processedSize;
            }
          }
          
          class FaceDetectionResultImplInner implements FaceDetectionResult {
            count: number;
            faces: FaceRect[];
            
            constructor(count: number, faces: FaceRect[]) {
              this.count = count;
              this.faces = faces;
            }
          }
          
          class SizeImplementation implements Size {
            width: number;
            height: number;
            
            constructor(width: number, height: number) {
              this.width = width;
              this.height = height;
            }
          }
          
          class MattingResultImpl implements MattingResult {
            success: boolean;
            quality: number;
            
            constructor(success: boolean, quality: number) {
              this.success = success;
              this.quality = quality;
            }
          }
          
          this.previewResult = new PreviewResultImplInner(
            processedImage,
            new SizeImplementation(originalImage.width, originalImage.height),
            new SizeImplementation(processedImage.width, processedImage.height)
          );
          
          this.faceDetectionResult = new FaceDetectionResultImplInner(1, []);
          this.mattingResult = new MattingResultImpl(true, 0.95);
        }
      }
      
      const result = new IDPhotoResultImpl(
        originalImage,
        processedImage,
        resultMetadata.toMap(),
        savedPaths || [],
        endTime - startTime,
        layoutImage
      );

      this.logger.info('IDPhotoMaster', '证件照制作流程完成');
      return result;

    } catch (error) {
      this.updateProgress(0, '处理失败');
      const appError = this.errorHandler.createImageProcessingError('证件照制作失败');
      this.logger.error('IDPhotoMaster', appError.message, error as Error);
      throw appError;
    } finally {
      this.isProcessing = false;
    }
  }

  /**
   * 快速证件照制作（使用默认配置）
   */
  async quickCreateIDPhoto(originalImage: ImageData, photoSize: PhotoSize, backgroundColor: string): Promise<IDPhotoResult> {
    class QuickIDPhotoConfig implements IDPhotoConfig {
      photoSize: PhotoSize;
      backgroundConfig: BackgroundConfig;
      enhancementConfig: EnhancementConfig;
      
      constructor(photoSize: PhotoSize, backgroundColor: string) {
        this.photoSize = photoSize;
        this.backgroundConfig = {
          type: 'solid',
          solidColor: backgroundColor
        } as BackgroundConfig;
        this.enhancementConfig = {
          enabled: true,
          beautify: true,
          beautifyIntensity: 0.3,
          autoColorCorrection: true
        };
      }
    }
    
    const config = new QuickIDPhotoConfig(photoSize, backgroundColor);
    return await this.createIDPhoto(originalImage, config);
  }

  /**
   * 批量处理证件照
   */
  async batchCreateIDPhotos(configs: IDPhotoConfig[]): Promise<IDPhotoResult[]> {
    const results: IDPhotoResult[] = [];
    
    for (let i = 0; i < configs.length; i++) {
      this.updateProgress(
        Math.round((i / configs.length) * 100),
        `处理第 ${i + 1}/${configs.length} 张照片`
      );
      
      try {
        const imageData = configs[i].imageSource || new ImageData(1, 1, new Uint8ClampedArray(4));
        const result = await this.createIDPhoto(imageData, configs[i]);
        results.push(result);
      } catch (error) {
        this.logger.error('IDPhotoMaster', `批量处理第 ${i + 1} 张照片失败`, error as Error);
        // 继续处理下一张
      }
    }
    
    return results;
  }

  /**
   * 获取可用纸张尺寸
   */
  getAvailablePaperSizes(): PaperSize[] {
    return this.layoutService.getAllSizes();
  }

  /**
   * 检查服务状态
   */
  async checkServiceStatus(): Promise<ServiceStatus> {
    try {
      // 检查AI模型状态
      let modelStatus: ModelStatusResult;
      try {
        modelStatus = this.modelManager.getModelStatus();
      } catch (error) {
        this.logger.warn('IDPhotoMasterService', '模型状态检查失败，使用默认状态');
        class DefaultModelStatus implements ModelStatusResult {
          isReady: boolean = false;
          loadedModels: string[] = [];
        }
        modelStatus = new DefaultModelStatus();
      }
      
      // 检查相机权限
      let cameraPermission: boolean = false;
      try {
        cameraPermission = await this.cameraService.checkPermissions();
      } catch (error) {
        this.logger.warn('IDPhotoMasterService', '相机权限检查失败，默认为false');
      }
      
      // 检查存储权限
      let storagePermission: boolean = false;
      try {
        storagePermission = await this.photoPickerService.checkStoragePermissions();
      } catch (error) {
        this.logger.warn('IDPhotoMasterService', '存储权限检查失败，默认为false');
      }

      class ServiceStatusImpl implements ServiceStatus {
        aiModelsLoaded: boolean;
        cameraPermission: boolean;
        storagePermission: boolean;
        isReady: boolean;
        
        constructor(aiModelsLoaded: boolean, cameraPermission: boolean, storagePermission: boolean) {
          this.aiModelsLoaded = aiModelsLoaded;
          this.cameraPermission = cameraPermission;
          this.storagePermission = storagePermission;
          this.isReady = aiModelsLoaded && cameraPermission && storagePermission;
        }
      }
      
      return new ServiceStatusImpl(
        modelStatus.loadedModels.length > 0,
        cameraPermission,
        storagePermission
      );
    } catch (error) {
      this.logger.error('IDPhotoMaster', '检查服务状态失败', error as Error);
      
      class ServiceStatusImpl implements ServiceStatus {
        aiModelsLoaded: boolean;
        cameraPermission: boolean;
        storagePermission: boolean;
        isReady: boolean;
        
        constructor(aiModelsLoaded: boolean, cameraPermission: boolean, storagePermission: boolean) {
          this.aiModelsLoaded = aiModelsLoaded;
          this.cameraPermission = cameraPermission;
          this.storagePermission = storagePermission;
          this.isReady = aiModelsLoaded && cameraPermission && storagePermission;
        }
      }
      
      return new ServiceStatusImpl(false, false, false);
    }
  }

  /**
   * 预热服务（预加载模型等）
   */
  async warmupService(): Promise<void> {
    try {
      this.logger.info('IDPhotoMaster', '开始预热服务');
      
      // 预加载AI模型
      await this.modelManager.setBeastMode(true);
      
      this.logger.info('IDPhotoMaster', '服务预热完成');
    } catch (error) {
      this.logger.error('IDPhotoMaster', '服务预热失败', error as Error);
    }
  }

  /**
   * 释放资源
   */
  async dispose(): Promise<void> {
    try {
      await this.cameraService.release();
      await this.modelManager.cleanup();
      this.logger.info('IDPhotoMaster', '资源释放完成');
    } catch (error) {
      this.logger.error('IDPhotoMaster', '资源释放失败', error as Error);
    }
  }

  // 私有方法
  private async getSourceImage(imageSource: ImageSource): Promise<ImageData> {
    switch (imageSource.type) {
      case 'camera':
        await this.cameraService.initialize();
        return await this.cameraService.capturePhoto();
      
      case 'gallery':
        return await this.photoPickerService.selectPhoto();
      
      case 'file':
        if (!imageSource.imageData) {
          throw new Error('图像数据为空');
        }
        return imageSource.imageData;
      
      default:
        throw new Error('不支持的图像源类型');
    }
  }
}

export interface ImageSource {
  type: 'camera' | 'gallery' | 'file';
  imageData?: ImageData;
}

export interface PrintConfig {
  enabled: boolean;
  paperSize: PaperSize;
  copies?: number;
  addCutLines?: boolean;
}

// SaveOptions已在PhotoTypes中定义

export interface WatermarkConfig {
  text: string;
  position: 'top-left' | 'top-right' | 'bottom-left' | 'bottom-right' | 'center';
  fontSize: number;
  color: string;
  opacity: number;
  fontFamily?: string;
}
