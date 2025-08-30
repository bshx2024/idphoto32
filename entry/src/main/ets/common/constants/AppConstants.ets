/**
 * 应用通用常量定义
 */
export class AppConstants {
  // 应用版本
  static readonly APP_VERSION: string = '1.0.0';
  
  // 默认语言
  static readonly DEFAULT_LANGUAGE: string = 'zh';
  
  // 支持的语言列表
  static readonly SUPPORTED_LANGUAGES: string[] = ['zh', 'en', 'ko', 'ja'];
  
  // 文件相关常量
  static readonly MAX_FILE_SIZE: number = 20 * 1024 * 1024; // 20MB
  
  // 缓存相关
  static readonly CACHE_MAX_SIZE: number = 50;
  
  // 网络请求超时时间（毫秒）
  static readonly NETWORK_TIMEOUT: number = 30000;
}