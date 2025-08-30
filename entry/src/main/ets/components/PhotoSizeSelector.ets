/**
 * 证件照尺寸选择器组件
 */
@Component
export struct PhotoSizeSelector {
  @State selectedSize: string = '一寸';
  onSizeChanged?: (size: string, width: number, height: number) => void;

  private photoSizes: Record<string, [number, number]> = {
    '一寸': [295, 413],
    '二寸': [413, 579],
    '小二寸': [413, 531],
    '大一寸': [390, 567],
    '五寸': [1050, 1500],
    '自定义': [0, 0]
  };

  build() {
    Column() {
      Text('选择尺寸')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 12 })

      Grid() {
        ForEach(Object.keys(this.photoSizes), (size: string) => {
          GridItem() {
            this.buildSizeItem(size)
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
    }
    .padding(16)
  }

  @Builder
  buildSizeItem(size: string) {
    Column() {
      Text(size)
        .fontSize(14)
        .fontColor(this.selectedSize === size ? '#ffffff' : '#333333')
        .fontWeight(this.selectedSize === size ? FontWeight.Medium : FontWeight.Normal)
      
      if (size !== '自定义') {
        Text(`${this.photoSizes[size][0]}×${this.photoSizes[size][1]}`)
          .fontSize(10)
          .fontColor(this.selectedSize === size ? '#ffffff' : '#666666')
          .margin({ top: 2 })
      }
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.selectedSize === size ? '#007AFF' : '#f0f0f0')
    .borderRadius(8)
    .onClick(() => {
      this.selectedSize = size;
      const sizeInfo = this.photoSizes[size];
      if (sizeInfo && this.onSizeChanged) {
        this.onSizeChanged(size, sizeInfo[0], sizeInfo[1]);
      }
    })
  }
}
