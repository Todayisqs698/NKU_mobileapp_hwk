import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { AuthApi } from '../api/AuthApi';
import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';

// ── Design Tokens ──
const COLOR_BG = '#222232';
const COLOR_SURFACE_2 = '#222232';
const COLOR_F1_RED = '#F4A58A';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_GOLD = '#FFD600';
const COLOR_TEXT_PRIMARY = '#FFFFFF';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_BORDER = '#222232';
const RADIUS_MD = 12; const RADIUS_SM = 8;
const FONT_XS = 10; const FONT_SM = 12; const FONT_MD = 14; const FONT_LG = 16;

function avatarColor(name: string): string {
  const colors: string[] = ['#F4A58A','#1E41FF','#00D2BE','#FF8700','#006F62','#DC0000','#7B2D8E','#F0A500'];
  let hash = 0;
  for (let i = 0; i < name.length; i++) { hash = name.charCodeAt(i) + ((hash << 5) - hash); }
  return colors[Math.abs(hash) % colors.length];
}

@Component
export struct ProfileView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State userName: string = '';
  @State userRole: string = '';
  @State teamId: number | null = null;
  // 可编辑字段
  @State isEditing: boolean = false;
  @State editName: string = '';
  @State editEmail: string = '';
  @State editPhone: string = '+XX XXXX XXXX';
  @State editAddress: string = 'F1 Paddock, Circuit';
  @State profileLoaded: boolean = false;

  async aboutToAppear(): Promise<void> {
    const user = AuthViewModel.getCurrentUser();
    if (user) {
      this.userName = user.userName; this.userRole = user.userRole; this.teamId = user.teamId;
      this.editName = user.userName;
    }
    await this.loadProfile();
  }

  async loadProfile(): Promise<void> {
    try {
      const res = await AuthApi.me();
      if (res.code === 200 && res.data) {
        this.editEmail = res.data.email || '';
        this.editPhone = res.data.phone || '';
        this.editAddress = res.data.address || '';
      }
    } catch (_e) {
      // keep defaults
    }
    this.profileLoaded = true;
  }

  getRoleColor(role: string): string {
    if (role === 'Admin') return COLOR_F1_RED;
    if (role === 'Steward') return COLOR_GOLD;
    return COLOR_TEXT_TERTIARY;
  }

  async handleLogout(): Promise<void> {
    await AuthViewModel.logout(getContext(this));
    this.pageStack.clear();
    router.back();
  }

  @Builder EditField(icon: Resource, label: string, value: string, cb: (v: string) => void) {
    Row() {
      Image(icon).width(20).height(20).objectFit(ImageFit.Contain).fillColor(COLOR_F1_RED)
      Column({ space: 2 }) {
        Text(label).fontSize(FONT_XS).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT_TERTIARY).letterSpacing(1)
        TextInput({ placeholder: label, text: value })
          .height(36).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
          .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_BG)
          .borderRadius(4).padding({ left: 10 })
          .onChange(cb)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 14 })
    }
    .width('100%').height(56).padding({ left: 16, right: 16 })
  }

  @Builder ProfileRow(icon: Resource, label: string, value: string) {
    Row() {
      Image(icon).width(20).height(20).objectFit(ImageFit.Contain).fillColor(COLOR_F1_RED)
      Column({ space: 2 }) {
        Text(label).fontSize(FONT_XS).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT_TERTIARY).letterSpacing(1)
        Text(value).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 14 })
    }
    .width('100%').height(56).padding({ left: 16, right: 16 })
  }

  build() {
    if (!this.profileLoaded) {
      Column({ space: 14 }) {
        LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
        Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
      }.width('100%').height('100%').justifyContent(FlexAlign.Center).backgroundColor(COLOR_BG)
    } else {
    Column() {
      // ── 头像 + 用户名 ──
      Column({ space: 12 }) {
        Stack() {
          Circle().width(80).height(80).fill(avatarColor(this.userName)).border({ width: 2, color: '#FFF' })
          Text(this.userName.substring(0, 2).toUpperCase()).fontSize(28).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY)
        }
        Text(this.userName).fontSize(22).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY).letterSpacing(1)
        Text(this.userRole.toUpperCase()).fontSize(11).fontWeight(FontWeight.Bold).letterSpacing(2)
          .fontColor(this.getRoleColor(this.userRole))
          .border({ width: 1, color: this.getRoleColor(this.userRole), radius: 4 })
          .padding({ left: 12, right: 12, top: 4, bottom: 4 }).margin({ top: 8 })
      }.width('100%').margin({ top: 48, bottom: 24 }).alignItems(HorizontalAlign.Center)

      // ── My Profile 卡片 ──
      Scroll() {
        Column({ space: 16 }) {
          // 标题
          Text('MY PROFILE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).letterSpacing(2)
            .fontColor(COLOR_F1_RED).padding({ left: 6 })

          // Profile 信息卡片
          Column() {
            if (this.isEditing) {
              this.EditField($r('app.media.icon_name'), 'NAME', this.editName, (v: string) => { this.editName = v; })
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.EditField($r('app.media.icon_email'), 'EMAIL', this.editEmail, (v: string) => { this.editEmail = v; })
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.EditField($r('app.media.icon_phone'), 'PHONE', this.editPhone, (v: string) => { this.editPhone = v; })
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.EditField($r('app.media.icon_address'), 'ADDRESS', this.editAddress, (v: string) => { this.editAddress = v; })
            } else {
              this.ProfileRow($r('app.media.icon_name'), 'NAME', this.editName)
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.ProfileRow($r('app.media.icon_email'), 'EMAIL', this.editEmail)
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.ProfileRow($r('app.media.icon_phone'), 'PHONE', this.editPhone)
              Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 50 })
              this.ProfileRow($r('app.media.icon_address'), 'ADDRESS', this.editAddress)
            }
            // 编辑/保存按钮
            Row() {
              if (this.isEditing) {
                Button('SAVE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF')
                  .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(36).layoutWeight(1)
                  .onClick(async () => {
                    this.isEditing = false;
                    await AuthApi.updateProfile({ email: this.editEmail, phone: this.editPhone, address: this.editAddress });
                    promptAction.showToast({ message: '个人信息已保存', duration: 1500 });
                  })
                Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
                  .backgroundColor(COLOR_BG).borderRadius(RADIUS_SM).height(36).layoutWeight(1)
                  .onClick(() => {
                    this.isEditing = false;
                    // Reset to saved
                    const u = AuthViewModel.getCurrentUser();
                    if (u) { this.editName = u.userName; this.editEmail = `${u.userName.toLowerCase()}@f1-team.com`; }
                    this.editPhone = '+XX XXXX XXXX'; this.editAddress = 'F1 Paddock, Circuit';
                  })
              } else {
                Button('✎ EDIT').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                  .backgroundColor(COLOR_BG).border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_SM }).height(36).layoutWeight(1)
                  .onClick(() => { this.isEditing = true; })
              }
            }
            .width('100%').padding({ left: 16, right: 16, top: 4, bottom: 10 })
          }
          .width('100%').backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)

          // 系统信息卡片
          Text('SYSTEM INFO').fontSize(FONT_SM).fontWeight(FontWeight.Bold).letterSpacing(2)
            .fontColor(COLOR_F1_RED).padding({ left: 6, top: 8 })
          Column() {
            this.RowInfo('ROLE', this.userRole)
            Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 16 })
            this.RowInfo('TEAM ID', this.teamId ? `${this.teamId}` : 'N/A')
            Divider().color(COLOR_BORDER).strokeWidth(0.5).margin({ left: 16 })
            this.RowInfo('API', 'Spring Boot 3.1')
          }
          .width('100%').backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)

          // 退出按钮
          Button() {
            Row({ space: 8 }) {
              Text('⎋').fontSize(FONT_LG).fontColor(COLOR_F1_RED)
              Text('SIGN OUT').fontSize(FONT_MD).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(2)
            }
          }
          .width('88%').height(48)
          .backgroundColor(COLOR_SURFACE_2)
          .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_SM })
          .margin({ top: 8, bottom: 36 })
          .onClick(() => { this.handleLogout(); })
        }
        .width('100%').padding({ left: 16, right: 16 })
      }
      .layoutWeight(1).scrollBar(BarState.Off)
    }
    .width('100%').height('100%').backgroundColor(COLOR_BG)
    }
  }

  @Builder RowInfo(key: string, value: string) {
    Row() {
      Text(key).fontSize(11).fontWeight(FontWeight.Bold).letterSpacing(1.5)
        .fontColor(COLOR_TEXT_TERTIARY).width(90)
      Text(value).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
    }
    .width('100%').height(46).padding({ left: 16, right: 16 })
  }
}
