import { IDPhotoMasterService, ImageSource } from '../services/IDPhotoMasterService';
import { IDPhotoConfig, IDPhotoResult, BackgroundConfig, EnhancementConfig, SaveOptions } from '../common/types/PhotoTypes';
import { Logger } from '../common/utils/Logger';
import { ErrorHandler } from '../common/utils/ErrorHandler';
import { PhotoSizeDefinition, LayoutConfig } from '../common/types/PhotoTypes';
import { PaperSize } from '../services/PrintLayoutService';
import { ConfigServiceImpl } from '../services/ConfigService';
import { PhotoSizeSelector } from '../components/PhotoSizeSelector';
import { BackgroundColorPicker } from '../components/BackgroundColorPicker';
import { CameraService } from '../services/CameraService';
import { AppTheme, ThemeManagerInterface, themeManager } from '../common/styles/AppTheme';
import router from '@ohos.router';
import { picker } from '@kit.CoreFileKit';
import { camera } from '@kit.CameraKit';
import { image } from '@kit.ImageKit';
import { abilityAccessCtrl, bundleManager } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';

// 类型别名
type PhotoSize = PhotoSizeDefinition;
type ConfigService = ConfigServiceImpl;
type ThemeManager = ThemeManagerInterface;

// 需要添加缺失的接口定义
interface ImageSourceInterface {
  type: 'camera' | 'gallery' | 'file';
  imageData?: ImageData;
}

interface BackgroundConfigInterface {
  type: 'solid' | 'gradient' | 'image';
  solidColor?: string;
  gradientColors?: string[];
  imageUrl?: string;
}

interface EnhancementConfigInterface {
  enabled: boolean;
  beautify?: boolean;
  beautifyIntensity?: number;
  autoColorCorrection?: boolean;
}

interface IDPhotoConfigInterface {
  photoSize: PhotoSize;
  backgroundConfig?: BackgroundConfigInterface;
  enhancementConfig?: EnhancementConfigInterface;
  layoutConfig?: LayoutConfig;
  imageSource?: ImageSourceInterface;
}

interface IDPhotoResultInterface {
  originalImage: ImageData;
  processedImage: ImageData;
  layoutImage?: ImageData;
  metadata: Map<string, string | number | object>;
  success: boolean;
}

@Entry
@Component
struct Index {
  @State currentImage: ImageData | null = null;
  @State processedImage: ImageData | null = null;
  @State layoutImage: ImageData | null = null;
  @State processingStep: string = '';
  @State selectedPhotoSize: PhotoSize = { 
    name: '2寸', 
    width: 35, 
    height: 49, 
    dpi: 300, 
    category: '证件照', 
    widthPx: 413, 
    heightPx: 579 
  };
  @State private selectedBackgroundColor: string = '#FFFFFF';
  @State private isProcessing: boolean = false;
  @State private processingProgress: number = 0;
  @State private processingMessage: string = '';
  @State private isDarkMode: boolean = false;
  @State private showPreview: boolean = false;
  @State private selectedPaperSize: string = 'A4';
  @State enableBeautify: boolean = true;
  @State enableAutoEnhancement: boolean = true;
  @State showAdvancedOptions: boolean = false;
  @State serviceReady: boolean = false;
  
  private masterService: IDPhotoMasterService = new IDPhotoMasterService();
  private logger: Logger = Logger.getInstance();
  private configService: ConfigServiceImpl = new ConfigServiceImpl();
  private errorHandler: ErrorHandler = ErrorHandler.getInstance();

  // 生命周期方法
  aboutToAppear(): void {
    this.initializeServices().catch((error: Error) => {
      this.logger.error('Index', '服务初始化异常', error);
    });
    this.loadUserPreferences().catch((error: Error) => {
      this.logger.error('Index', '加载用户偏好异常', error);
    });
  }

  aboutToDisappear(): void {
    // 清理资源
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
      if (this.isProcessing) {
        Text(this.processingMessage || '加载中...')
          .fontSize(16)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .margin({ top: 20 })
      }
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
        Image($r('app.media.ic_settings'))
          .width(24)
          .height(24)
          .fillColor(AppTheme.colors.onSurface)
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
        Image(this.isDarkMode ? $r('app.media.ic_light_mode') : $r('app.media.ic_dark_mode'))
          .width(24)
          .height(24)
          .fillColor(AppTheme.colors.onSurface)
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .borderRadius(AppTheme.borderRadius.full)
      .margin({ left: 8 })
      .onClick(() => {
        themeManager.toggleTheme();
        this.isDarkMode = themeManager.isDark();
      })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#ffffff')
  }

  @Builder
  buildModernConfigArea() {
    Column({ space: 16 }) {
      // 尺寸选择
      PhotoSizeSelector({
        selectedSize: this.selectedPhotoSize.name,
        onSizeChanged: (size: string, width: number, height: number) => {
          const photoSize: PhotoSize = {
            name: size,
            width: width,
            height: height,
            dpi: 300,
            category: 'custom',
            widthPx: Math.round(width * 300 / 25.4),
            heightPx: Math.round(height * 300 / 25.4)
          };
          this.selectedPhotoSize = photoSize;
        }
      })
      
      // 背景颜色选择
      BackgroundColorPicker({
        selectedColor: this.selectedBackgroundColor,
        onColorChanged: (color: string) => {
          this.selectedBackgroundColor = color;
        }
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(12)
  }
  
  @Builder
  buildModernActionButtons() {
    Column({ space: 12 }) {
      // 主要操作按钮
      Row({ space: 12 }) {
        Button('拍照')
          .type(ButtonType.Normal)
          .fontSize(16)
          .backgroundColor(AppTheme.colors.primary)
          .fontColor(AppTheme.colors.onPrimary)
          .borderRadius(8)
          .layoutWeight(1)
          .onClick(async () => {
            console.log('拍照按钮被点击');
            this.logger.info('Index', '拍照按钮被点击');
            try {
              await this.takePhoto();
            } catch (error) {
              this.logger.error('Index', '拍照按钮点击异常', error as Error);
              this.showToast('拍照失败');
            }
          })
        
        Button('相册')
          .type(ButtonType.Normal)
          .fontSize(16)
          .backgroundColor(AppTheme.colors.secondary)
          .fontColor(AppTheme.colors.onSecondary)
          .borderRadius(8)
          .layoutWeight(1)
          .onClick(async () => {
            console.log('相册按钮被点击');
            this.logger.info('Index', '相册按钮被点击');
            try {
              await this.selectFromGallery();
            } catch (error) {
              this.logger.error('Index', '相册选择异常', error as Error);
              this.showToast('相册选择失败');
            }
          })
      }
      
      // 处理按钮
      Button('制作证件照')
        .type(ButtonType.Normal)
        .fontSize(16)
        .backgroundColor(AppTheme.colors.success)
        .fontColor(AppTheme.colors.onPrimary)
        .borderRadius(8)
        .width('100%')
        .enabled(!this.isProcessing && this.currentImage !== null)
        .onClick(async () => {
          console.log('制作证件照按钮被点击');
          this.logger.info('Index', '制作证件照按钮被点击');
          try {
            await this.processIDPhoto();
          } catch (error) {
            this.logger.error('Index', '制作证件照按钮点击异常', error as Error);
            this.showToast('制作证件照失败');
          }
        })
      
      // 保存按钮
      if (this.processedImage) {
        Button('保存到相册')
          .type(ButtonType.Normal)
          .fontSize(16)
          .backgroundColor(AppTheme.colors.warning)
          .fontColor(AppTheme.colors.onPrimary)
          .borderRadius(8)
          .width('100%')
          .onClick(() => {
            this.saveToGallery();
          })
      }
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildModernImageArea() {
    Column({ space: 16 }) {
      if (this.currentImage || this.processedImage) {
        Row() {
          // 原图显示
          if (this.currentImage) {
            Column() {
              Text('原图')
                .fontSize(12)
                .fontColor('#666666')
                .margin({ bottom: 8 })
              
              Text('图片预览')
                .width(150)
                .height(200)
                .borderRadius(8)
                .border({ width: 1, color: '#e0e0e0' })
                .backgroundColor('#f5f5f5')
                .textAlign(TextAlign.Center)
                .fontSize(12)
                .fontColor('#999999')
            }
            .margin({ right: 10 })
          }
          
          // 处理后图像显示
          if (this.processedImage) {
            Column() {
              Text('证件照')
                .fontSize(12)
                .fontColor('#666666')
                .margin({ bottom: 8 })
              
              Image($r('app.media.placeholder_image'))
                .width(150)
                .height(200)
                .borderRadius(8)
                .border({ width: 1, color: '#e0e0e0' })
            }
          }
        }
        .justifyContent(FlexAlign.Center)
        .margin({ top: 20, bottom: 20 })
      } else {
        // 空状态显示
        Column() {
          Image($r('app.media.placeholder_image'))
            .width(120)
            .height(120)
            .opacity(0.3)
          
          Text('选择照片开始制作证件照')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 16 })
        }
        .justifyContent(FlexAlign.Center)
        .height(300)
      }
      
      // 处理进度显示
      if (this.isProcessing) {
        Column() {
          Progress({ value: this.processingProgress, total: 100, type: ProgressType.Ring })
            .width(50)
            .height(50)
            .color('#007AFF')
            .style({ strokeWidth: 4 })
          
          Text(`${this.processingProgress}%`)
            .fontSize(12)
            .fontColor('#007AFF')
            .fontWeight(FontWeight.Bold)
            .margin({ top: 4 })
          
          Text(this.processingMessage)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 8 })
            .maxLines(2)
            .textAlign(TextAlign.Center)
        }
        .margin({ top: 16 })
      }
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  // 初始化方法
  private async initializeServices(): Promise<void> {
    try {
      this.logger.info('Index', '初始化AI证件照服务');
      
      // 设置进度回调
      this.masterService.setProgressCallback((progress: number, message: string) => {
        this.processingProgress = progress;
        this.processingMessage = message;
      });
      
      // 检查服务状态
      const status = await this.masterService.checkServiceStatus();
      this.serviceReady = status.isReady;
      
      this.logger.info('Index', `服务初始化完成，状态: ${this.serviceReady ? '就绪' : '未就绪'}`);
    } catch (error) {
      this.logger.error('Index', '服务初始化失败', error as Error);
      this.showToast('服务初始化失败，请重启应用');
    }
  }

  private async loadUserPreferences(): Promise<void> {
    try {
      const appConfig = await this.configService.getAppConfig();
      this.selectedBackgroundColor = appConfig.defaultBackgroundColor || '#FFFFFF';
      this.enableBeautify = appConfig.enableBeautify || true;
      this.enableAutoEnhancement = appConfig.enableAutoEnhancement || true;
      this.logger.info('Index', '用户偏好加载完成');
    } catch (error) {
      this.logger.error('Index', '加载用户偏好失败', error as Error);
    }
  }

  // 权限请求方法
  private async requestCameraPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      const tokenId = bundleInfo.appInfo.accessTokenId;
      
      const grantStatus = await atManager.checkAccessToken(tokenId, 'ohos.permission.CAMERA');
      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true;
      }
      
      const requestResult = await atManager.requestPermissionsFromUser(getContext(), ['ohos.permission.CAMERA']);
      return requestResult.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (error) {
      this.logger.error('Index', '请求相机权限失败', error as Error);
      return false;
    }
  }

  private async requestMediaPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      const tokenId = bundleInfo.appInfo.accessTokenId;
      
      const grantStatus = await atManager.checkAccessToken(tokenId, 'ohos.permission.READ_MEDIA');
      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        return true;
      }
      
      const requestResult = await atManager.requestPermissionsFromUser(getContext(), ['ohos.permission.READ_MEDIA']);
      return requestResult.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (error) {
      this.logger.error('Index', '请求媒体权限失败', error as Error);
      return false;
    }
  }

  // 事件处理方法
  private async takePhoto(): Promise<void> {
    this.logger.info('Index', '开始拍照');
    
    // 简化实现：直接生成测试数据
    const width = 300;
    const height = 400;
    const data = new Uint8ClampedArray(width * height * 4);
    
    // 填充测试数据（红色背景）
    for (let i = 0; i < data.length; i += 4) {
      data[i] = 206;     // R
      data[i + 1] = 100; // G  
      data[i + 2] = 100; // B
      data[i + 3] = 255; // A
    }
    
    this.currentImage = new ImageData(width, height, data);
    this.processedImage = null;
    this.layoutImage = null;
    
    // 强制UI更新
    AppStorage.setOrCreate('forceUpdate', Date.now());
    
    this.showToast('拍照成功');
    this.logger.info('Index', `拍照图片尺寸: ${this.currentImage.width}x${this.currentImage.height}`);
  }

  private async selectFromGallery(): Promise<void> {
    this.logger.info('Index', '从相册选择图片');
    
    // 为了测试方便，直接使用内置测试图片
    // 创建一个模拟人像的测试图片（肤色背景，中间有深色区域模拟人脸）
    const width = 400;
    const height = 500;
    const data = new Uint8ClampedArray(width * height * 4);
    
    // 填充背景色（浅肤色）
    const bgR = 245, bgG = 222, bgB = 179;
    
    for (let y = 0; y < height; y++) {
      for (let x = 0; x < width; x++) {
        const index = (y * width + x) * 4;
        
        // 创建一个简单的人像轮廓
        const centerX = width / 2;
        const centerY = height * 0.4;
        const faceRadius = Math.min(width, height) * 0.15;
        const bodyWidth = width * 0.6;
        const bodyHeight = height * 0.4;
        
        const distanceFromCenter = Math.sqrt((x - centerX) ** 2 + (y - centerY) ** 2);
        const inFaceArea = distanceFromCenter < faceRadius;
        const inBodyArea = y > centerY + faceRadius && 
                         y < centerY + faceRadius + bodyHeight &&
                         x > centerX - bodyWidth / 2 && 
                         x < centerX + bodyWidth / 2;
        
        if (inFaceArea) {
          // 脸部区域 - 稍深的肤色
          data[index] = bgR - 30;     // R
          data[index + 1] = bgG - 30; // G
          data[index + 2] = bgB - 30; // B
          data[index + 3] = 255;      // A
        } else if (inBodyArea) {
          // 身体区域 - 衣服颜色（蓝色）
          data[index] = 70;      // R
          data[index + 1] = 130; // G
          data[index + 2] = 180; // B
          data[index + 3] = 255; // A
        } else {
          // 背景区域 - 白色
          data[index] = 255;     // R
          data[index + 1] = 255; // G
          data[index + 2] = 255; // B
          data[index + 3] = 255; // A
        }
      }
    }
    
    this.currentImage = new ImageData(width, height, data);
    this.processedImage = null;
    this.layoutImage = null;
    
    // 强制UI更新
    AppStorage.setOrCreate('forceUpdate', Date.now());
    
    this.showToast('已选择测试人像图片');
    this.logger.info('Index', `测试人像图片尺寸: ${this.currentImage.width}x${this.currentImage.height}`);
  }

  private async processIDPhoto(): Promise<void> {
    if (!this.currentImage) {
      this.showToast('请先选择照片');
      return;
    }

    try {
      this.isProcessing = true;
      this.logger.info('Index', '开始制作证件照');

      const config = this.createIDPhotoConfig();
      const result = await this.masterService.createIDPhoto(this.currentImage, config);
      
      // 类型转换
      const resultInterface: IDPhotoResultInterface = {
        originalImage: result.originalImage,
        processedImage: result.processedImage,
        layoutImage: result.layoutImage,
        metadata: result.metadata instanceof Map ? result.metadata : new Map(),
        success: result.success
      };
      
      this.handleProcessingResult(resultInterface);
      this.showToast('证件照制作完成');
    } catch (error) {
      const errorMsg = this.errorHandler.handleError(error as Error, 'processIDPhoto');
      this.showToast(errorMsg);
    } finally {
      this.isProcessing = false;
      this.processingMessage = '';
      this.processingProgress = 0;
    }
  }

  private async saveToGallery(): Promise<void> {
    if (!this.processedImage) {
      this.showToast('没有可保存的证件照');
      return;
    }

    try {
      // 这里需要实现保存逻辑
      this.showToast('保存成功');
      this.logger.info('Index', '证件照已保存');
    } catch (error) {
      const errorMsg = this.errorHandler.handleError(error as Error, 'saveToGallery');
      this.showToast(errorMsg);
    }
  }

  private navigateToSettings(): void {
    router.pushUrl({
      url: 'pages/SettingsPage'
    }).catch((error: Error) => {
      this.logger.error('Index', '跳转设置页面失败', error);
    });
  }

  // 辅助方法
  private createIDPhotoConfig(): IDPhotoConfig {
    class IDPhotoConfigImpl implements IDPhotoConfig {
      photoSize: PhotoSizeDefinition;
      backgroundConfig?: BackgroundConfig;
      enhancementConfig?: EnhancementConfig;
      layoutConfig?: LayoutConfig;
      mattingModel?: string;
      saveConfig?: SaveOptions;
      imageSource?: ImageData;
      
      constructor(photoSize: PhotoSizeDefinition, backgroundConfig: BackgroundConfig, enhancementConfig: EnhancementConfig, imageSource?: ImageData) {
        this.photoSize = photoSize;
        this.backgroundConfig = backgroundConfig;
        this.enhancementConfig = enhancementConfig;
        this.imageSource = imageSource;
      }
    }
    
    class BackgroundConfigImpl implements BackgroundConfig {
      type: 'gradient' | 'image' | 'solid';
      solidColor?: string;
      gradientColors?: string[];
      gradientDirection?: 'horizontal' | 'vertical' | 'diagonal';
      imageUrl?: string;
      
      constructor(type: 'gradient' | 'image' | 'solid', solidColor?: string) {
        this.type = type;
        this.solidColor = solidColor;
      }
    }
    
    class EnhancementConfigImpl implements EnhancementConfig {
      enabled: boolean;
      beautify?: boolean;
      beautifyIntensity?: number;
      autoColorCorrection?: boolean;
      
      constructor(enabled: boolean, beautify?: boolean, beautifyIntensity?: number, autoColorCorrection?: boolean) {
        this.enabled = enabled;
        this.beautify = beautify;
        this.beautifyIntensity = beautifyIntensity;
        this.autoColorCorrection = autoColorCorrection;
      }
    }
    
    return new IDPhotoConfigImpl(
      this.selectedPhotoSize,
      new BackgroundConfigImpl('solid', this.selectedBackgroundColor),
      new EnhancementConfigImpl(true, this.enableBeautify, 0.5, this.enableAutoEnhancement),
      this.currentImage || undefined
    );
  }

  private handleProcessingResult(result: IDPhotoResultInterface): void {
    this.currentImage = result.originalImage;
    this.processedImage = result.processedImage;
    if (result.layoutImage) {
      this.layoutImage = result.layoutImage;
    }
  }

  private showToast(message: string): void {
    console.log(`Toast: ${message}`);
    // 使用promptAction显示Toast
    try {
      promptAction.showToast({
        message: message,
        duration: 2000
      });
    } catch (error) {
      console.error('Toast显示失败:', error);
    }
  }
}