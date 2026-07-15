import { PublicApi } from '../api/PublicApi';
import { RaceInfo } from '../model/RaceModel';
import { navigateToRaceDetail } from './Pagemap';

const COLOR_BG           = '#222232';
const COLOR_SURFACE_2    = '#222232';
const COLOR_F1_RED       = '#F4A58A';
const COLOR_TEXT_PRIMARY  = '#FFFFFF';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_BORDER        = '#222232';
const COLOR_CARD_WHITE    = '#FFFFFF';
const COLOR_TEXT_DARK     = '#1A1A1A';
const RADIUS_SM = 8;
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;
const FONT_XL = 20;

@Component
export struct RaceListView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State races: RaceInfo[] = [];
  @State seasonFilter: string = '2024';
  @State cityFilter: string = '';
  @State isLoading: boolean = true;

  getMonthAbbr(dateStr: string | undefined): string {
    if (!dateStr) return '--';
    const months: string[] = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    const m: number = parseInt(dateStr.substring(5, 7), 10);
    return months[m - 1] || '--';
  }

  getDay(dateStr: string | undefined): string {
    if (!dateStr) return '--';
    return dateStr.substring(8, 10);
  }

  async loadRaces(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getRaces(this.seasonFilter, this.cityFilter || undefined);
      if (res.code === 200 && res.data) {
        this.races = res.data.races || [];
      }
    } finally {
      this.isLoading = false;
    }
  }

  async aboutToAppear(): Promise<void> { await this.loadRaces(); }

  build() {
    Column() {
      // ── 标题栏（内联赛季筛选） ──
      Row() {
        Text('GRAND PRIX')
          .fontSize(FONT_XL).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(2)
        Blank()
        Row({ space: 6 }) {
          Text('SEASON').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(1)
          TextInput({ placeholder: '2024', text: $$this.seasonFilter })
            .width(56).height(30).fontSize(FONT_SM).fontWeight(FontWeight.Bold)
            .fontColor(COLOR_F1_RED).backgroundColor('transparent')
            .borderRadius(0).padding({ left: 4 })
            .onChange(() => { this.loadRaces(); })
        }
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .backgroundColor(COLOR_SURFACE_2)
        .border({ width: 0.5, color: COLOR_BORDER, radius: 6 })
      }
      .width('100%').height(56)
      .padding({ left: 20, right: 20 })
      .backgroundColor(COLOR_BG)
      .border({ width: { bottom: 0.5 }, color: COLOR_BORDER })

      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(32).height(32).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }
        .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.races, (race: RaceInfo) => {
            ListItem() {
              Row() {
                // 日期色块 — 日 + 月
                Column({ space: 0 }) {
                  Text(this.getDay(race.gpDate))
                    .fontSize(20).fontWeight(FontWeight.Bold).fontColor(Color.White)
                  Text(this.getMonthAbbr(race.gpDate))
                    .fontSize(9).fontWeight(FontWeight.Bold).letterSpacing(1)
                    .fontColor('rgba(255,255,255,0.75)')
                }
                .width(50).height(50)
                .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM)
                .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)

                Column({ space: 5 }) {
                  Text(race.gpName)
                    .fontSize(FONT_LG).fontWeight(FontWeight.Medium)
                    .fontColor(COLOR_TEXT_DARK).letterSpacing(0.3)
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row({ space: 8 }) {
                    Text(race.trackCity).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                    Text('·').fontSize(10).fontColor(COLOR_BORDER)
                    Text(`${race.gpLaps} LAPS`).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                    Text('·').fontSize(10).fontColor(COLOR_BORDER)
                    Text(`S${race.gpSeason}`)
                      .fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                  }
                }
                .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 14 })

                Text('›').fontSize(18).fontColor(COLOR_TEXT_TERTIARY).opacity(0.4)
              }
              .width('100%').height(68)
              .padding({ left: 16, right: 16 })
              .backgroundColor(COLOR_CARD_WHITE).borderRadius(RADIUS_SM)
              .onClick(() => { navigateToRaceDetail(this.pageStack, race.gpId); })
            }
          })
        }
        .width('100%').layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .divider({ strokeWidth: 0.5, color: COLOR_BORDER, startMargin: 60 })
      }
    }
    .width('100%').height('100%').backgroundColor(COLOR_BG)
  }
}
