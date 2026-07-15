import { ForumApi } from '../api/ForumApi';
import { PostVO, CommentVO } from '../model/ForumModel';
import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { navigateToForumDetail } from './Pagemap';
import { promptAction } from '@kit.ArkUI';

// ── Paddock Premium Tokens ──
const COLOR_BG = '#222232';
const COLOR_SURFACE_2 = '#222232';
const COLOR_SURFACE_3 = '#222232';
const COLOR_F1_RED = '#F4A58A';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_GREEN = '#00D04A';
const COLOR_TEXT_PRIMARY = '#FFFFFF';
const COLOR_TEXT_SECONDARY = '#65656B';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_BORDER = '#222232';
const RADIUS_SM = 8;
const RADIUS_MD = 12;
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;
const FONT_XL = 20;

// ── AI 消息结构 ──
interface AiMessageData {
  text: string;
  imageBase64?: string;
}

// ── 头像色（用户名+ 固定色） ──
function avatarColor(name: string): string {
  const colors: string[] = ['#F4A58A','#1E41FF','#00D2BE','#FF8700','#006F62','#DC0000','#7B2D8E','#F0A500'];
  let hash = 0;
  for (let i = 0; i < name.length; i++) { hash = name.charCodeAt(i) + ((hash << 5) - hash); }
  return colors[Math.abs(hash) % colors.length];
}

@Component
export struct ForumView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State posts: PostVO[] = [];
  @State isLoading: boolean = true;
  @State showPublish: boolean = false;
  @State pubTitle: string = '';
  @State pubContent: string = '';
  currentUserId: number = 0;
  currentRole: string = '';
  // AI chat
  @State showAiChat: boolean = false;
  @State aiInput: string = '';
  @State aiMessages: AiMessageData[] = [];
  @State aiLoading: boolean = false;

  async aboutToAppear(): Promise<void> {
    const u = AuthViewModel.getCurrentUser();
    if (u) { this.currentUserId = u.userId; this.currentRole = u.userRole; }
    this.loadPosts();
  }

  async loadPosts(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await ForumApi.getPosts();
      if (res.code === 200 && res.data) { this.posts = res.data; }
    } finally { this.isLoading = false; }
  }

  async publish(): Promise<void> {
    if (!this.pubTitle || !this.pubContent) {
      promptAction.showToast({ message: '请填写标题和内容', duration: 1500 });
      return;
    }
    const res = await ForumApi.createPost(this.pubTitle, this.pubContent);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.showPublish = false; this.pubTitle = ''; this.pubContent = '';
    this.loadPosts();
  }

  async deletePost(id: number): Promise<void> {
    const res = await ForumApi.deletePost(id);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.loadPosts();
  }

  canDelete(ownerId: number): boolean {
    return this.currentUserId === ownerId || this.currentRole === 'Admin';
  }

  async doAiChat(): Promise<void> {
    if (!this.aiInput.trim()) { return; }
    const q = this.aiInput.trim();
    this.aiMessages.push({ text: '我: ' + q });
    this.aiInput = '';
    this.aiLoading = true;
    try {
      const res = await ForumApi.aiChat(q);
      if (res.code === 200 && res.data) {
        this.aiMessages.push({
          text: 'AI: ' + res.data.aiReply,
          imageBase64: res.data.imageBase64
        });
      } else {
        this.aiMessages.push({ text: 'AI: ' + res.msg });
      }
    } catch (_e) {
      this.aiMessages.push({ text: 'AI: 网络错误，请重试' });
    }
    this.aiLoading = false;
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
    Column() {
      // 标题栏
      Row() {
        Text('F1 FORUM').fontSize(FONT_XL).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(2)
        Blank()
        Text('+').fontSize(24).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
          .padding({ left: 12, right: 4, top: 4, bottom: 4 })
          .onClick(() => { this.showPublish = true; })
      }
      .width('100%').height(56).padding({ left: 20, right: 20 })
      .backgroundColor(COLOR_BG)
      .border({ width: { bottom: 0.5 }, color: COLOR_BORDER })

      // 发布表单
      if (this.showPublish) {
        Column({ space: 10 }) {
          Text('NEW POST').fontSize(FONT_LG).fontWeight(FontWeight.Bold)
            .fontColor(COLOR_F1_RED).letterSpacing(1)
          TextInput({ placeholder: 'TITLE', text: $$this.pubTitle })
            .height(40).width('100%').fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
            .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3)
            .borderRadius(RADIUS_SM).padding({ left: 10 })
          TextInput({ placeholder: 'CONTENT', text: $$this.pubContent })
            .height(80).width('100%').fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
            .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3)
            .borderRadius(RADIUS_SM).padding({ left: 10, top: 10 })
          Row({ space: 12 }) {
            Button('PUBLISH').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF')
              .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(38).layoutWeight(1)
              .onClick(() => { this.publish(); })
            Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
              .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(38).layoutWeight(1)
              .onClick(() => { this.showPublish = false; })
          }.width('100%')
        }
        .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2)
        .border({ width: 1, color: COLOR_BORDER, radius: RADIUS_MD })
        .margin({ left: 16, right: 16, top: 8 })
      }

      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        // 帖子列表 — 复用 MyApplication2 朋友圈 MomentsItem 布局
        Scroll() {
          Column({ space: 0 }) {
            ForEach(this.posts, (post: PostVO) => {
              Column() {
                Row() {
                  // 头像占位
                  Stack() {
                    Circle().width(42).height(42).fill(avatarColor(post.userName))
                    Text(post.userName.substring(0, 2).toUpperCase())
                      .fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFF')
                  }.width(42).height(42)

                  Column({ space: 4 }) {
                    Text(post.userName)
                      .fontSize(FONT_MD).fontWeight(FontWeight.Medium)
                      .fontColor(COLOR_F1_RED)
                    Text(post.postTitle)
                      .fontSize(FONT_LG).fontWeight(FontWeight.Bold)
                      .fontColor(COLOR_TEXT_PRIMARY).maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(post.postContent)
                      .fontSize(FONT_SM).fontColor(COLOR_TEXT_SECONDARY)
                      .maxLines(3).textOverflow({ overflow: TextOverflow.Ellipsis })
                      .lineHeight(18)

                    // 底部：时间 + 删除
                    Row() {
                      Text(post.postDate || '')
                        .fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                      Blank()
                      Row({ space: 3 }) {
                        Text('💬').fontSize(FONT_SM)
                        if (this.canDelete(post.userId)) {
                          Text('DEL').fontSize(FONT_XS).fontWeight(FontWeight.Bold)
                            .fontColor(COLOR_F1_RED).margin({ left: 8 })
                            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                            .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: 4 })
                            .onClick(() => { this.deletePost(post.postId); })
                        }
                      }
                    }.width('100%').margin({ top: 8 })
                  }
                  .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 14, bottom: 14 })
                .onClick(() => { navigateToForumDetail(this.pageStack, post.postId); })
              }
              Divider().strokeWidth(0.5).color(COLOR_BORDER).margin({ left: 16 })
            })
          }.width('100%')
        }
        .layoutWeight(1).scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(COLOR_BG)

      // ── AI 悬浮按钮 ──
      Button() { Text('AI').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF') }
        .width(48).height(48).borderRadius(24)
        .backgroundColor(COLOR_F1_RED)
        .margin({ right: 16, bottom: 16 })
        .shadow({ radius: 8, color: '#40000000' })
        .onClick(() => { this.aiMessages = []; this.showAiChat = true; })

      // ── AI 对话弹窗 ──
      if (this.showAiChat) {
        Column() {
          // 标题栏
          Row() {
            Text('🤖 F1 AI 助手').fontSize(FONT_LG).fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(1)
            Blank()
            Text('✕').fontSize(FONT_XL).fontColor(COLOR_TEXT_TERTIARY)
              .onClick(() => { this.showAiChat = false; this.aiMessages = []; })
          }.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .backgroundColor(COLOR_SURFACE_2)
          Divider().strokeWidth(0.5).color(COLOR_BORDER)

          // 对话区
          Column() {
            if (this.aiMessages.length === 0) {
              Text('输入 F1 相关问题，获取 AI 解答').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
            }
            ForEach(this.aiMessages, (msg: AiMessageData) => {
              Column() {
                Row() {
                  Text(msg.text).fontSize(FONT_SM)
                    .fontColor(msg.text.startsWith('AI:') ? '#00D2BE' : COLOR_TEXT_PRIMARY)
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .backgroundColor(msg.text.startsWith('AI:') ? '#0A2A1A' : COLOR_SURFACE_3)
                    .borderRadius(RADIUS_SM).width('85%')
                  if (msg.text.startsWith('AI:')) Blank()
                }.width('100%')
                // 显示图片（F1 Agent 生成的图表）
                if (msg.imageBase64) {
                  Image('data:image/png;base64,' + msg.imageBase64)
                    .width('85%').aspectRatio(1.6)
                    .objectFit(ImageFit.Contain)
                    .borderRadius(RADIUS_SM)
                    .margin({ top: 4 })
                }
              }.width('100%').padding({ left: 8, right: 8, top: 4, bottom: 4 })
            })
            if (this.aiLoading) {
              LoadingProgress().width(20).height(20).color(COLOR_F1_RED).margin({ top: 8 })
            }
          }
          .layoutWeight(1).width('100%').padding({ top: 8, bottom: 8 })

          // 输入栏
          Row({ space: 8 }) {
            TextInput({ placeholder: '输入 F1 问题...', text: $$this.aiInput })
              .height(40).layoutWeight(1).fontSize(FONT_SM).fontColor(COLOR_TEXT_PRIMARY)
              .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3)
              .borderRadius(RADIUS_SM).padding({ left: 10 })
            Text('发送').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
              .onClick(() => { if (!this.aiLoading) this.doAiChat(); })
          }.width('100%').padding({ left: 12, right: 12, top: 8, bottom: 12 })
          .backgroundColor(COLOR_SURFACE_2)
        }
        .width('96%').height('75%')
        .backgroundColor(COLOR_BG)
        .borderRadius(RADIUS_MD)
        .border({ width: 1, color: COLOR_BORDER, radius: RADIUS_MD })
        .shadow({ radius: 16, color: '#80000000' })
        .position({ x: '2%', y: '8%' })
      }
    }
    .width('100%').height('100%')
  }
}
