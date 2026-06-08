import { DashboardView } from './DashboardView';
import { RaceListView } from './RaceListView';
import { TeamHubView } from './TeamHubView';
import { ProfileView } from './ProfileView';
import { ForumView } from './ForumView';
import { AuthViewModel } from '../viewmodel/AuthViewModel';

// ── Design Tokens: Paddock Premium ──
const COLOR_BG         = '#222232';
const COLOR_SURFACE_1  = '#222232';
const COLOR_F1_RED     = '#F4A58A';
const COLOR_TEXT_TERTIARY = '#ffa4a4a5';
const FONT_XS = 10;

@Component
export struct MainPage {
  @Consume('pageStack') pageStack: NavPathStack;
  @State currentIndex: number = 0;

  aboutToAppear(): void {
    const user = AuthViewModel.getCurrentUser();
    if (user) {
      this.currentIndex = AuthViewModel.getDefaultTab(user.userRole);
    }
  }

  @Builder TabBuild(title: string, index: number, icon: string) {
    Column({ space: 3 }) {
      if (this.currentIndex === index) {
        Divider().strokeWidth(2).color(COLOR_F1_RED).width(32).margin({ bottom: -2 })
      }
      Text(icon).fontSize(20)
        .opacity(this.currentIndex === index ? 1.0 : 0.3)
      Text(title)
        .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(1.5)
        .fontColor(this.currentIndex === index ? COLOR_F1_RED : COLOR_TEXT_TERTIARY)
    }
    .justifyContent(FlexAlign.Center).height('100%').width('100%')
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
      TabContent() { DashboardView() }
        .tabBar(this.TabBuild('积分榜', 0, '◈'))

      TabContent() { RaceListView() }
        .tabBar(this.TabBuild('赛事', 1, '⏱'))

      TabContent() { TeamHubView() }
        .tabBar(this.TabBuild('管理', 2, '⚙'))

      TabContent() { ForumView() }
        .tabBar(this.TabBuild('论坛', 3, '💬'))

      TabContent() { ProfileView() }
        .tabBar(this.TabBuild('我', 4, '◉'))
    }
    .onChange((index: number) => { this.currentIndex = index; })
    .width('100%').height('100%')
    .barHeight(60)
    .backgroundColor(COLOR_SURFACE_1)
    .scrollable(false)
  }
}
