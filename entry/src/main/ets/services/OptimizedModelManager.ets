import { AIInferenceServiceImpl } from './AIInferenceService';
import { MattingModelService, FaceDetectionService } from './MattingModelService';
import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';
import { ConfigServiceImpl, UserPreferences } from './ConfigService';

/**
 * 模型使用统计类
 */
class ModelUsageCount {
  public matting: number = 0;
  public faceDetection: number = 0;
  public enhancement: number = 0;
  
  public getCount(modelName: string): number {
    switch (modelName) {
      case 'matting': return this.matting;
      case 'faceDetection': return this.faceDetection;
      case 'enhancement': return this.enhancement;
      default: return 0;
    }
  }
  
  public setCount(modelName: string, count: number): void {
    switch (modelName) {
      case 'matting': this.matting = count; break;
      case 'faceDetection': this.faceDetection = count; break;
      case 'enhancement': this.enhancement = count; break;
    }
  }
}

/**
 * 模型状态接口
 */
interface ModelManagerStatus {
  isInitialized: boolean;
  beastMode: boolean;
  loadedModels: string[];
  modelUsageCount: ModelUsageCount;
  memoryUsage: number;
}

/**
 * 优化的模型管理器
 * 支持预加载、缓存策略、内存管理等性能优化
 */
export class OptimizedModelManager {
  private static instance: OptimizedModelManager;
  private aiService: AIInferenceServiceImpl;
  private mattingService: MattingModelService;
  private faceDetectionService: FaceDetectionService;
  private configService: ConfigServiceImpl;
  private logger: Logger = Logger.getInstance();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();
  
  // 性能优化相关
  private isInitialized: boolean = false;
  private beastMode: boolean = false;
  private preloadedModels: Set<string> = new Set();
  private modelUsageCount: Map<string, number> = new Map();
  private lastUsedTime: Map<string, number> = new Map();

  private constructor() {
    this.aiService = new AIInferenceServiceImpl();
    this.mattingService = new MattingModelService(this.aiService);
    this.faceDetectionService = new FaceDetectionService();
    this.configService = new ConfigServiceImpl();
  }

  static getInstance(): OptimizedModelManager {
    if (!OptimizedModelManager.instance) {
      OptimizedModelManager.instance = new OptimizedModelManager();
    }
    return OptimizedModelManager.instance;
  }

  /**
   * 初始化模型管理器
   */
  async initialize(): Promise<void> {
    if (this.isInitialized) {
      return;
    }

    try {
      this.logger.info('ModelManager', '初始化优化模型管理器');

      // 初始化AI推理服务
      await this.aiService.initialize();

      // 获取用户配置
      const preferences = await this.configService.getUserPreferences();
      this.beastMode = preferences.beastMode;

      // 预加载默认模型
      await this.preloadDefaultModels(preferences);

      this.isInitialized = true;
      this.logger.info('ModelManager', `模型管理器初始化完成 (野兽模式: ${this.beastMode})`);
    } catch (error) {
      const appError = this.errorHandler.createModelError('模型管理器初始化失败');
      this.logger.error('ModelManager', appError.message, error as Error);
      throw appError;
    }
  }

  /**
   * 执行人像抠图
   */
  async performMatting(imageData: ImageData, modelName?: string): Promise<ImageData> {
    await this.ensureInitialized();

    const preferences = await this.configService.getUserPreferences();
    const targetModel = modelName || preferences.defaultMattingModel;

    try {
      // 记录模型使用情况
      this.recordModelUsage(targetModel);

      // 执行抠图
      const result = await this.mattingService.performMatting(imageData, targetModel);

      // 如果不是野兽模式，考虑释放不常用的模型
      if (!this.beastMode) {
        await this.cleanupUnusedModels();
      }

      return result;
    } catch (error) {
      this.logger.error('ModelManager', `抠图处理失败: ${targetModel}`, error as Error);
      throw new Error(`抠图处理失败: ${targetModel}`);
    }
  }

  /**
   * 人脸检测和对齐
   */
  async detectAndAlignFace(imageData: ImageData): Promise<ImageData> {
    try {
      const faceBox = await this.faceDetectionService.detectFace(imageData);
      if (faceBox) {
        return await this.faceDetectionService.alignFace(imageData, faceBox);
      }
      return imageData;
    } catch (error) {
      this.logger.error('ModelManager', '人脸检测失败', error.message || 'Unknown error');
      return imageData;
    }
  }

  /**
   * 切换野兽模式
   */
  async setBeastMode(enabled: boolean): Promise<void> {
    this.beastMode = enabled;
    
    if (enabled) {
      // 野兽模式：预加载所有常用模型
      await this.preloadAllModels();
      this.logger.info('ModelManager', '已启用野兽模式 - 所有模型保持加载状态');
    } else {
      // 普通模式：清理不常用模型
      await this.cleanupUnusedModels();
      this.logger.info('ModelManager', '已禁用野兽模式 - 启用智能内存管理');
    }

    // 保存配置
    const preferences = await this.configService.getUserPreferences();
    preferences.beastMode = enabled;
    await this.configService.saveUserPreferences(preferences);
  }

  /**
   * 获取模型状态信息
   */
  getModelStatus(): ModelStatus {
    const usageCount = new ModelUsageCount();
    const entries = this.modelUsageCount.entries();
    for (const entry of entries) {
      const key = entry[0];
      const value = entry[1];
      usageCount.setCount(key, value);
    }
    
    const status = new ModelStatus();
    status.isInitialized = this.isInitialized;
    status.beastMode = this.beastMode;
    status.loadedModels = Array.from(this.preloadedModels);
    status.modelUsageCount = usageCount;
    status.memoryUsage = this.estimateMemoryUsage();
    return status;
  }

  /**
   * 清理所有资源
   */
  async cleanup(): Promise<void> {
    try {
      await this.aiService.cleanup();
      this.preloadedModels.clear();
      this.modelUsageCount.clear();
      this.lastUsedTime.clear();
      this.isInitialized = false;
      this.logger.info('ModelManager', '模型管理器已清理');
    } catch (error) {
      this.logger.error('ModelManager', '模型清理失败', error.message || 'Unknown error');
    }
  }

  // 私有方法
  private async ensureInitialized(): Promise<void> {
    if (!this.isInitialized) {
      await this.initialize();
    }
  }

  private async preloadDefaultModels(preferences: UserPreferences): Promise<void> {
    try {
      // 预加载默认抠图模型
      await this.mattingService.loadMattingModel(preferences.defaultMattingModel);
      this.preloadedModels.add(preferences.defaultMattingModel);

      this.logger.info('ModelManager', `预加载默认模型: ${preferences.defaultMattingModel}`);
    } catch (error) {
      this.logger.error('ModelManager', '模型预加载失败', error as Error);
    }
  }

  private async preloadAllModels(): Promise<void> {
    const availableModels = this.mattingService.getAvailableModels();
    
    for (const modelName of availableModels) {
      try {
        if (!this.preloadedModels.has(modelName)) {
          await this.mattingService.loadMattingModel(modelName);
          this.preloadedModels.add(modelName);
        }
      } catch (error) {
        this.logger.warn('ModelManager', `预加载模型失败: ${modelName}`, (error as Error).message);
      }
    }
  }

  private recordModelUsage(modelName: string): void {
    // 更新使用次数
    const currentCount = this.modelUsageCount.get(modelName) || 0;
    this.modelUsageCount.set(modelName, currentCount + 1);

    // 更新最后使用时间
    this.lastUsedTime.set(modelName, Date.now());
  }

  private async cleanupUnusedModels(): Promise<void> {
    const now = Date.now();
    const UNUSED_THRESHOLD = 5 * 60 * 1000; // 5分钟未使用

    const entries = this.lastUsedTime.entries();
    for (const entry of entries) {
      const modelName = entry[0];
      const lastUsed = entry[1];
      if (now - lastUsed > UNUSED_THRESHOLD) {
        const usageCount = this.modelUsageCount.get(modelName) || 0;
        
        // 如果使用次数较少且长时间未使用，则卸载
        if (usageCount < 3) {
          try {
            await this.mattingService.unloadModel(modelName);
            this.preloadedModels.delete(modelName);
            this.lastUsedTime.delete(modelName);
            this.logger.info('ModelManager', `已卸载不常用模型: ${modelName}`);
          } catch (error) {
            this.logger.warn('ModelManager', `卸载模型失败: ${modelName}`, (error as Error).message);
          }
        }
      }
    }
  }

  private estimateMemoryUsage(): number {
    // 估算内存使用量
    const modelCount = this.preloadedModels.size;
    const estimatedMB = modelCount * 25; // 每个模型约25MB
    return estimatedMB;
  }
}


/**
 * 模型状态类
 */
export class ModelStatus {
  public isInitialized: boolean = false;
  public beastMode: boolean = false;
  public loadedModels: string[] = [];
  public modelUsageCount: ModelUsageCount = new ModelUsageCount();
  public memoryUsage: number = 0;
}
