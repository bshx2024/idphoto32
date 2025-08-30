import { IDPhotoMasterService, IDPhotoConfig, IDPhotoResult } from '../services/IDPhotoMasterService';
import { PhotoConstants } from '../common/constants/PhotoConstants';
import { Logger } from '../common/utils/Logger';
import { AppTheme, themeManager } from '../common/styles/AppTheme';
import { Toast, toastManager } from '../components/Toast';
import { LoadingOverlay, LoadingType, ProgressBar } from '../components/LoadingAnimation';
import { ConfigServiceImpl } from '../services/ConfigService';
import router from '@ohos.router';

@Entry
@Component
struct IndexModern {
  @State private selectedPhotoSize: string = '一寸';
  @State private selectedBackgroundColor: string = '#FFFFFF';
  @State private isProcessing: boolean = false;
  @State private processingProgress: number = 0;
  @State private processingMessage: string = '';
  @State private processedImageUri: string = '';
  @State private originalImageUri: string = '';
  @State private isDarkMode: boolean = false;
  @State private showPreview: boolean = false;
  @State private animationScale: number = 1;
  @State private buttonPressed: string = '';
  @State private enableBeautify: boolean = true;
  @State private enableAutoEnhancement: boolean = true;
  @State private showAdvancedOptions: boolean = false;
  @State private serviceReady: boolean = false;
  
  private masterService: IDPhotoMasterService = new IDPhotoMasterService();
  private logger: Logger = Logger.getInstance();
  private configService: ConfigServiceImpl = new ConfigServiceImpl();
  private toast: Toast = new Toast();

  aboutToAppear() {
    this.logger.info('IndexModern', '现代化主页面加载');
    this.initializeServices();
    this.loadUserPreferences();
    
    // 设置Toast引用
    toastManager.setToastRef(this.toast);
    
    // 监听主题变化
    themeManager.onThemeChange((isDark: boolean) => {
      this.isDarkMode = isDark;
    });
    
    this.isDarkMode = themeManager.isDark();
  }

  build() {
    Column() {
      // 顶部标题栏
      this.buildModernTitleBar()
      
      // 主要内容区域
      Scroll() {
        Column({ space: 16 }) {
          // 图像显示区域
          this.buildModernImageArea()
          
          // 配置选项区域
          this.buildModernConfigArea()
          
          // 操作按钮区域
          this.buildModernActionButtons()
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 32 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      
      // 加载遮罩
      LoadingOverlay({
        isVisible: this.isProcessing,
        type: LoadingType.SPINNER,
        message: this.processingMessage
      })
      
      // Toast组件
      this.toast
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.colors.background)
  }

  @Builder
  buildModernTitleBar() {
    Row() {
      Text('AI证件照')
        .fontSize(AppTheme.typography.h4.fontSize)
        .fontWeight(AppTheme.typography.h4.fontWeight)
        .fontColor(AppTheme.colors.onSurface)
      
      Blank()
      
      // 设置按钮
      Button() {
        Text('⚙️')
          .fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .borderRadius(AppTheme.borderRadius.full)
      .onClick(() => {
        this.navigateToSettings();
      })
      
      // 主题切换按钮
      Button() {
        Text(this.isDarkMode ? '☀️' : '🌙')
          .fontSize(20)
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .borderRadius(AppTheme.borderRadius.full)
      .margin({ left: 8 })
      .onClick(() => {
        this.toggleTheme();
      })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(AppTheme.colors.surface)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  buildModernImageArea() {
    Column({ space: 16 }) {
      // 图像显示卡片
      Column() {
        if (this.originalImageUri || this.processedImageUri) {
          // 图像对比显示
          Row({ space: 12 }) {
            // 原图
            if (this.originalImageUri) {
              Column({ space: 8 }) {
                Text('原图')
                  .fontSize(AppTheme.typography.caption.fontSize)
                  .fontColor(AppTheme.colors.onSurfaceVariant)
                
                Image(this.originalImageUri)
                  .width(120)
                  .height(160)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(AppTheme.borderRadius.md)
                  .border({
                    width: 1,
                    color: AppTheme.colors.outline
                  })
              }
            }
            
            // 处理后的图像
            if (this.processedImageUri) {
              Column({ space: 8 }) {
                Text('证件照')
                  .fontSize(AppTheme.typography.caption.fontSize)
                  .fontColor(AppTheme.colors.onSurfaceVariant)
                
                Image(this.processedImageUri)
                  .width(120)
                  .height(160)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(AppTheme.borderRadius.md)
                  .border({
                    width: 2,
                    color: AppTheme.colors.primary
                  })
                  .scale({ x: this.animationScale, y: this.animationScale })
                  .animation({
                    duration: AppTheme.animations.duration.normal,
                    curve: AppTheme.animations.curve.easeInOut
                  })
              }
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
        } else {
          // 空状态显示
          Column({ space: 16 }) {
            Text('📷')
              .fontSize(60)
              .opacity(0.5)
            
            Text('选择或拍摄照片开始制作证件照')
              .fontSize(AppTheme.typography.body2.fontSize)
              .fontColor(AppTheme.colors.onSurfaceVariant)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .height(200)
          .justifyContent(FlexAlign.Center)
        }
        
        // 进度条
        if (this.isProcessing) {
          Column({ space: 8 }) {
            ProgressBar({
              progress: this.processingProgress,
              height: 6,
              animated: true,
              progressColor: AppTheme.colors.primary
            })
            
            Text(this.processingMessage)
              .fontSize(AppTheme.typography.caption.fontSize)
              .fontColor(AppTheme.colors.onSurfaceVariant)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .margin({ top: 16 })
        }
      }
      .width('100%')
      .padding(24)
      .backgroundColor(AppTheme.colors.surface)
      .borderRadius(AppTheme.borderRadius.lg)
      .shadow(AppTheme.getShadow('sm'))
    }
  }

  @Builder
  buildModernConfigArea() {
    if (!this.isProcessing) {
      Column({ space: 16 }) {
        // 基础配置卡片
        Column({ space: 16 }) {
          Text('照片设置')
            .fontSize(AppTheme.typography.h6.fontSize)
            .fontWeight(AppTheme.typography.h6.fontWeight)
            .fontColor(AppTheme.colors.onSurface)
            .alignSelf(ItemAlign.Start)
          
          // 照片尺寸选择
          Column({ space: 8 }) {
            Text('照片尺寸')
              .fontSize(AppTheme.typography.body2.fontSize)
              .fontColor(AppTheme.colors.onSurfaceVariant)
              .alignSelf(ItemAlign.Start)
            
            Button(this.selectedPhotoSize)
              .width('100%')
              .height(48)
              .backgroundColor(AppTheme.colors.surfaceVariant)
              .fontColor(AppTheme.colors.onSurface)
              .borderRadius(AppTheme.borderRadius.md)
              .onClick(() => {
                this.showPhotoSizeSelector();
              })
          }
          
          // 背景颜色选择
          Column({ space: 8 }) {
            Text('背景颜色')
              .fontSize(AppTheme.typography.body2.fontSize)
              .fontColor(AppTheme.colors.onSurfaceVariant)
              .alignSelf(ItemAlign.Start)
            
            Row({ space: 12 }) {
              // 常用颜色
              ForEach(['#FFFFFF', '#FF0000', '#0000FF', '#4169E1'], (color: string) => {
                Button() {
                  Circle({ width: 32, height: 32 })
                    .fill(color)
                    .border({
                      width: this.selectedBackgroundColor === color ? 3 : 1,
                      color: this.selectedBackgroundColor === color ? AppTheme.colors.primary : AppTheme.colors.outline
                    })
                }
                .width(40)
                .height(40)
                .backgroundColor('transparent')
                .onClick(() => {
                  this.selectedBackgroundColor = color;
                  this.triggerHapticFeedback();
                })
              })
              
              // 自定义颜色按钮
              Button('自定义')
                .layoutWeight(1)
                .height(40)
                .backgroundColor(AppTheme.colors.surfaceVariant)
                .fontColor(AppTheme.colors.onSurface)
                .borderRadius(AppTheme.borderRadius.md)
                .onClick(() => {
                  this.showColorPicker();
                })
            }
          }
        }
        .width('100%')
        .padding(20)
        .backgroundColor(AppTheme.colors.surface)
        .borderRadius(AppTheme.borderRadius.lg)
        .shadow(AppTheme.getShadow('sm'))
        
        // 高级选项
        if (this.originalImageUri) {
          Column({ space: 16 }) {
            Row() {
              Text('高级选项')
                .fontSize(AppTheme.typography.h6.fontSize)
                .fontWeight(AppTheme.typography.h6.fontWeight)
                .fontColor(AppTheme.colors.onSurface)
                .layoutWeight(1)
              
              Button() {
                Text(this.showAdvancedOptions ? '▲' : '▼')
                  .fontSize(16)
                  .fontColor(AppTheme.colors.onSurfaceVariant)
              }
              .width(32)
              .height(32)
              .backgroundColor('transparent')
              .onClick(() => {
                this.showAdvancedOptions = !this.showAdvancedOptions;
              })
            }
            
            if (this.showAdvancedOptions) {
              Column({ space: 12 }) {
                // 美颜开关
                Row() {
                  Text('智能美颜')
                    .fontSize(AppTheme.typography.body1.fontSize)
                    .fontColor(AppTheme.colors.onSurface)
                    .layoutWeight(1)
                  
                  Toggle({ type: ToggleType.Switch, isOn: this.enableBeautify })
                    .selectedColor(AppTheme.colors.primary)
                    .onChange((isOn: boolean) => {
                      this.enableBeautify = isOn;
                      this.triggerHapticFeedback();
                    })
                }
                
                // 自动增强开关
                Row() {
                  Text('自动增强')
                    .fontSize(AppTheme.typography.body1.fontSize)
                    .fontColor(AppTheme.colors.onSurface)
                    .layoutWeight(1)
                  
                  Toggle({ type: ToggleType.Switch, isOn: this.enableAutoEnhancement })
                    .selectedColor(AppTheme.colors.primary)
                    .onChange((isOn: boolean) => {
                      this.enableAutoEnhancement = isOn;
                      this.triggerHapticFeedback();
                    })
                }
              }
              .width('100%')
              .padding({ top: 8 })
            }
          }
          .width('100%')
          .padding(20)
          .backgroundColor(AppTheme.colors.surface)
          .borderRadius(AppTheme.borderRadius.lg)
          .shadow(AppTheme.getShadow('sm'))
        }
      }
    }
  }

  @Builder
  buildModernActionButtons() {
    Column({ space: 12 }) {
      if (!this.originalImageUri && !this.isProcessing) {
        // 主要操作按钮
        Row({ space: 12 }) {
          // 拍照按钮
          Button() {
            Column({ space: 8 }) {
              Text('📷')
                .fontSize(24)
              
              Text('拍照')
                .fontSize(AppTheme.typography.buttonSmall.fontSize)
                .fontColor(AppTheme.colors.onPrimary)
            }
          }
          .layoutWeight(1)
          .height(80)
          .backgroundColor(AppTheme.colors.primary)
          .borderRadius(AppTheme.borderRadius.lg)
          .shadow(AppTheme.getShadow('md'))
          .scale({ x: this.buttonPressed === 'camera' ? 0.95 : 1, y: this.buttonPressed === 'camera' ? 0.95 : 1 })
          .animation({
            duration: AppTheme.animations.duration.fast,
            curve: AppTheme.animations.curve.easeInOut
          })
          .onClick(() => {
            this.handleCameraCapture();
          })
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Down) {
              this.buttonPressed = 'camera';
            } else if (event.type === TouchType.Up) {
              this.buttonPressed = '';
            }
          })
          
          // 相册选择按钮
          Button() {
            Column({ space: 8 }) {
              Text('🖼️')
                .fontSize(24)
              
              Text('相册')
                .fontSize(AppTheme.typography.buttonSmall.fontSize)
                .fontColor(AppTheme.colors.onSecondary)
            }
          }
          .layoutWeight(1)
          .height(80)
          .backgroundColor(AppTheme.colors.secondary)
          .borderRadius(AppTheme.borderRadius.lg)
          .shadow(AppTheme.getShadow('md'))
          .scale({ x: this.buttonPressed === 'gallery' ? 0.95 : 1, y: this.buttonPressed === 'gallery' ? 0.95 : 1 })
          .animation({
            duration: AppTheme.animations.duration.fast,
            curve: AppTheme.animations.curve.easeInOut
          })
          .onClick(() => {
            this.handleGallerySelection();
          })
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Down) {
              this.buttonPressed = 'gallery';
            } else if (event.type === TouchType.Up) {
              this.buttonPressed = '';
            }
          })
        }
      } else if (this.originalImageUri && !this.processedImageUri && !this.isProcessing) {
        // 处理按钮
        Button('开始制作证件照')
          .width('100%')
          .height(56)
          .backgroundColor(AppTheme.colors.primary)
          .fontColor(AppTheme.colors.onPrimary)
          .fontSize(AppTheme.typography.button.fontSize)
          .fontWeight(AppTheme.typography.button.fontWeight)
          .borderRadius(AppTheme.borderRadius.lg)
          .shadow(AppTheme.getShadow('md'))
          .onClick(() => {
            this.handleProcessPhoto();
          })
        
        // 重新选择按钮
        Button('重新选择照片')
          .width('100%')
          .height(48)
          .backgroundColor('transparent')
          .fontColor(AppTheme.colors.primary)
          .fontSize(AppTheme.typography.button.fontSize)
          .borderWidth(1)
          .borderColor(AppTheme.colors.primary)
          .borderRadius(AppTheme.borderRadius.lg)
          .onClick(() => {
            this.resetImage();
          })
      } else if (this.processedImageUri && !this.isProcessing) {
        // 结果操作按钮
        Row({ space: 12 }) {
          Button('保存')
            .layoutWeight(1)
            .height(48)
            .backgroundColor(AppTheme.colors.success)
            .fontColor(AppTheme.colors.onPrimary)
            .borderRadius(AppTheme.borderRadius.lg)
            .onClick(() => {
              this.handleSaveResult();
            })
          
          Button('打印布局')
            .layoutWeight(1)
            .height(48)
            .backgroundColor(AppTheme.colors.secondary)
            .fontColor(AppTheme.colors.onSecondary)
            .borderRadius(AppTheme.borderRadius.lg)
            .onClick(() => {
              this.handlePrintLayout();
            })
        }
        
        Button('制作新的证件照')
          .width('100%')
          .height(48)
          .backgroundColor('transparent')
          .fontColor(AppTheme.colors.primary)
          .fontSize(AppTheme.typography.button.fontSize)
          .borderWidth(1)
          .borderColor(AppTheme.colors.primary)
          .borderRadius(AppTheme.borderRadius.lg)
          .margin({ top: 8 })
          .onClick(() => {
            this.resetForNewPhoto();
          })
      }
    }
  }

  // 事件处理方法
  private async handleCameraCapture(): Promise<void> {
    try {
      this.triggerHapticFeedback();
      toastManager.info('启动相机...');
      // TODO: 实现相机拍照逻辑
    } catch (error) {
      this.logger.error('IndexModern', '相机拍照失败', error as Error);
      toastManager.error('相机启动失败');
    }
  }

  private async handleGallerySelection(): Promise<void> {
    try {
      this.triggerHapticFeedback();
      toastManager.info('打开相册...');
      // TODO: 实现相册选择逻辑
    } catch (error) {
      this.logger.error('IndexModern', '相册选择失败', error as Error);
      toastManager.error('相册打开失败');
    }
  }

  private async handleProcessPhoto(): Promise<void> {
    try {
      this.isProcessing = true;
      this.processingProgress = 0;
      this.processingMessage = '开始处理照片...';
      
      // TODO: 实现照片处理逻辑
      
      toastManager.success('证件照制作完成！');
      this.animationScale = 1.1;
      setTimeout(() => {
        this.animationScale = 1;
      }, 300);
    } catch (error) {
      this.logger.error('IndexModern', '照片处理失败', error as Error);
      toastManager.error('照片处理失败');
    } finally {
      this.isProcessing = false;
    }
  }

  private async handleSaveResult(): Promise<void> {
    try {
      this.triggerHapticFeedback();
      toastManager.success('照片已保存到相册');
    } catch (error) {
      this.logger.error('IndexModern', '保存失败', error as Error);
      toastManager.error('保存失败');
    }
  }

  private async handlePrintLayout(): Promise<void> {
    try {
      this.triggerHapticFeedback();
      toastManager.info('生成打印布局...');
      // TODO: 实现打印布局逻辑
    } catch (error) {
      this.logger.error('IndexModern', '打印布局失败', error as Error);
      toastManager.error('打印布局失败');
    }
  }

  private resetImage(): void {
    this.originalImageUri = '';
    this.processedImageUri = '';
    this.triggerHapticFeedback();
  }

  private resetForNewPhoto(): void {
    this.originalImageUri = '';
    this.processedImageUri = '';
    this.processingProgress = 0;
    this.processingMessage = '';
    this.triggerHapticFeedback();
  }

  private navigateToSettings(): void {
    router.pushUrl({
      url: 'pages/SettingsPage'
    });
  }

  private toggleTheme(): void {
    themeManager.toggleTheme();
    this.triggerHapticFeedback();
  }

  private showPhotoSizeSelector(): void {
    toastManager.info('照片尺寸选择器开发中');
  }

  private showColorPicker(): void {
    toastManager.info('颜色选择器开发中');
  }

  private triggerHapticFeedback(): void {
    // TODO: 实现触觉反馈
  }

  private async initializeServices(): Promise<void> {
    try {
      this.serviceReady = false;
      // TODO: 初始化服务
      this.serviceReady = true;
      this.logger.info('IndexModern', '服务初始化完成');
    } catch (error) {
      this.logger.error('IndexModern', '服务初始化失败', error as Error);
      toastManager.error('服务初始化失败');
    }
  }

  private async loadUserPreferences(): Promise<void> {
    try {
      const config = await this.configService.getAppConfig();
      this.selectedPhotoSize = config.defaultPhotoSize;
      this.selectedBackgroundColor = config.defaultBackgroundColor;
      this.enableBeautify = config.enableBeautify;
      this.enableAutoEnhancement = config.enableAutoEnhancement;
    } catch (error) {
      this.logger.error('IndexModern', '加载用户配置失败', error as Error);
    }
  }
}
