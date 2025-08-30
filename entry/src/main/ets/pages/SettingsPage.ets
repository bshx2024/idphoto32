import { AppTheme, ThemeManager, themeManager } from '../common/styles/AppTheme';
import { Toast, toastManager } from '../components/Toast';
import { Logger } from '../common/utils/Logger';
import { ConfigService } from '../services/ConfigService';

/**
 * 设置页面
 */
@Entry
@Component
export struct SettingsPage {
  @State private isDarkMode: boolean = false;
  @State private autoSave: boolean = true;
  @State private enableBeautify: boolean = true;
  @State private enableAutoEnhancement: boolean = true;
  @State private defaultPhotoSize: string = '一寸';
  @State private defaultBackgroundColor: string = '#FFFFFF';
  @State private imageQuality: number = 95;
  @State private enableHapticFeedback: boolean = true;
  @State private enableSoundEffects: boolean = false;
  @State private cacheSize: string = '0 MB';
  
  private logger: Logger = Logger.getInstance();
  private configService: ConfigService = new ConfigService();
  private toast: Toast = new Toast();

  aboutToAppear() {
    this.loadSettings();
    this.calculateCacheSize();
    
    // 监听主题变化
    themeManager.onThemeChange((isDark: boolean) => {
      this.isDarkMode = isDark;
    });
  }

  build() {
    Column() {
      // 顶部导航栏
      this.buildNavigationBar()
      
      // 设置内容
      Scroll() {
        Column({ space: 0 }) {
          // 外观设置
          this.buildSectionHeader('外观设置')
          this.buildAppearanceSettings()
          
          // 处理设置
          this.buildSectionHeader('处理设置')
          this.buildProcessingSettings()
          
          // 保存设置
          this.buildSectionHeader('保存设置')
          this.buildSaveSettings()
          
          // 交互设置
          this.buildSectionHeader('交互设置')
          this.buildInteractionSettings()
          
          // 存储管理
          this.buildSectionHeader('存储管理')
          this.buildStorageSettings()
          
          // 关于应用
          this.buildSectionHeader('关于应用')
          this.buildAboutSettings()
        }
        .width('100%')
        .padding({ bottom: 32 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      
      // Toast组件
      this.toast
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.colors.background)
  }

  @Builder
  buildNavigationBar() {
    Row() {
      Button() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor(AppTheme.colors.onSurface)
      }
      .width(40)
      .height(40)
      .backgroundColor('transparent')
      .onClick(() => {
        router.back();
      })
      
      Text('设置')
        .fontSize(AppTheme.typography.h5.fontSize)
        .fontWeight(AppTheme.typography.h5.fontWeight)
        .fontColor(AppTheme.colors.onSurface)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      
      // 占位符保持居中
      Column()
        .width(40)
        .height(40)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(AppTheme.colors.surface)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  buildSectionHeader(title: string) {
    Text(title)
      .fontSize(AppTheme.typography.body2.fontSize)
      .fontWeight(FontWeight.Medium)
      .fontColor(AppTheme.colors.primary)
      .width('100%')
      .padding({ left: 16, right: 16, top: 24, bottom: 8 })
  }

  @Builder
  buildAppearanceSettings() {
    Column() {
      // 深色模式
      this.buildSettingItem(
        '深色模式',
        '使用深色主题界面',
        () => this.buildToggle(this.isDarkMode, (value: boolean) => {
          this.isDarkMode = value;
          themeManager.setTheme(value);
          this.saveSettings();
        })
      )
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildProcessingSettings() {
    Column() {
      // 默认照片尺寸
      this.buildSettingItem(
        '默认照片尺寸',
        this.defaultPhotoSize,
        () => this.buildArrow()
      )
      .onClick(() => {
        this.showPhotoSizeSelector();
      })
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 默认背景色
      this.buildSettingItem(
        '默认背景色',
        '点击选择颜色',
        () => Row() {
          Circle({ width: 24, height: 24 })
            .fill(this.defaultBackgroundColor)
            .border({
              width: 1,
              color: AppTheme.colors.outline
            })
          
          this.buildArrow()
            .margin({ left: 8 })
        }
      )
      .onClick(() => {
        this.showColorPicker();
      })
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 自动美颜
      this.buildSettingItem(
        '自动美颜',
        '处理时自动应用美颜效果',
        () => this.buildToggle(this.enableBeautify, (value: boolean) => {
          this.enableBeautify = value;
          this.saveSettings();
        })
      )
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 自动增强
      this.buildSettingItem(
        '自动增强',
        '自动进行色彩校正和优化',
        () => this.buildToggle(this.enableAutoEnhancement, (value: boolean) => {
          this.enableAutoEnhancement = value;
          this.saveSettings();
        })
      )
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildSaveSettings() {
    Column() {
      // 自动保存
      this.buildSettingItem(
        '自动保存',
        '处理完成后自动保存到相册',
        () => this.buildToggle(this.autoSave, (value: boolean) => {
          this.autoSave = value;
          this.saveSettings();
        })
      )
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 图像质量
      this.buildSettingItem(
        '图像质量',
        `${this.imageQuality}%`,
        () => this.buildArrow()
      )
      .onClick(() => {
        this.showQualitySelector();
      })
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildInteractionSettings() {
    Column() {
      // 触觉反馈
      this.buildSettingItem(
        '触觉反馈',
        '操作时提供震动反馈',
        () => this.buildToggle(this.enableHapticFeedback, (value: boolean) => {
          this.enableHapticFeedback = value;
          this.saveSettings();
        })
      )
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 音效
      this.buildSettingItem(
        '音效',
        '操作时播放提示音',
        () => this.buildToggle(this.enableSoundEffects, (value: boolean) => {
          this.enableSoundEffects = value;
          this.saveSettings();
        })
      )
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildStorageSettings() {
    Column() {
      // 缓存大小
      this.buildSettingItem(
        '缓存大小',
        this.cacheSize,
        () => Text('清理')
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(AppTheme.colors.primary)
      )
      .onClick(() => {
        this.clearCache();
      })
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildAboutSettings() {
    Column() {
      // 应用版本
      this.buildSettingItem(
        '应用版本',
        'v1.0.0',
        () => this.buildArrow()
      )
      .onClick(() => {
        this.showVersionInfo();
      })
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 隐私政策
      this.buildSettingItem(
        '隐私政策',
        '查看隐私政策',
        () => this.buildArrow()
      )
      .onClick(() => {
        this.showPrivacyPolicy();
      })
      
      Divider()
        .color(AppTheme.colors.outlineVariant)
        .margin({ left: 16, right: 16 })
      
      // 用户协议
      this.buildSettingItem(
        '用户协议',
        '查看用户协议',
        () => this.buildArrow()
      )
      .onClick(() => {
        this.showUserAgreement();
      })
    }
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .margin({ left: 16, right: 16, bottom: 8 })
  }

  @Builder
  buildSettingItem(title: string, subtitle: string, trailing: () => void) {
    Row() {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(AppTheme.typography.body1.fontSize)
          .fontColor(AppTheme.colors.onSurface)
          .fontWeight(AppTheme.typography.body1.fontWeight)
          .alignSelf(ItemAlign.Start)
        
        Text(subtitle)
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .alignSelf(ItemAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      
      trailing()
    }
    .width('100%')
    .padding(16)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  buildToggle(isOn: boolean, onChange: (value: boolean) => void) {
    Toggle({ type: ToggleType.Switch, isOn: isOn })
      .selectedColor(AppTheme.colors.primary)
      .onChange(onChange)
  }

  @Builder
  buildArrow() {
    Image($r('app.media.ic_arrow_right'))
      .width(16)
      .height(16)
      .fillColor(AppTheme.colors.onSurfaceVariant)
  }

  // 私有方法
  private async loadSettings(): Promise<void> {
    try {
      const config = await this.configService.getAppConfig();
      this.isDarkMode = themeManager.isDark();
      this.autoSave = config.autoSave ?? true;
      this.enableBeautify = config.enableBeautify ?? true;
      this.enableAutoEnhancement = config.enableAutoEnhancement ?? true;
      this.defaultPhotoSize = config.defaultPhotoSize ?? '一寸';
      this.defaultBackgroundColor = config.defaultBackgroundColor ?? '#FFFFFF';
      this.imageQuality = config.imageQuality ?? 95;
      this.enableHapticFeedback = config.enableHapticFeedback ?? true;
      this.enableSoundEffects = config.enableSoundEffects ?? false;
    } catch (error) {
      this.logger.error('Settings', '加载设置失败', error as Error);
    }
  }

  private async saveSettings(): Promise<void> {
    try {
      const config = {
        autoSave: this.autoSave,
        enableBeautify: this.enableBeautify,
        enableAutoEnhancement: this.enableAutoEnhancement,
        defaultPhotoSize: this.defaultPhotoSize,
        defaultBackgroundColor: this.defaultBackgroundColor,
        imageQuality: this.imageQuality,
        enableHapticFeedback: this.enableHapticFeedback,
        enableSoundEffects: this.enableSoundEffects
      };
      
      await this.configService.saveAppConfig(config);
      this.logger.info('Settings', '设置已保存');
    } catch (error) {
      this.logger.error('Settings', '保存设置失败', error as Error);
      toastManager.error('保存设置失败');
    }
  }

  private showPhotoSizeSelector(): void {
    // TODO: 显示照片尺寸选择器
    toastManager.info('照片尺寸选择器开发中');
  }

  private showColorPicker(): void {
    // TODO: 显示颜色选择器
    toastManager.info('颜色选择器开发中');
  }

  private showQualitySelector(): void {
    // TODO: 显示质量选择器
    toastManager.info('质量选择器开发中');
  }

  private async clearCache(): Promise<void> {
    try {
      // TODO: 实现缓存清理逻辑
      this.cacheSize = '0 MB';
      toastManager.success('缓存已清理');
      this.logger.info('Settings', '缓存已清理');
    } catch (error) {
      this.logger.error('Settings', '清理缓存失败', error as Error);
      toastManager.error('清理缓存失败');
    }
  }

  private calculateCacheSize(): void {
    // TODO: 计算实际缓存大小
    this.cacheSize = '12.5 MB';
  }

  private showVersionInfo(): void {
    toastManager.info('HarmonyOS AI证件照 v1.0.0\n基于HivisionIDPhotos构建');
  }

  private showPrivacyPolicy(): void {
    // TODO: 显示隐私政策
    toastManager.info('隐私政策页面开发中');
  }

  private showUserAgreement(): void {
    // TODO: 显示用户协议
    toastManager.info('用户协议页面开发中');
  }
}

// 路由导入声明
import router from '@ohos.router';
