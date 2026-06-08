import { PublicApi } from '../api/PublicApi';
import { DriverStanding } from '../model/StandingsModel';
import { TeamStanding } from '../model/TeamModel';
import { StandingsPageData } from '../model/ResponseData';

const COLOR_BG = '#222232';
const COLOR_F1_RED = '#F4A58A';
const COLOR_GOLD = '#FFD600';
const COLOR_TEXT_PRIMARY = '#FFFFFF';
const COLOR_TEXT_TERTIARY = '#65656B';
const RADIUS_SM = 6;
const FONT_XS = 10; const FONT_SM = 12; const FONT_MD = 14;

const SEASONS: number[] = [2024, 2025, 2026];

// 车队代表色
function teamColor(name: string): string {
  const n = name.toLowerCase();
  if (n.includes('red bull')) return '#1E41FF';
  if (n.includes('mercedes')) return '#00D2BE';
  if (n.includes('ferrari')) return '#DC0000';
  if (n.includes('mclaren')) return '#FF8700';
  if (n.includes('aston')) return '#006F62';
  return '#F4A58A';
}

@Component
export struct ChartView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State driverStandings: DriverStanding[] = [];
  @State teamStandings: TeamStanding[] = [];
  @State isLoading: boolean = true;
  @State chartMode: string = 'drivers';
  @State season: number = 2024;

  async aboutToAppear(): Promise<void> { await this.load(); }

  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getStandings(this.season);
      if (res.code === 200 && res.data) {
        const d: StandingsPageData = res.data as StandingsPageData;
        this.driverStandings = (d.driverStandings || []).filter((s: DriverStanding) => s.totalPoints > 0 && s.racesCount > 0);
        this.teamStandings = d.teamStandings || [];
      }
    } finally { this.isLoading = false; }
  }

  maxPoints(): number {
    const list = this.chartMode === 'drivers' ? this.driverStandings : this.teamStandings;
    if (list.length === 0) return 100;
    let max = 0;
    for (let i = 0; i < list.length; i++) {
      const pts = this.chartMode === 'drivers'
        ? this.driverStandings[i].totalPoints
        : (list[i] as TeamStanding).totalPoints;
      if (pts > max) max = pts;
    }
    return max + 10;
  }

  barColor(idx: number, name?: string): string {
    if (this.chartMode === 'teams' && name) return teamColor(name);
    const colors: string[] = ['#F4A58A','#FFD600','#00D2BE','#1E41FF','#DC0000','#FF8700','#006F62','#7B2D8E','#F0A500','#C4C4C8','#FF6B6B','#00D04A'];
    return colors[idx % colors.length];
  }

  shortName(name: string): string {
    const parts = name.split(' ');
    return parts.length > 1 ? parts[parts.length - 1] : name;
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('← CHART').fontSize(FONT_MD).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_F1_RED).letterSpacing(1)
          .onClick(() => { this.pageStack.pop(); })
        Blank()
        // 年份切换
        ForEach(SEASONS, (y: number) => {
          Text(`${y}`).fontSize(FONT_XS).fontWeight(this.season===y?FontWeight.Bold:FontWeight.Normal)
            .fontColor(this.season===y?COLOR_F1_RED:COLOR_TEXT_TERTIARY)
            .padding({left:6,right:6,top:3,bottom:3})
            .border({width:1,color:this.season===y?COLOR_F1_RED:'transparent',radius:3})
            .onClick(()=>{this.season=y;this.load()})
        })
        Text('|').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY).margin({left:4,right:4})
        Text('DRV').fontSize(FONT_XS).fontWeight(this.chartMode==='drivers'?FontWeight.Bold:FontWeight.Normal)
          .fontColor(this.chartMode==='drivers'?COLOR_F1_RED:COLOR_TEXT_TERTIARY)
          .padding({left:6,right:6,top:3,bottom:3})
          .border({width:1,color:this.chartMode==='drivers'?COLOR_F1_RED:'transparent',radius:3})
          .onClick(()=>{this.chartMode='drivers'})
        Text('TM').fontSize(FONT_XS).fontWeight(this.chartMode==='teams'?FontWeight.Bold:FontWeight.Normal)
          .fontColor(this.chartMode==='teams'?COLOR_F1_RED:COLOR_TEXT_TERTIARY)
          .padding({left:6,right:6,top:3,bottom:3})
          .border({width:1,color:this.chartMode==='teams'?COLOR_F1_RED:'transparent',radius:3})
          .onClick(()=>{this.chartMode='teams'})
      }.width('100%').height(48).padding({left:16,right:16}).backgroundColor(COLOR_BG)

      if (this.isLoading) {
        Column({space:14}){LoadingProgress().width(28).height(28).color(COLOR_F1_RED);Text('LOADING').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)}
          .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Column() {
          // Y轴参考线
          Row() { Text(`${this.maxPoints()}`).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY).margin({left:4}); Blank() }
            .width('100%').padding({bottom:2})
          Divider().strokeWidth(0.5).color('#65656B').opacity(0.3).margin({left:32})

          // 柱状图 — 横向滚动
          Scroll() {
            Row({space:2}) {
              if (this.chartMode === 'drivers') {
                ForEach(this.driverStandings, (d:DriverStanding, idx:number) => {
                  this.vertBar(this.shortName(d.driverName), d.totalPoints, idx, d.teamName)
                })
              } else {
                ForEach(this.teamStandings, (t:TeamStanding, idx:number) => {
                  this.vertBar(t.teamName.substring(0,4).toUpperCase(), t.totalPoints, idx, t.teamName)
                })
              }
            }.height(200).alignItems(VerticalAlign.Bottom).padding({left:6,right:6})
          }.layoutWeight(1).scrollBar(BarState.Off)
        }.width('100%').layoutWeight(1)
      }
    }.width('100%').height('100%').backgroundColor(COLOR_BG)
  }

  @Builder vertBar(label: string, points: number, idx: number, teamName?: string) {
    Column({space:2}) {
      Text(`${points}`).fontSize(7).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY)
      Column(){}.width(16).height(Math.max((points / this.maxPoints()) * 170, 5))
        .backgroundColor(this.barColor(idx, teamName)).borderRadius({topLeft:3,topRight:3})
      Text(label).fontSize(7).fontColor(COLOR_TEXT_TERTIARY).maxLines(1).width(30)
        .textAlign(TextAlign.Center).textOverflow({overflow:TextOverflow.Ellipsis})
    }.alignItems(HorizontalAlign.Center)
  }
}
