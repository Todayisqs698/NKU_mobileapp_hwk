import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { ApiClient } from '../api/ApiClient';
import { promptAction } from '@kit.ArkUI';

// ── Design Tokens: Paddock Premium ──
const COLOR_BG           = '#222232';
const COLOR_SURFACE_2    = '#222232';
const COLOR_SURFACE_4    = '#222232';
const COLOR_F1_RED       = '#F4A58A';
const COLOR_F1_RED_PRESSED = '#B30500';
const COLOR_F1_RED_DIM   = '#1A0600';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_TEXT_PRIMARY  = '#FFFFFF';
const COLOR_TEXT_SECONDARY = '#65656B';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_BORDER        = '#222232';
const RADIUS_CARD = 16;
const RADIUS_BTN  = 10;
const RADIUS_MD   = 12;
const RADIUS_SM   = 8;
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;

@Entry
@Component
export struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  @Provide('pageStack') pageStack: NavPathStack = new NavPathStack();
  @State isLoading: boolean = false;
  @State errorMsg: string = '';
  @State isRegister: boolean = false;

  async handleLogin(): Promise<void> {
    this.errorMsg = '';
    if (!this.username || !this.password) {
      this.errorMsg = '请输入账号和密码';
      return;
    }
    this.isLoading = true;
    try {
      const userInfo = await AuthViewModel.login(getContext(this), this.username, this.password);
      this.isLoading = false;
      if (userInfo) {
        this.pageStack.pushPathByName('MainPage', userInfo);
      } else {
        this.errorMsg = '账号或密码错误，请重试';
      }
    } catch (_e) {
      this.isLoading = false;
      this.errorMsg = '网络错误，请检查后端服务是否启动';
    }
  }

  async handleRegister(): Promise<void> {
    this.errorMsg = '';
    if (!this.username || !this.password) {
      this.errorMsg = '请输入账号和密码';
      return;
    }
    this.isLoading = true;
    try {
      const msg = await AuthViewModel.register(this.username, this.password);
      this.isLoading = false;
      if (msg.includes('成功')) {
        this.errorMsg = msg;
        this.isRegister = false;  // 注册成功切回登录模式
      } else {
        this.errorMsg = msg;
      }
    } catch (_e) {
      this.isLoading = false;
      this.errorMsg = '网络错误，请检查后端服务是否启动';
    }
  }

  build() {
    Navigation(this.pageStack) {
      Column() {
        // ── 1. 顶部栏 ──
        Row() {
          Text('').width(20)
          Blank()
          Text('F1 RACE CONTROL')
            .fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(2)
        }
        .width('100%').padding({ left: 20, right: 20, top: 16 })
        .backgroundColor(COLOR_BG)

        // ── 2. F1 Logo ──
        Column({ space: 12 }) {
          Text('F1')
            .fontSize(72).fontWeight(FontWeight.Bold)
            .fontColor(COLOR_F1_RED).letterSpacing(8)

          Divider().strokeWidth(2).color(COLOR_F1_RED).width(48).margin({ top: 10, bottom: 10 })

          Text('RACE MANAGEMENT SYSTEM')
            .fontSize(11).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(4)
        }
        .margin({ top: 60, bottom: 48 }).alignItems(HorizontalAlign.Center)

        // ── 3. 表单卡片 ──
        Column({ space: 0 }) {
          TextInput({ placeholder: 'USERNAME', text: $$this.username })
            .height(52).width('100%')
            .backgroundColor(COLOR_SURFACE_2)
            .fontColor(COLOR_TEXT_PRIMARY)
            .placeholderColor(COLOR_TEXT_TERTIARY)
            .fontSize(FONT_LG).letterSpacing(1)
            .borderRadius({ topLeft: RADIUS_CARD, topRight: RADIUS_CARD })
            .padding({ left: 16, right: 16 })

          Divider().strokeWidth(0.5).color(COLOR_BORDER).margin({ left: 16, right: 16 })

          TextInput({ placeholder: 'PASSWORD', text: $$this.password })
            .type(InputType.Password)
            .height(52).width('100%')
            .backgroundColor(COLOR_SURFACE_2)
            .fontColor(COLOR_TEXT_PRIMARY)
            .placeholderColor(COLOR_TEXT_TERTIARY)
            .fontSize(FONT_LG).letterSpacing(1)
            .borderRadius({ bottomLeft: RADIUS_CARD, bottomRight: RADIUS_CARD })
            .padding({ left: 16, right: 16 })
        }
        .width('88%')
        .border({ width: 0.5, color: COLOR_BORDER, radius: RADIUS_MD })

        // ── 4. 内联错误提示 ──
        if (this.errorMsg) {
          Row({ space: 8 }) {
            Text('⚠').fontSize(FONT_MD).fontColor('#FF6B6B')
            Text(this.errorMsg).fontSize(FONT_SM).fontColor('#FF6B6B')
          }
          .width('88%')
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(COLOR_F1_RED_DIM)
          .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_SM })
          .margin({ top: 12 })
        }

        // ── 5. 登录按钮 ──
        Button() {
          if (this.isLoading) {
            LoadingProgress().width(22).height(22).color(COLOR_TEXT_PRIMARY)
          } else {
            Text(this.isRegister ? 'REGISTER' : 'SIGN IN')
              .fontSize(FONT_LG).fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(3)
          }
        }
        .width('88%').height(50).margin({ top: 24 })
        .backgroundColor(this.isLoading ? COLOR_SURFACE_4 : COLOR_F1_RED)
        .borderRadius(RADIUS_BTN)
        .enabled(!this.isLoading)
        .onClick(() => { if (!this.isLoading) this.isRegister ? this.handleRegister() : this.handleLogin(); })

        // ── 6. 注册入口 ──
        Row({ space: 4 }) {
          Text(this.isRegister ? 'Already have an account?' : 'No account?')
            .fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
          Text(this.isRegister ? 'Sign in' : 'Register now')
            .fontSize(FONT_SM).fontWeight(FontWeight.Bold)
            .fontColor(COLOR_F1_RED)
            .decoration({ type: TextDecorationType.Underline })
            .onClick(() => { this.isRegister = !this.isRegister; this.errorMsg = ''; })
        }
        .margin({ top: 20 })

        // ── 7. 帮助信息 ──
        Blank()
        Column({ space: 4 }) {
          Text('DEFAULT ACCOUNTS')
            .fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(2)
          Text('admin / steward / guest  ·  Password: 123456')
            .fontSize(FONT_XS).fontColor(COLOR_BORDER)
        }
        .margin({ bottom: 36 }).alignItems(HorizontalAlign.Center)
      }
      .width('100%').height('100%').backgroundColor(COLOR_BG)
    }
    .hideTitleBar(true).mode(NavigationMode.Stack)
  }
}
