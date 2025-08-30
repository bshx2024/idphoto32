import { Logger } from './Logger';

/**
 * 错误类型枚举
 */
export enum ErrorType {
  NETWORK_ERROR = 'NETWORK_ERROR',
  FILE_ERROR = 'FILE_ERROR',
  MODEL_ERROR = 'MODEL_ERROR',
  IMAGE_PROCESSING_ERROR = 'IMAGE_PROCESSING_ERROR',
  PERMISSION_ERROR = 'PERMISSION_ERROR',
  VALIDATION_ERROR = 'VALIDATION_ERROR',
  UNKNOWN_ERROR = 'UNKNOWN_ERROR'
}

/**
 * 错误详情接口
 */
export class ErrorDetails {
  public message?: string;
  public code?: number;
  public timestamp?: number;
  public context?: string;
  public severity?: string;
  public recoverable?: boolean;
}

/**
 * 应用错误类
 */
export class AppError extends Error {
  public readonly type: ErrorType;
  public readonly code: string;
  public readonly details?: ErrorDetails;

  constructor(type: ErrorType, message: string, code: string, details?: ErrorDetails) {
    super(message);
    this.type = type;
    this.code = code;
    this.details = details;
    this.name = 'AppError';
  }
}

/**
 * 错误处理器
 */
export class ErrorHandler {
  private static instance: ErrorHandler;
  private logger: Logger;

  constructor() {
    this.logger = Logger.getInstance();
  }

  static getInstance(): ErrorHandler {
    if (!ErrorHandler.instance) {
      ErrorHandler.instance = new ErrorHandler();
    }
    return ErrorHandler.instance;
  }

  /**
   * 处理错误
   * @param error 错误对象
   * @param context 错误上下文
   * @returns 用户友好的错误信息
   */
  handleError(error: Error, context?: string): string {
    const tag = context || 'ErrorHandler';
    
    if (error instanceof AppError) {
      this.logger.error(tag, `应用错误: ${error.message}`, error as Error);
      return this.getUserFriendlyMessage(error);
    } else {
      this.logger.error(tag, `未知错误: ${error.message}`, error as Error);
      return '操作失败，请稍后重试';
    }
  }

  /**
   * 创建网络错误
   */
  createNetworkError(message: string, code: string = 'NETWORK_001'): AppError {
    return new AppError(ErrorType.NETWORK_ERROR, message, code);
  }

  /**
   * 创建文件错误
   */
  createFileError(message: string, code: string = 'FILE_001'): AppError {
    return new AppError(ErrorType.FILE_ERROR, message, code);
  }

  /**
   * 创建模型错误
   */
  createModelError(message: string, code: string = 'MODEL_001'): AppError {
    return new AppError(ErrorType.MODEL_ERROR, message, code);
  }

  /**
   * 创建图像处理错误
   */
  createImageProcessingError(message: string, code: string = 'IMAGE_001'): AppError {
    return new AppError(ErrorType.IMAGE_PROCESSING_ERROR, message, code);
  }

  /**
   * 创建权限错误
   */
  createPermissionError(message: string, code: string = 'PERMISSION_001'): AppError {
    return new AppError(ErrorType.PERMISSION_ERROR, message, code);
  }

  /**
   * 创建验证错误
   */
  createValidationError(message: string, code: string = 'VALIDATION_001'): AppError {
    return new AppError(ErrorType.VALIDATION_ERROR, message, code);
  }

  /**
   * 获取用户友好的错误信息
   */
  private getUserFriendlyMessage(error: AppError): string {
    switch (error.type) {
      case ErrorType.NETWORK_ERROR:
        return '网络连接失败，请检查网络设置';
      case ErrorType.FILE_ERROR:
        return '文件操作失败，请检查文件权限';
      case ErrorType.MODEL_ERROR:
        return 'AI模型加载失败，请重试';
      case ErrorType.IMAGE_PROCESSING_ERROR:
        return '图像处理失败，请选择其他图片';
      case ErrorType.PERMISSION_ERROR:
        return '缺少必要权限，请在设置中开启';
      case ErrorType.VALIDATION_ERROR:
        return '输入参数验证失败，请检查输入';
      default:
        return '操作失败，请稍后重试';
    }
  }
}
