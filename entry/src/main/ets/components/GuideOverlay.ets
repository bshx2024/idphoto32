import { AppTheme } from '../common/styles/AppTheme';

/**
 * 引导步骤接口
 */
export interface GuideStep {
  id: string;
  title: string;
  description: string;
  targetElement?: string;
  position: 'top' | 'bottom' | 'left' | 'right' | 'center';
  showSkip?: boolean;
  showPrevious?: boolean;
  showNext?: boolean;
  showFinish?: boolean;
}

/**
 * 引导遮罩组件
 */
@Component
export struct GuideOverlay {
  @Prop isVisible: boolean = false;
  @Prop steps: GuideStep[] = [];
  @Prop currentStepIndex: number = 0;
  @Prop onStepChange?: (index: number) => void;
  @Prop onComplete?: () => void;
  @Prop onSkip?: () => void;

  @State private animationOpacity: number = 0;
  @State private animationScale: number = 0.8;

  aboutToAppear() {
    if (this.isVisible) {
      this.startAnimation();
    }
  }

  build() {
    if (this.isVisible && this.steps.length > 0) {
      Stack() {
        // 背景遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.7)')
          .opacity(this.animationOpacity)
          .animation({
            duration: 300,
            curve: Curve.EaseInOut
          })
        
        // 引导内容
        this.buildGuideContent()
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
  }

  @Builder
  buildGuideContent() {
    const currentStep = this.steps[this.currentStepIndex];
    if (!currentStep) return;

    Column({ space: 20 }) {
      // 引导卡片
      Column({ space: 16 }) {
        // 步骤指示器
        Row({ space: 8 }) {
          ForEach(this.steps, (step: GuideStep, index: number) => {
            Circle({ width: 8, height: 8 })
              .fill(index === this.currentStepIndex ? AppTheme.colors.primary : AppTheme.colors.outline)
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })
          })
        }
        .justifyContent(FlexAlign.Center)
        
        // 标题
        Text(currentStep.title)
          .fontSize(AppTheme.typography.h5.fontSize)
          .fontWeight(AppTheme.typography.h5.fontWeight)
          .fontColor(AppTheme.colors.onSurface)
          .textAlign(TextAlign.Center)
          .maxLines(2)
        
        // 描述
        Text(currentStep.description)
          .fontSize(AppTheme.typography.body1.fontSize)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .textAlign(TextAlign.Center)
          .maxLines(4)
          .lineHeight(24)
        
        // 操作按钮
        Row({ space: 12 }) {
          // 跳过按钮
          if (currentStep.showSkip) {
            Button('跳过')
              .height(40)
              .backgroundColor('transparent')
              .fontColor(AppTheme.colors.onSurfaceVariant)
              .onClick(() => {
                this.handleSkip();
              })
          }
          
          Blank()
          
          // 上一步按钮
          if (currentStep.showPrevious && this.currentStepIndex > 0) {
            Button('上一步')
              .height(40)
              .backgroundColor(AppTheme.colors.surfaceVariant)
              .fontColor(AppTheme.colors.onSurface)
              .borderRadius(AppTheme.borderRadius.md)
              .onClick(() => {
                this.handlePrevious();
              })
          }
          
          // 下一步/完成按钮
          if (currentStep.showFinish && this.currentStepIndex === this.steps.length - 1) {
            Button('完成')
              .height(40)
              .backgroundColor(AppTheme.colors.primary)
              .fontColor(AppTheme.colors.onPrimary)
              .borderRadius(AppTheme.borderRadius.md)
              .onClick(() => {
                this.handleComplete();
              })
          } else if (currentStep.showNext) {
            Button('下一步')
              .height(40)
              .backgroundColor(AppTheme.colors.primary)
              .fontColor(AppTheme.colors.onPrimary)
              .borderRadius(AppTheme.borderRadius.md)
              .onClick(() => {
                this.handleNext();
              })
          }
        }
        .width('100%')
      }
      .width('100%')
      .maxWidth(320)
      .padding(24)
      .backgroundColor(AppTheme.colors.surface)
      .borderRadius(AppTheme.borderRadius.lg)
      .shadow(AppTheme.getShadow('lg'))
      .scale({ x: this.animationScale, y: this.animationScale })
      .opacity(this.animationOpacity)
      .animation({
        duration: 300,
        curve: Curve.EaseInOut
      })
    }
    .width('100%')
    .padding(32)
    .justifyContent(this.getContentAlignment(currentStep.position))
  }

  private getContentAlignment(position: string): FlexAlign {
    switch (position) {
      case 'top':
        return FlexAlign.Start;
      case 'bottom':
        return FlexAlign.End;
      case 'center':
      default:
        return FlexAlign.Center;
    }
  }

  private startAnimation(): void {
    animateTo({
      duration: 300,
      curve: Curve.EaseInOut
    }, () => {
      this.animationOpacity = 1;
      this.animationScale = 1;
    });
  }

  private handlePrevious(): void {
    if (this.currentStepIndex > 0) {
      const newIndex = this.currentStepIndex - 1;
      this.onStepChange?.(newIndex);
    }
  }

  private handleNext(): void {
    if (this.currentStepIndex < this.steps.length - 1) {
      const newIndex = this.currentStepIndex + 1;
      this.onStepChange?.(newIndex);
    }
  }

  private handleComplete(): void {
    this.animationOpacity = 0;
    this.animationScale = 0.8;
    setTimeout(() => {
      this.onComplete?.();
    }, 300);
  }

  private handleSkip(): void {
    this.animationOpacity = 0;
    this.animationScale = 0.8;
    setTimeout(() => {
      this.onSkip?.();
    }, 300);
  }
}

/**
 * 功能介绍组件
 */
@Component
export struct FeatureIntroduction {
  @Prop isVisible: boolean = false;
  @Prop onClose?: () => void;

  build() {
    if (this.isVisible) {
      Stack() {
        // 背景遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.onClose?.();
          })
        
        // 介绍内容
        Scroll() {
          Column({ space: 24 }) {
            // 标题
            Text('AI证件照制作助手')
              .fontSize(AppTheme.typography.h3.fontSize)
              .fontWeight(AppTheme.typography.h3.fontWeight)
              .fontColor(AppTheme.colors.onSurface)
              .textAlign(TextAlign.Center)
            
            // 功能介绍卡片
            this.buildFeatureCard(
              '📷',
              '智能拍摄',
              '使用AI技术自动检测人脸，确保拍摄角度和光线最佳'
            )
            
            this.buildFeatureCard(
              '✂️',
              '精准抠图',
              '基于深度学习的人像分割技术，精确提取人像轮廓'
            )
            
            this.buildFeatureCard(
              '🎨',
              '背景替换',
              '支持纯色、渐变、图片等多种背景样式，满足不同证件要求'
            )
            
            this.buildFeatureCard(
              '✨',
              '智能美颜',
              '自然的美颜效果，保持真实的同时提升照片质量'
            )
            
            this.buildFeatureCard(
              '📐',
              '尺寸规范',
              '支持一寸、二寸等多种标准证件照尺寸，符合官方要求'
            )
            
            this.buildFeatureCard(
              '🖨️',
              '打印布局',
              '自动生成打印版面，支持多种纸张规格，节省打印成本'
            )
            
            // 开始使用按钮
            Button('开始使用')
              .width('100%')
              .height(56)
              .backgroundColor(AppTheme.colors.primary)
              .fontColor(AppTheme.colors.onPrimary)
              .fontSize(AppTheme.typography.button.fontSize)
              .fontWeight(AppTheme.typography.button.fontWeight)
              .borderRadius(AppTheme.borderRadius.lg)
              .margin({ top: 16 })
              .onClick(() => {
                this.onClose?.();
              })
          }
          .width('100%')
          .padding(24)
        }
        .width('90%')
        .maxWidth(400)
        .maxHeight('80%')
        .backgroundColor(AppTheme.colors.surface)
        .borderRadius(AppTheme.borderRadius.lg)
        .shadow(AppTheme.getShadow('xl'))
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
  }

  @Builder
  buildFeatureCard(icon: string, title: string, description: string) {
    Row({ space: 16 }) {
      Text(icon)
        .fontSize(32)
        .width(48)
        .textAlign(TextAlign.Center)
      
      Column({ space: 4 }) {
        Text(title)
          .fontSize(AppTheme.typography.h6.fontSize)
          .fontWeight(AppTheme.typography.h6.fontWeight)
          .fontColor(AppTheme.colors.onSurface)
          .alignSelf(ItemAlign.Start)
        
        Text(description)
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .maxLines(2)
          .alignSelf(ItemAlign.Start)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppTheme.colors.surfaceVariant)
    .borderRadius(AppTheme.borderRadius.md)
    .alignItems(VerticalAlign.Center)
  }
}

/**
 * 引导管理器
 */
export class GuideManager {
  private static instance: GuideManager;
  private guideRef: GuideOverlay | null = null;

  static getInstance(): GuideManager {
    if (!GuideManager.instance) {
      GuideManager.instance = new GuideManager();
    }
    return GuideManager.instance;
  }

  setGuideRef(guide: GuideOverlay): void {
    this.guideRef = guide;
  }

  // 显示首次使用引导
  showFirstTimeGuide(): void {
    const steps: GuideStep[] = [
      {
        id: 'welcome',
        title: '欢迎使用AI证件照',
        description: '让我们快速了解如何制作专业的证件照片',
        position: 'center',
        showSkip: true,
        showNext: true
      },
      {
        id: 'camera',
        title: '拍摄或选择照片',
        description: '点击拍照按钮使用相机，或选择相册中的照片',
        position: 'bottom',
        showPrevious: true,
        showNext: true
      },
      {
        id: 'settings',
        title: '调整照片设置',
        description: '选择合适的照片尺寸和背景颜色',
        position: 'center',
        showPrevious: true,
        showNext: true
      },
      {
        id: 'process',
        title: '开始制作',
        description: '点击制作按钮，AI将自动处理您的照片',
        position: 'bottom',
        showPrevious: true,
        showNext: true
      },
      {
        id: 'result',
        title: '保存和分享',
        description: '制作完成后，您可以保存照片或生成打印版面',
        position: 'center',
        showPrevious: true,
        showFinish: true
      }
    ];

    // TODO: 显示引导步骤
  }

  // 显示功能引导
  showFeatureGuide(feature: string): void {
    // TODO: 根据功能显示相应的引导
  }
}

// 导出全局引导管理器实例
export const guideManager = GuideManager.getInstance();
