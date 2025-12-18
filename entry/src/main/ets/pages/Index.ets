// 文件路径：entry/src/main/ets/pages/Index.ets

@Entry
@Component
struct Index {
  @State expression: string = '';
  @State result: string = '0'; // 修改：默认为0，防止显示区域空白

  // 按钮列表
  private buttons: string[] = [
    'C', '÷', '×', '⌫',
    '7', '8', '9', '-',
    '4', '5', '6', '+',
    '1', '2', '3', '=',
    '0', '.'
  ];

  build() {
    Column() {
      // --- 1. 显示屏区域 ---
      Column() {
        // 表达式行 (例如 1+2)
        Text(this.expression)
          .fontSize(30)
          .fontColor('#7e7e7e') // 深灰色
          .width('100%')
          .textAlign(TextAlign.End)
          .margin({ bottom: 10 })

        // 结果行 (例如 3)
        Text(this.result)
          .fontSize(60) //以此为主，字体放大
          .fontWeight(FontWeight.Bold)
          .fontColor('#000000')
          .width('100%')
          .textAlign(TextAlign.End)
      }
      .width('100%')
      .height('35%') // 占屏幕高度 35%
      .backgroundColor('#F2F3F5') // 修改：更明显的灰背景
      .justifyContent(FlexAlign.End) // 内容底部对齐
      .padding(25) // 内边距

      // --- 2. 键盘区域 (使用 Flex 布局替代 Grid) ---
      Flex({
        wrap: FlexWrap.Wrap,             // 允许换行
        justifyContent: FlexAlign.SpaceBetween, // 水平均匀分布
        alignContent: FlexAlign.SpaceAround     // 垂直均匀分布
      }) {
        ForEach(this.buttons, (item: string) => {
          Button(item)
            // 逻辑：如果是 '0' 键，占两格宽度(约47%)，否则占一格(约22%)
            .width(item === '0' ? '47%' : '22%')
            .height(80)
            .backgroundColor(this.getBtnColor(item))
            .fontColor(this.getBtnTextColor(item))
            .fontSize(30)
            .type(ButtonType.Normal) // 使用普通类型以便自定义圆角
            .borderRadius(40)        // 圆角设为高度的一半，变成圆形/椭圆
            .onClick(() => {
              this.onButtonClick(item);
            })
        })
      }
      .width('100%')
      .height('65%') // 占屏幕高度 65%
      .backgroundColor('#FFFFFF')
      .padding(15)
    }
    .width('100%')
    .height('100%')
  }

  // --- 颜色逻辑 ---
  getBtnColor(text: string): string {
    if (['C', '⌫'].includes(text)) return '#D3D3D3'; // 浅灰
    if (['÷', '×', '-', '+', '='].includes(text)) return '#0A59F7'; // 蓝色
    return '#F7F7F7'; // 数字键浅白灰
  }

  getBtnTextColor(text: string): string {
    if (['÷', '×', '-', '+', '='].includes(text)) return '#FFFFFF'; // 白字
    return '#000000'; // 黑字
  }

  // --- 交互逻辑 ---
  onButtonClick(value: string) {
    if (value === 'C') {
      this.expression = '';
      this.result = '0';
    } else if (value === '⌫') {
      if (this.expression.length > 0) {
        this.expression = this.expression.substring(0, this.expression.length - 1);
      }
    } else if (value === '=') {
      this.calculateResult();
    } else {
      // 如果当前是0且输入也是0，或者刚开始，处理逻辑
      if (this.result === '0' && this.expression === '') {
        // 第一次输入
      }

      // 防止连续输入运算符
      const lastChar = this.expression.slice(-1);
      const isOperator = ['+', '-', '×', '÷'].includes(value);
      const isLastOperator = ['+', '-', '×', '÷'].includes(lastChar);

      if (isOperator && isLastOperator) {
        this.expression = this.expression.slice(0, -1) + value;
      } else {
        this.expression += value;
      }
    }
  }

  // --- 计算逻辑 (安全版) ---
  calculateResult() {
    try {
      let evalStr = this.expression.replace(/×/g, '*').replace(/÷/g, '/');
      this.result = this.computeString(evalStr);
    } catch (e) {
      this.result = 'Error';
    }
  }

  // 简易两数运算逻辑 (比 eval 更稳定)
  computeString(str: string): string {
    let operator = '';
    if (str.includes('+')) operator = '+';
    else if (str.includes('-')) operator = '-';
    else if (str.includes('*')) operator = '*';
    else if (str.includes('/')) operator = '/';

    if (!operator) return str;

    let parts = str.split(operator);
    if (parts.length < 2) return str;

    let num1 = parseFloat(parts[0]);
    let num2 = parseFloat(parts[1]);
    let res = 0;

    switch (operator) {
      case '+': res = num1 + num2; break;
      case '-': res = num1 - num2; break;
      case '*': res = num1 * num2; break;
      case '/': res = num1 / num2; break;
    }
    return res.toString();
  }
}