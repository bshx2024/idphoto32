import { preferences } from '@kit.ArkData';
import { AppConstants } from '../common/constants/AppConstants';
import { PhotoConstants } from '../common/constants/PhotoConstants';

/**
 * 配置管理服务接口
 */
export interface ConfigService {
  /**
   * 获取配置值
   * @param key 配置键
   * @param defaultValue 默认值
   * @returns 配置值
   */
  getConfig<T extends string | number | boolean | Uint8Array>(key: string, defaultValue: T): Promise<T>;

  /**
   * 设置配置值
   * @param key 配置键
   * @param value 配置值
   */
  setConfig<T extends string | number | boolean | Uint8Array>(key: string, value: T): Promise<void>;

  /**
   * 获取用户偏好设置
   * @returns 用户偏好设置
   */
  getUserPreferences(): Promise<UserPreferences>;

  /**
   * 保存用户偏好设置
   * @param preferences 用户偏好设置
   */
  saveUserPreferences(preferences: UserPreferences): Promise<void>;

  /**
   * 获取应用配置
   * @returns 应用配置
   */
  getAppConfig(): Promise<AppConfig>;

  /**
   * 保存应用配置
   * @param config 应用配置
   */
  saveAppConfig(config: AppConfig): Promise<void>;

  /**
   * 重置为默认配置
   */
  resetToDefault(): Promise<void>;
}

/**
 * 用户偏好设置
 */
export interface UserPreferences {
  // 默认抠图模型
  defaultMattingModel: string;
  // 默认人脸检测模型
  defaultFaceDetectModel: string;
  // 默认背景色
  defaultBackgroundColor: string;
  // 默认背景渲染模式
  defaultRenderMode: number;
  // 默认DPI
  defaultDPI: number;
  // 是否启用美颜
  enableBeauty: boolean;
  // 美颜强度
  beautyIntensity: number;
  // 语言设置
  language: string;
  // 是否显示引导
  showGuide: boolean;
  // 野兽模式（高性能模式）
  beastMode: boolean;
}

/**
 * 应用配置接口
 */
export interface AppConfig {
  // 自动保存
  autoSave: boolean;
  // 启用美颜
  enableBeautify: boolean;
  // 启用自动增强
  enableAutoEnhancement: boolean;
  // 默认照片尺寸
  defaultPhotoSize: string;
  // 默认背景色
  defaultBackgroundColor: string;
  // 图像质量
  imageQuality: number;
  // 启用触觉反馈
  enableHapticFeedback: boolean;
  // 启用音效
  enableSoundEffects: boolean;
  // 主题模式
  isDarkMode: boolean;
}

/**
 * 配置管理服务实现
 */
export class ConfigServiceImpl implements ConfigService {
  private preferencesHelper: preferences.Preferences | null = null;
  private readonly PREFERENCES_NAME = 'idphoto_preferences';

  constructor() {
    this.initPreferences();
  }

  private async initPreferences(): Promise<void> {
    try {
      this.preferencesHelper = await preferences.getPreferences(globalThis.abilityContext, this.PREFERENCES_NAME);
    } catch (error) {
      console.error('初始化配置失败:', error);
    }
  }

  async getConfig<T extends string | number | boolean | Uint8Array>(key: string, defaultValue: T): Promise<T> {
    try {
      if (!this.preferencesHelper) {
        await this.initPreferences();
      }
      
      const value = await this.preferencesHelper?.get(key, defaultValue as string | number | boolean | Uint8Array);
      return value as T;
    } catch (error) {
      console.error(`获取配置失败: ${key}`, error);
      return defaultValue;
    }
  }

  async setConfig<T extends string | number | boolean | Uint8Array>(key: string, value: T): Promise<void> {
    try {
      if (!this.preferencesHelper) {
        await this.initPreferences();
      }
      
      await this.preferencesHelper?.put(key, value as string | number | boolean | Uint8Array);
      await this.preferencesHelper?.flush();
      console.log(`设置配置: ${key}`);
    } catch (error) {
      console.error(`配置设置失败: ${key}`, error);
      throw new Error(`配置设置失败: ${key}`);
    }
  }

  async getUserPreferences(): Promise<UserPreferences> {
    const defaultPreferences: UserPreferences = {
      defaultMattingModel: PhotoConstants.MATTING_MODELS[0],
      defaultFaceDetectModel: PhotoConstants.FACE_DETECT_MODELS[0],
      defaultBackgroundColor: PhotoConstants.DEFAULT_BACKGROUND_COLOR,
      defaultRenderMode: 0,
      defaultDPI: PhotoConstants.DEFAULT_DPI,
      enableBeauty: true,
      beautyIntensity: 30,
      language: AppConstants.DEFAULT_LANGUAGE,
      showGuide: true,
      beastMode: false
    };

    try {
      const preferences: UserPreferences = {
        defaultMattingModel: await this.getConfig('defaultMattingModel', defaultPreferences.defaultMattingModel),
        defaultFaceDetectModel: await this.getConfig('defaultFaceDetectModel', defaultPreferences.defaultFaceDetectModel),
        defaultBackgroundColor: await this.getConfig('defaultBackgroundColor', defaultPreferences.defaultBackgroundColor),
        defaultRenderMode: await this.getConfig('defaultRenderMode', defaultPreferences.defaultRenderMode),
        defaultDPI: await this.getConfig('defaultDPI', defaultPreferences.defaultDPI),
        enableBeauty: await this.getConfig('enableBeauty', defaultPreferences.enableBeauty),
        beautyIntensity: await this.getConfig('beautyIntensity', defaultPreferences.beautyIntensity),
        language: await this.getConfig('language', defaultPreferences.language),
        showGuide: await this.getConfig('showGuide', defaultPreferences.showGuide),
        beastMode: await this.getConfig('beastMode', defaultPreferences.beastMode)
      };

      return preferences;
    } catch (error) {
      console.error('获取用户偏好设置失败:', error);
      return defaultPreferences;
    }
  }

  async saveUserPreferences(preferences: UserPreferences): Promise<void> {
    try {
      await this.setConfig('defaultMattingModel', preferences.defaultMattingModel);
      await this.setConfig('defaultFaceDetectModel', preferences.defaultFaceDetectModel);
      await this.setConfig('defaultBackgroundColor', preferences.defaultBackgroundColor);
      await this.setConfig('defaultRenderMode', preferences.defaultRenderMode);
      await this.setConfig('defaultDPI', preferences.defaultDPI);
      await this.setConfig('enableBeauty', preferences.enableBeauty);
      await this.setConfig('beautyIntensity', preferences.beautyIntensity);
      await this.setConfig('language', preferences.language);
      await this.setConfig('showGuide', preferences.showGuide);
      await this.setConfig('beastMode', preferences.beastMode);
    } catch (error) {
      console.error('保存用户偏好设置失败:', error);
      throw new Error('保存用户偏好设置失败');
    }
  }

  async getAppConfig(): Promise<AppConfig> {
    const defaultConfig: AppConfig = {
      autoSave: true,
      enableBeautify: true,
      enableAutoEnhancement: true,
      defaultPhotoSize: '一寸',
      defaultBackgroundColor: '#FFFFFF',
      imageQuality: 95,
      enableHapticFeedback: true,
      enableSoundEffects: false,
      isDarkMode: false
    };

    try {
      const config: AppConfig = {
        autoSave: await this.getConfig('autoSave', defaultConfig.autoSave),
        enableBeautify: await this.getConfig('enableBeautify', defaultConfig.enableBeautify),
        enableAutoEnhancement: await this.getConfig('enableAutoEnhancement', defaultConfig.enableAutoEnhancement),
        defaultPhotoSize: await this.getConfig('defaultPhotoSize', defaultConfig.defaultPhotoSize),
        defaultBackgroundColor: await this.getConfig('defaultBackgroundColor', defaultConfig.defaultBackgroundColor),
        imageQuality: await this.getConfig('imageQuality', defaultConfig.imageQuality),
        enableHapticFeedback: await this.getConfig('enableHapticFeedback', defaultConfig.enableHapticFeedback),
        enableSoundEffects: await this.getConfig('enableSoundEffects', defaultConfig.enableSoundEffects),
        isDarkMode: await this.getConfig('isDarkMode', defaultConfig.isDarkMode)
      };

      return config;
    } catch (error) {
      console.error('获取应用配置失败:', error);
      return defaultConfig;
    }
  }

  async saveAppConfig(config: AppConfig): Promise<void> {
    try {
      await this.setConfig('autoSave', config.autoSave);
      await this.setConfig('enableBeautify', config.enableBeautify);
      await this.setConfig('enableAutoEnhancement', config.enableAutoEnhancement);
      await this.setConfig('defaultPhotoSize', config.defaultPhotoSize);
      await this.setConfig('defaultBackgroundColor', config.defaultBackgroundColor);
      await this.setConfig('imageQuality', config.imageQuality);
      await this.setConfig('enableHapticFeedback', config.enableHapticFeedback);
      await this.setConfig('enableSoundEffects', config.enableSoundEffects);
      await this.setConfig('isDarkMode', config.isDarkMode);
    } catch (error) {
      console.error('保存应用配置失败:', error);
      throw new Error('保存应用配置失败');
    }
  }

  async resetToDefault(): Promise<void> {
    try {
      if (!this.preferencesHelper) {
        await this.initPreferences();
      }
      
      await this.preferencesHelper?.clear();
      await this.preferencesHelper?.flush();
    } catch (error) {
      console.error('重置配置失败:', error);
      throw new Error('重置配置失败');
    }
  }
}
