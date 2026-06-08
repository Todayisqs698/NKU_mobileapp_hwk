import { DashboardViewModel, DashboardData } from '../viewmodel/DashboardViewModel';
import { DriverStanding } from '../model/StandingsModel';
import { navigateToDriverDetail, navigateToStandings } from './Pagemap';

// ── Design Tokens: Paddock Premium ──
const COLOR_BG           = '#222232';
const COLOR_SURFACE_2    = '#222232';
const COLOR_SURFACE_3    = '#222232';
const COLOR_F1_RED       = '#F4A58A';
const COLOR_GOLD   = '#FFD600';
const COLOR_SILVER = '#65656B';
const COLOR_BRONZE = '#CD7F32';
const COLOR_TEXT_PRIMARY  = '#FFFFFF';
const COLOR_TEXT_TERTIARY = '#65656B';
const SEASONS: number[] = [2024, 2025, 2026];

function getTeamColor(name: string): string {
  const n = name.toLowerCase();
  if (n.includes('red bull')) return '#1E41FF';
  if (n.includes('mercedes')) return '#00D2BE';
  if (n.includes('ferrari')) return '#DC0000';
  if (n.includes('mclaren')) return '#FF8700';
  if (n.includes('aston')) return '#006F62';
  return COLOR_F1_RED;
}
function teamLogo(name: string): string {
  const n = name.toLowerCase();
  if (n.includes('red bull')) return '🐂'; if (n.includes('mercedes')) return '⭐';
  if (n.includes('ferrari')) return '🐎'; if (n.includes('mclaren')) return '🟠';
  if (n.includes('aston')) return '🟢'; return '🏁';
}
function flagEmoji(nation: string): string {
  const n = nation.toLowerCase();
  if (n.includes('dutch')||n.includes('nether')) return '🇳🇱';
  if (n.includes('british')||n.includes('uk')) return '🇬🇧';
  if (n.includes('mexican')) return '🇲🇽';
  if (n.includes('monégasque')||n.includes('monegasque')||n.includes('monaco')) return '🇲🇨';
  if (n.includes('spanish')) return '🇪🇸'; if (n.includes('australian')) return '🇦🇺';
  if (n.includes('german')) return '🇩🇪'; if (n.includes('new zeal')) return '🇳🇿';
  if (n.includes('brazilian')) return '🇧🇷'; if (n.includes('italian')) return '🇮🇹';
  return '';
}
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;
const FONT_XL = 20;
const RADIUS_SM = 8;

@Component
export struct DashboardView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State data: DashboardData | null = null;
  @State isLoading: boolean = true;
  @State errorMsg: string = '';
  @State season: number = 2024;

  async aboutToAppear(): Promise<void> { this.loadData(); }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      const result = await DashboardViewModel.loadDashboard(this.season);
      if (result) {
        this.data = result;
      } else {
        this.errorMsg = '无法加载数据，请检查网络连接';
      }
    } finally {
      this.isLoading = false;
    }
  }

  getRankColor(rank: number): string {
    if (rank === 1) return COLOR_GOLD;
    if (rank === 2) return COLOR_SILVER;
    if (rank === 3) return COLOR_BRONZE;
    return COLOR_TEXT_TERTIARY;
  }

  build() {
    Column() {
      // ── 标题栏 ──
      Row() {
        Text('F1 STANDINGS')
          .fontSize(FONT_XL).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(2)
        Blank()
        Row({ space: 4 }) {
          ForEach(SEASONS, (y: number) => {
            Text(`${y}`)
              .fontSize(FONT_SM).fontWeight(FontWeight.Bold)
              .fontColor(this.season === y ? '#FFF' : COLOR_TEXT_TERTIARY)
              .backgroundColor(this.season === y ? COLOR_F1_RED : COLOR_SURFACE_3)
              .borderRadius(4).padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .onClick(() => { this.season = y; this.loadData(); })
          })
        }
      }
      .width('100%').height(56)
      .padding({ left: 20, right: 20 })
      .backgroundColor(COLOR_BG)
      .border({ width: { bottom: 0.5 }, color: '#222232' })

      // ── 内容区 ──
      if (this.isLoading) {
        // 骨架屏
        Column({ space: 8 }) {
          ForEach([1, 2, 3, 4, 5], (_: number) => {
            Row() {}
              .width('100%').height(68)
              .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
              .opacity(0.6)
          })
        }
        .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
        .backgroundColor(COLOR_BG)
      } else if (this.errorMsg) {
        Column({ space: 12 }) {
          Text('⚠').fontSize(32).fontColor(COLOR_TEXT_TERTIARY)
          Text(this.errorMsg).fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.data) {
        Scroll() {
          Column({ space: 12 }) {
            Text('DRIVER STANDINGS — TOP 10')
              .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
              .fontColor(COLOR_TEXT_TERTIARY)
              .padding({ left: 20, top: 12 })

            List({ space: 4 }) {
              ForEach(this.data!.driverStandings.slice(0, 10), (item: DriverStanding, index: number) => {
                ListItem() {
                  Row() {
                    Column() {}.width(4).height(50).backgroundColor(getTeamColor(item.teamName)).borderRadius(2)

                    Text(`${index + 1}`)
                      .fontSize(24).fontWeight(FontWeight.Bold)
                      .fontColor(this.getRankColor(index + 1))
                      .width(36).textAlign(TextAlign.End).margin({ left: 10 })

                    Column({ space: 2 }) {
                      Text(item.driverName)
                        .fontSize(15).fontWeight(FontWeight.Medium)
                        .fontColor(COLOR_F1_RED).letterSpacing(0.5)
                      Text(`#${item.driverNum}  ·  ${item.teamName}`)
                        .fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
                    }
                    .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

                    Column({ space: 1 }) {
                      Text(`${item.totalPoints}`)
                        .fontSize(22).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                      Text('PTS')
                        .fontSize(9).letterSpacing(1.5).fontColor(COLOR_TEXT_TERTIARY)
                    }
                    .alignItems(HorizontalAlign.Center).width(56)

                    Text('›').fontSize(20).fontColor(COLOR_TEXT_TERTIARY).opacity(0.4).margin({ left: 8 })
                  }
                  .width('100%').height(68)
                  .padding({ left: 16, right: 16 })
                  .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
                  .onClick(() => { navigateToDriverDetail(this.pageStack, item.driverId); })
                }
              })
            }
            .width('100%').divider({ strokeWidth: 0.5, color: '#222232', startMargin: 56 })

            Row() {
              Text('VIEW FULL STANDINGS →')
                .fontSize(FONT_SM).fontWeight(FontWeight.Bold)
                .fontColor(COLOR_F1_RED).letterSpacing(1)
            }
            .width('100%').height(44).justifyContent(FlexAlign.Center)
            .onClick(() => { navigateToStandings(this.pageStack, this.season); })

            Row() {
              Text('📊 POINTS CHART')
                .fontSize(FONT_SM).fontWeight(FontWeight.Bold)
                .fontColor(COLOR_F1_RED).letterSpacing(1)
            }
            .width('100%').height(44).justifyContent(FlexAlign.Center)
            .onClick(() => { this.pageStack.pushPathByName('ChartView', null); })
          }
          .width('100%')
        }
        .layoutWeight(1).scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(COLOR_BG)
  }
}
