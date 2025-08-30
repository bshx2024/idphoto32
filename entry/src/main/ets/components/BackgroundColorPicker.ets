/**
 * 背景色选择器组件
 */
@Component
export struct BackgroundColorPicker {
  @State selectedColor: string = '638cce';
  onColorChanged?: (color: string) => void;

  private predefinedColors: string[] = [
    '638cce', // 蓝色
    'ffffff', // 白色
    'ff0000', // 红色
    '4169e1', // 皇家蓝
    '87ceeb', // 天空蓝
    'f0f8ff', // 爱丽丝蓝
    'e6e6fa', // 薰衣草色
    'ffefd5'  // 木瓜色
  ];

  build() {
    Column() {
      Text('选择背景色')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 12 })

      // 预设颜色网格
      Grid() {
        ForEach(this.predefinedColors, (color: string) => {
          GridItem() {
            this.buildColorItem(color)
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .margin({ bottom: 16 })

      // 自定义颜色输入
      Row() {
        Text('自定义: #')
          .fontSize(14)
          .fontColor('#666666')
        
        TextInput({ placeholder: '输入颜色代码' })
          .width(120)
          .height(32)
          .fontSize(12)
          .maxLength(6)
          .onChange((value: string) => {
            if (value.length === 6) {
              this.selectedColor = value;
              if (this.onColorChanged) {
                this.onColorChanged(value);
              }
            }
          })
      }
      .alignItems(VerticalAlign.Center)
    }
    .padding(16)
  }

  @Builder
  buildColorItem(color: string) {
    Column() {
      // 颜色预览圆圈
      Circle({ width: 30, height: 30 })
        .fill(`#${color}`)
        .stroke(this.selectedColor === color ? '#007AFF' : '#e0e0e0')
        .strokeWidth(this.selectedColor === color ? 3 : 1)
      
      // 颜色名称或代码
      Text(`#${color}`)
        .fontSize(10)
        .fontColor('#666666')
        .margin({ top: 4 })
    }
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.selectedColor = color;
      if (this.onColorChanged) {
        this.onColorChanged(color);
      }
    })
  }
}
