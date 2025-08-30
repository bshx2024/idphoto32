import { AppTheme } from '../common/styles/AppTheme';

/**
 * 工作流步骤枚举
 */
export enum WorkflowStep {
  SELECT_IMAGE = 'select_image',
  CONFIGURE = 'configure',
  PROCESS = 'process',
  RESULT = 'result'
}

/**
 * 步骤状态枚举
 */
export enum StepStatus {
  PENDING = 'pending',
  ACTIVE = 'active',
  COMPLETED = 'completed',
  ERROR = 'error'
}

/**
 * 步骤配置接口
 */
export interface StepConfig {
  step: WorkflowStep;
  title: string;
  description: string;
  icon: string;
  status: StepStatus;
}

/**
 * 工作流步骤指示器组件
 */
@Component
export struct WorkflowSteps {
  @Prop currentStep: WorkflowStep = WorkflowStep.SELECT_IMAGE;
  @Prop steps: StepConfig[] = [];
  @Prop orientation: 'horizontal' | 'vertical' = 'horizontal';
  @Prop showLabels: boolean = true;
  @Prop compact: boolean = false;

  private defaultSteps: StepConfig[] = [
    {
      step: WorkflowStep.SELECT_IMAGE,
      title: '选择照片',
      description: '拍摄或从相册选择照片',
      icon: '📷',
      status: StepStatus.ACTIVE
    },
    {
      step: WorkflowStep.CONFIGURE,
      title: '设置参数',
      description: '选择尺寸和背景色',
      icon: '⚙️',
      status: StepStatus.PENDING
    },
    {
      step: WorkflowStep.PROCESS,
      title: '处理照片',
      description: 'AI智能处理中',
      icon: '🔄',
      status: StepStatus.PENDING
    },
    {
      step: WorkflowStep.RESULT,
      title: '完成',
      description: '保存和分享结果',
      icon: '✅',
      status: StepStatus.PENDING
    }
  ];

  build() {
    if (this.orientation === 'horizontal') {
      this.buildHorizontalSteps();
    } else {
      this.buildVerticalSteps();
    }
  }

  @Builder
  buildHorizontalSteps() {
    Row() {
      ForEach(this.getSteps(), (step: StepConfig, index: number) => {
        Row() {
          // 步骤圆圈
          this.buildStepCircle(step, index)
          
          // 连接线（除了最后一个步骤）
          if (index < this.getSteps().length - 1) {
            this.buildConnector(step.status === StepStatus.COMPLETED)
          }
        }
        .layoutWeight(index < this.getSteps().length - 1 ? 1 : 0)
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  buildVerticalSteps() {
    Column({ space: 0 }) {
      ForEach(this.getSteps(), (step: StepConfig, index: number) => {
        Column() {
          // 步骤内容
          Row({ space: 16 }) {
            Column() {
              // 步骤圆圈
              this.buildStepCircle(step, index)
              
              // 连接线（除了最后一个步骤）
              if (index < this.getSteps().length - 1) {
                Column()
                  .width(2)
                  .height(40)
                  .backgroundColor(step.status === StepStatus.COMPLETED ? 
                    AppTheme.colors.primary : AppTheme.colors.outline)
                  .margin({ top: 8 })
              }
            }
            .alignItems(HorizontalAlign.Center)
            
            // 步骤信息
            if (this.showLabels && !this.compact) {
              Column({ space: 4 }) {
                Text(step.title)
                  .fontSize(AppTheme.typography.body1.fontSize)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.getStepTextColor(step.status))
                
                Text(step.description)
                  .fontSize(AppTheme.typography.body2.fontSize)
                  .fontColor(AppTheme.colors.onSurfaceVariant)
                  .maxLines(2)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
        }
        .width('100%')
        .padding({ bottom: index < this.getSteps().length - 1 ? 0 : 0 })
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  buildStepCircle(step: StepConfig, index: number) {
    Stack() {
      Circle({ width: this.compact ? 32 : 40, height: this.compact ? 32 : 40 })
        .fill(this.getStepBackgroundColor(step.status))
        .stroke({
          width: 2,
          color: this.getStepBorderColor(step.status)
        })
      
      if (step.status === StepStatus.COMPLETED) {
        Text('✓')
          .fontSize(this.compact ? 16 : 20)
          .fontColor(AppTheme.colors.onPrimary)
          .fontWeight(FontWeight.Bold)
      } else if (step.status === StepStatus.ERROR) {
        Text('✕')
          .fontSize(this.compact ? 16 : 20)
          .fontColor(AppTheme.colors.onError)
          .fontWeight(FontWeight.Bold)
      } else if (step.status === StepStatus.ACTIVE) {
        Text(step.icon)
          .fontSize(this.compact ? 16 : 20)
      } else {
        Text(`${index + 1}`)
          .fontSize(this.compact ? 12 : 14)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .fontWeight(FontWeight.Medium)
      }
    }
    .width(this.compact ? 32 : 40)
    .height(this.compact ? 32 : 40)
    
    // 步骤标签（水平布局且显示标签时）
    if (this.orientation === 'horizontal' && this.showLabels && !this.compact) {
      Column({ space: 4 }) {
        Text(step.title)
          .fontSize(AppTheme.typography.caption.fontSize)
          .fontColor(this.getStepTextColor(step.status))
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .width(60)
      }
      .margin({ top: 8 })
    }
  }

  @Builder
  buildConnector(isCompleted: boolean) {
    Column()
      .width('100%')
      .height(2)
      .backgroundColor(isCompleted ? AppTheme.colors.primary : AppTheme.colors.outline)
      .margin({ left: 8, right: 8 })
      .layoutWeight(1)
  }

  private getSteps(): StepConfig[] {
    return this.steps.length > 0 ? this.steps : this.defaultSteps;
  }

  private getStepBackgroundColor(status: StepStatus): string {
    switch (status) {
      case StepStatus.COMPLETED:
        return AppTheme.colors.primary;
      case StepStatus.ACTIVE:
        return AppTheme.colors.surface;
      case StepStatus.ERROR:
        return AppTheme.colors.error;
      case StepStatus.PENDING:
      default:
        return AppTheme.colors.surface;
    }
  }

  private getStepBorderColor(status: StepStatus): string {
    switch (status) {
      case StepStatus.COMPLETED:
        return AppTheme.colors.primary;
      case StepStatus.ACTIVE:
        return AppTheme.colors.primary;
      case StepStatus.ERROR:
        return AppTheme.colors.error;
      case StepStatus.PENDING:
      default:
        return AppTheme.colors.outline;
    }
  }

  private getStepTextColor(status: StepStatus): string {
    switch (status) {
      case StepStatus.COMPLETED:
      case StepStatus.ACTIVE:
        return AppTheme.colors.onSurface;
      case StepStatus.ERROR:
        return AppTheme.colors.error;
      case StepStatus.PENDING:
      default:
        return AppTheme.colors.onSurfaceVariant;
    }
  }
}

/**
 * 快速操作面板组件
 */
@Component
export struct QuickActionPanel {
  @Prop actions: QuickAction[] = [];
  @Prop columns: number = 2;
  @Prop onActionClick?: (action: QuickAction) => void;

  build() {
    Column({ space: 16 }) {
      Text('快速操作')
        .fontSize(AppTheme.typography.h6.fontSize)
        .fontWeight(AppTheme.typography.h6.fontWeight)
        .fontColor(AppTheme.colors.onSurface)
        .alignSelf(ItemAlign.Start)
      
      Grid() {
        ForEach(this.actions, (action: QuickAction) => {
          GridItem() {
            this.buildActionCard(action)
          }
        })
      }
      .columnsTemplate(this.getColumnsTemplate())
      .columnsGap(12)
      .rowsGap(12)
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(AppTheme.colors.surface)
    .borderRadius(AppTheme.borderRadius.lg)
    .shadow(AppTheme.getShadow('sm'))
  }

  @Builder
  buildActionCard(action: QuickAction) {
    Button() {
      Column({ space: 8 }) {
        Text(action.icon)
          .fontSize(24)
        
        Text(action.title)
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(AppTheme.colors.onSurface)
          .textAlign(TextAlign.Center)
          .maxLines(2)
      }
    }
    .width('100%')
    .height(80)
    .backgroundColor(AppTheme.colors.surfaceVariant)
    .borderRadius(AppTheme.borderRadius.md)
    .enabled(action.enabled)
    .opacity(action.enabled ? 1 : 0.5)
    .onClick(() => {
      if (action.enabled) {
        this.onActionClick?.(action);
      }
    })
  }

  private getColumnsTemplate(): string {
    return '1fr '.repeat(this.columns).trim();
  }
}

/**
 * 快速操作接口
 */
export interface QuickAction {
  id: string;
  title: string;
  icon: string;
  enabled: boolean;
  action: () => void;
}

/**
 * 操作提示组件
 */
@Component
export struct ActionHint {
  @Prop message: string = '';
  @Prop type: 'info' | 'warning' | 'success' | 'error' = 'info';
  @Prop showIcon: boolean = true;
  @Prop dismissible: boolean = false;
  @Prop onDismiss?: () => void;
  @State private isVisible: boolean = true;

  build() {
    if (this.isVisible && this.message) {
      Row({ space: 12 }) {
        // 图标
        if (this.showIcon) {
          Text(this.getIcon())
            .fontSize(20)
        }
        
        // 消息文本
        Text(this.message)
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(this.getTextColor())
          .layoutWeight(1)
          .maxLines(3)
        
        // 关闭按钮
        if (this.dismissible) {
          Button() {
            Text('✕')
              .fontSize(16)
              .fontColor(this.getTextColor())
          }
          .width(24)
          .height(24)
          .backgroundColor('transparent')
          .onClick(() => {
            this.isVisible = false;
            this.onDismiss?.();
          })
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor(this.getBackgroundColor())
      .borderRadius(AppTheme.borderRadius.md)
      .border({
        width: 1,
        color: this.getBorderColor()
      })
    }
  }

  private getIcon(): string {
    switch (this.type) {
      case 'success':
        return '✅';
      case 'warning':
        return '⚠️';
      case 'error':
        return '❌';
      case 'info':
      default:
        return 'ℹ️';
    }
  }

  private getBackgroundColor(): string {
    switch (this.type) {
      case 'success':
        return `${AppTheme.colors.success}20`;
      case 'warning':
        return `${AppTheme.colors.warning}20`;
      case 'error':
        return `${AppTheme.colors.error}20`;
      case 'info':
      default:
        return `${AppTheme.colors.info}20`;
    }
  }

  private getBorderColor(): string {
    switch (this.type) {
      case 'success':
        return `${AppTheme.colors.success}40`;
      case 'warning':
        return `${AppTheme.colors.warning}40`;
      case 'error':
        return `${AppTheme.colors.error}40`;
      case 'info':
      default:
        return `${AppTheme.colors.info}40`;
    }
  }

  private getTextColor(): string {
    switch (this.type) {
      case 'success':
        return AppTheme.colors.success;
      case 'warning':
        return AppTheme.colors.warning;
      case 'error':
        return AppTheme.colors.error;
      case 'info':
      default:
        return AppTheme.colors.info;
    }
  }
}

/**
 * 工作流管理器
 */
export class WorkflowManager {
  private static instance: WorkflowManager;
  private currentStep: WorkflowStep = WorkflowStep.SELECT_IMAGE;
  private steps: Map<WorkflowStep, StepStatus> = new Map();
  private callbacks: ((step: WorkflowStep, status: StepStatus) => void)[] = [];

  static getInstance(): WorkflowManager {
    if (!WorkflowManager.instance) {
      WorkflowManager.instance = new WorkflowManager();
    }
    return WorkflowManager.instance;
  }

  constructor() {
    // 初始化步骤状态
    this.steps.set(WorkflowStep.SELECT_IMAGE, StepStatus.ACTIVE);
    this.steps.set(WorkflowStep.CONFIGURE, StepStatus.PENDING);
    this.steps.set(WorkflowStep.PROCESS, StepStatus.PENDING);
    this.steps.set(WorkflowStep.RESULT, StepStatus.PENDING);
  }

  getCurrentStep(): WorkflowStep {
    return this.currentStep;
  }

  getStepStatus(step: WorkflowStep): StepStatus {
    return this.steps.get(step) || StepStatus.PENDING;
  }

  setStepStatus(step: WorkflowStep, status: StepStatus): void {
    this.steps.set(step, status);
    this.notifyCallbacks(step, status);
  }

  nextStep(): void {
    const steps = Object.values(WorkflowStep);
    const currentIndex = steps.indexOf(this.currentStep);
    
    if (currentIndex < steps.length - 1) {
      // 标记当前步骤为完成
      this.setStepStatus(this.currentStep, StepStatus.COMPLETED);
      
      // 移动到下一步
      this.currentStep = steps[currentIndex + 1];
      this.setStepStatus(this.currentStep, StepStatus.ACTIVE);
    }
  }

  previousStep(): void {
    const steps = Object.values(WorkflowStep);
    const currentIndex = steps.indexOf(this.currentStep);
    
    if (currentIndex > 0) {
      // 重置当前步骤
      this.setStepStatus(this.currentStep, StepStatus.PENDING);
      
      // 移动到上一步
      this.currentStep = steps[currentIndex - 1];
      this.setStepStatus(this.currentStep, StepStatus.ACTIVE);
    }
  }

  jumpToStep(step: WorkflowStep): void {
    // 重置当前步骤
    this.setStepStatus(this.currentStep, StepStatus.PENDING);
    
    // 跳转到指定步骤
    this.currentStep = step;
    this.setStepStatus(step, StepStatus.ACTIVE);
  }

  reset(): void {
    this.currentStep = WorkflowStep.SELECT_IMAGE;
    this.steps.set(WorkflowStep.SELECT_IMAGE, StepStatus.ACTIVE);
    this.steps.set(WorkflowStep.CONFIGURE, StepStatus.PENDING);
    this.steps.set(WorkflowStep.PROCESS, StepStatus.PENDING);
    this.steps.set(WorkflowStep.RESULT, StepStatus.PENDING);
  }

  onStepChange(callback: (step: WorkflowStep, status: StepStatus) => void): void {
    this.callbacks.push(callback);
  }

  private notifyCallbacks(step: WorkflowStep, status: StepStatus): void {
    this.callbacks.forEach(callback => {
      callback(step, status);
    });
  }
}

// 导出全局工作流管理器实例
export const workflowManager = WorkflowManager.getInstance();
