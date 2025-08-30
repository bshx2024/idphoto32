import { AppTheme } from '../common/styles/AppTheme';

/**
 * Toast类型枚举
 */
export enum ToastType {
  SUCCESS = 'success',
  ERROR = 'error',
  WARNING = 'warning',
  INFO = 'info'
}

/**
 * Toast配置接口
 */
export interface ToastConfig {
  message: string;
  type: ToastType;
  duration?: number;
  showIcon?: boolean;
  position?: 'top' | 'center' | 'bottom';
}

/**
 * Toast组件
 */
@Component
export struct Toast {
  @State private isVisible: boolean = false;
  @State private message: string = '';
  @State private type: ToastType = ToastType.INFO;
  @State private showIcon: boolean = true;
  @State private toastPosition: 'top' | 'center' | 'bottom' = 'center';
  
  private hideTimer: number = -1;
  private animationDuration: number = 300;

  build() {
    if (this.isVisible) {
      Stack() {
        // 背景遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.1)')
        
        // Toast内容
        Row() {
          // 图标
          if (this.showIcon) {
            this.buildIcon()
          }
          
          // 消息文本
          Text(this.message)
            .fontSize(AppTheme.typography.body2.fontSize)
            .fontColor(AppTheme.colors.onSurface)
            .fontWeight(AppTheme.typography.body2.fontWeight)
            .maxLines(3)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .padding({
          top: 16,
          bottom: 16,
          left: 20,
          right: 20
        })
        .backgroundColor(this.getBackgroundColor())
        .borderRadius(AppTheme.borderRadius.lg)
        .shadow({
          radius: 8,
          color: AppTheme.colors.shadowDark,
          offsetX: 0,
          offsetY: 4
        })
        .margin({
          left: 24,
          right: 24
        })
        .constraintSize({
          maxWidth: 320,
          minHeight: 48
        })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
      .transition({
        type: TransitionType.All,
        opacity: this.isVisible ? 1 : 0,
        scale: { x: this.isVisible ? 1 : 0.8, y: this.isVisible ? 1 : 0.8 } as ScaleOptions,
        translate: { y: this.getTranslateY() } as TranslateOptions
      })
      .animation({
        duration: this.animationDuration,
        curve: Curve.EaseInOut
      })
    }
  }

  @Builder
  buildIcon() {
    Stack() {
      Circle()
        .width(20)
        .height(20)
        .fill(this.getIconColor())
      
      Text(this.getIconText())
        .fontSize(12)
        .fontColor(AppTheme.colors.onPrimary)
        .fontWeight(FontWeight.Bold)
    }
    .width(20)
    .height(20)
  }

  // 显示Toast
  show(config: ToastConfig): void {
    this.message = config.message;
    this.type = config.type;
    this.showIcon = config.showIcon ?? true;
    this.toastPosition = config.position ?? 'center';
    
    // 清除之前的定时器
    if (this.hideTimer !== -1) {
      clearTimeout(this.hideTimer);
    }
    
    // 显示Toast
    this.isVisible = true;
    
    // 设置自动隐藏
    const duration = config.duration ?? 3000;
    this.hideTimer = setTimeout(() => {
      this.hide();
    }, duration);
  }

  // 隐藏Toast
  hide(): void {
    this.isVisible = false;
    if (this.hideTimer !== -1) {
      clearTimeout(this.hideTimer);
      this.hideTimer = -1;
    }
  }

  // 获取背景颜色
  private getBackgroundColor(): string {
    switch (this.type) {
      case ToastType.SUCCESS:
        return AppTheme.colors.success;
      case ToastType.ERROR:
        return AppTheme.colors.error;
      case ToastType.WARNING:
        return AppTheme.colors.warning;
      case ToastType.INFO:
      default:
        return AppTheme.colors.surface;
    }
  }

  // 获取图标颜色
  private getIconColor(): string {
    switch (this.type) {
      case ToastType.SUCCESS:
        return AppTheme.colors.onPrimary;
      case ToastType.ERROR:
        return AppTheme.colors.onError;
      case ToastType.WARNING:
        return AppTheme.colors.onPrimary;
      case ToastType.INFO:
      default:
        return AppTheme.colors.primary;
    }
  }

  // 获取图标文本
  private getIconText(): string {
    switch (this.type) {
      case ToastType.SUCCESS:
        return '✓';
      case ToastType.ERROR:
        return '✕';
      case ToastType.WARNING:
        return '!';
      case ToastType.INFO:
      default:
        return 'i';
    }
  }

  // 获取垂直对齐方式
  private getVerticalAlign(): VerticalAlign {
    switch (this.toastPosition) {
      case 'top':
        return VerticalAlign.Top;
      case 'bottom':
        return VerticalAlign.Bottom;
      case 'center':
      default:
        return VerticalAlign.Center;
    }
  }

  // 获取水平对齐方式
  private getHorizontalAlign(): HorizontalAlign {
    return HorizontalAlign.Center;
  }

  // 获取平移距离
  private getTranslateY(): number {
    if (!this.isVisible) {
      switch (this.toastPosition) {
        case 'top':
          return -50;
        case 'bottom':
          return 50;
        case 'center':
        default:
          return 0;
      }
    }
    return 0;
  }
}

/**
 * Toast管理器
 */
export class ToastManager {
  private static instance: ToastManager;
  private toastRef: Toast | null = null;

  static getInstance(): ToastManager {
    if (!ToastManager.instance) {
      ToastManager.instance = new ToastManager();
    }
    return ToastManager.instance;
  }

  // 设置Toast组件引用
  setToastRef(toast: Toast): void {
    this.toastRef = toast;
  }

  // 显示成功提示
  success(message: string, duration?: number): void {
    this.show({
      message,
      type: ToastType.SUCCESS,
      duration
    });
  }

  // 显示错误提示
  error(message: string, duration?: number): void {
    this.show({
      message,
      type: ToastType.ERROR,
      duration
    });
  }

  // 显示警告提示
  warning(message: string, duration?: number): void {
    this.show({
      message,
      type: ToastType.WARNING,
      duration
    });
  }

  // 显示信息提示
  info(message: string, duration?: number): void {
    this.show({
      message,
      type: ToastType.INFO,
      duration
    });
  }

  // 显示Toast
  show(config: ToastConfig): void {
    if (this.toastRef) {
      this.toastRef.show(config);
    }
  }

  // 隐藏Toast
  hide(): void {
    if (this.toastRef) {
      this.toastRef.hide();
    }
  }
}

// 导出全局Toast管理器实例
export const toastManager = ToastManager.getInstance();
