import { MainPage } from './MainPage';
import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { PublicApi } from '../api/PublicApi';
import { AdminApi } from '../api/AdminApi';
import { RaceInfo, RaceResult } from '../model/RaceModel';
import { DriverVO } from '../model/DriverModel';
import { Team } from '../model/TeamModel';
import { DriverStanding } from '../model/StandingsModel';
import { TeamStanding } from '../model/TeamModel';
import {
  RaceDetailData, TeamDetailData, DriverDetailData, DriverResultItem,
  StandingsPageData, AdminTeamItem, AdminTrackItem, AdminRaceItem
} from '../model/ResponseData';
import { AdminPanelView } from './AdminPanelView';
import { ChartView } from './ChartView';
import { ForumApi } from '../api/ForumApi';
import { PostVO, CommentVO } from '../model/ForumModel';

// ── Route param helpers ──
let _pendingRaceId: number = 0;
let _pendingTeamId: number = 0;
let _pendingDriverId: number = 0;
let _standingsSeason: number = 2024;
let _pendingForumPostId: number = 0;

export function navigateToForumDetail(stack: NavPathStack, postId: number): void {
  _pendingForumPostId = postId;
  stack.pushPathByName('ForumDetail', null);
}

export function navigateToStandings(stack: NavPathStack, season: number): void {
  _standingsSeason = season;
  stack.pushPathByName('StandingsPage', null);
}

export function navigateToRaceDetail(stack: NavPathStack, gpId: number): void {
  _pendingRaceId = gpId;
  stack.pushPathByName('RaceDetail', null);
}
export function navigateToTeamDetail(stack: NavPathStack, teamId: number): void {
  _pendingTeamId = teamId;
  stack.pushPathByName('TeamDetail', null);
}
export function navigateToDriverDetail(stack: NavPathStack, driverId: number): void {
  _pendingDriverId = driverId;
  stack.pushPathByName('DriverDetail', null);
}

const ADMIN_TABS: string[] = ['teams', 'tracks', 'races'];

// ── 通用返回条 @Builder ──
@Builder
function BackBar(title: string, stack: NavPathStack) {
  Row() {
    Text('←')
      .fontSize(20).fontColor(COLOR_F1_RED).fontWeight(FontWeight.Bold)
      .padding({ left: 4, right: 12, top: 8, bottom: 8 })
      .onClick(() => { stack.pop(); })
    Text(title)
      .fontSize(FONT_LG).fontWeight(FontWeight.Bold)
      .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(1.5)
    Blank()
  }
  .width('100%').height(48)
  .backgroundColor(COLOR_BG)
}

// ── Design Tokens: Paddock Premium ──
const COLOR_BG           = '#222232';
const COLOR_SURFACE_1    = '#222232';
const COLOR_SURFACE_2    = '#222232';
const COLOR_SURFACE_3    = '#222232';
const COLOR_F1_RED       = '#F4A58A';
const COLOR_F1_RED_DIM   = '#1A0600';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_GOLD   = '#FFD600';
const COLOR_SILVER = '#65656B';
const COLOR_BRONZE = '#CD7F32';
const COLOR_TEXT_PRIMARY  = '#FFFFFF';
const COLOR_TEXT_SECONDARY = '#65656B';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_BORDER        = '#222232';
const RADIUS_SM  = 8;
const RADIUS_MD  = 12;
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;
const FONT_XL = 20;
const FONT_2XL = 24;

// ── 车队代表色映射 ──
function teamColor(name: string): string {
  const n = name.toLowerCase();
  if (n.includes('red bull')) return '#1E41FF';
  if (n.includes('mercedes')) return '#00D2BE';
  if (n.includes('ferrari')) return '#DC0000';
  if (n.includes('mclaren')) return '#FF8700';
  if (n.includes('aston')) return '#006F62';
  return COLOR_F1_RED;
}

// ── 车队 Logo + 国旗 ──
// 车队 ID → 本地 Logo (team1.png~team5.png)
function teamLogoRes(teamId: number): Resource {
  if (teamId === 1) return $r('app.media.team1');
  if (teamId === 2) return $r('app.media.team2');
  if (teamId === 3) return $r('app.media.team3');
  if (teamId === 4) return $r('app.media.team4');
  if (teamId === 5) return $r('app.media.team5');
  return $r('app.media.team1');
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

function avatarColor(name: string): string {
  const colors: string[] = ['#F4A58A','#1E41FF','#00D2BE','#FF8700','#006F62','#DC0000','#7B2D8E','#F0A500'];
  let hash = 0;
  for (let i = 0; i < name.length; i++) { hash = name.charCodeAt(i) + ((hash << 5) - hash); }
  return colors[Math.abs(hash) % colors.length];
}

function rankColor(rank: number): string {
  if (rank === 1) return COLOR_GOLD;
  if (rank === 2) return COLOR_SILVER;
  if (rank === 3) return COLOR_BRONZE;
  return COLOR_TEXT_SECONDARY;
}

// ═══════════════════════════════════════════════════════════════════
// 1. MainPage Builder
// ═══════════════════════════════════════════════════════════════════
@Builder
export function MainPageBuilder() {
  NavDestination() {
    MainPage()
  }
  .hideTitleBar(true)
}

// ═══════════════════════════════════════════════════════════════════
// 2. RaceDetail Builder
// ═══════════════════════════════════════════════════════════════════
@Component
struct RaceDetailComponent {
  @Consume('pageStack') pageStack: NavPathStack;
  @State race: RaceInfo | undefined = undefined;
  @State results: RaceResult[] = [];
  @State isLoading: boolean = true;
  gpId: number = _pendingRaceId;


  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getRaceById(this.gpId);
      if (res.code === 200 && res.data) {
        const data: RaceDetailData = res.data;
        this.race = data.race || undefined;
        this.results = data.results || [];
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        BackBar('RACE DETAIL', this.pageStack)
        if (this.isLoading) {
          Column({ space: 14 }) {
            LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
            Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
          }
          .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else if (this.race != null) {
          Scroll() {
            Column({ space: 16 }) {
              Column({ space: 8 }) {
                Text(this.race!.gpName)
                  .fontSize(FONT_2XL).fontWeight(FontWeight.Bold)
                  .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(1)
                Row({ space: 12 }) {
                  Text(this.race!.trackCity).fontSize(13).fontColor(COLOR_TEXT_SECONDARY)
                  Text('·').fontColor(COLOR_BORDER)
                  Text(this.race!.gpDate).fontSize(13).fontColor(COLOR_TEXT_SECONDARY)
                  Text('·').fontColor(COLOR_BORDER)
                  Text(`${this.race!.gpLaps} LAPS`)
                    .fontSize(13).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                }
              }
              .width('100%').alignItems(HorizontalAlign.Start)
              .padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
              .border({ width: { top: 3, left: 0, right: 0, bottom: 0 }, color: COLOR_F1_RED, radius: RADIUS_MD })

              Text('RACE RESULTS')
                .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
                .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4 })

              List({ space: 4 }) {
                ForEach(this.results, (item: RaceResult, index: number) => {
                  ListItem() {
                    Row() {
                      Text(`P${index + 1}`)
                        .fontSize(FONT_LG).fontWeight(FontWeight.Bold)
                        .fontColor(rankColor(index + 1)).width(40)

                      Column({ space: 2 }) {
                        Text(item.driverName)
                          .fontSize(15).fontWeight(FontWeight.Medium).fontColor(COLOR_TEXT_PRIMARY)
                        Text(`#${item.driverNum}  ${item.teamName}`)
                          .fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
                      }
                      .alignItems(HorizontalAlign.Start).layoutWeight(1)

                      Column({ space: 1 }) {
                        Text(`${item.resultPoints}`)
                          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                        Text('PTS').fontSize(9).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(1)
                      }
                      .alignItems(HorizontalAlign.Center).width(48)

                      if (item.fastestLap) {
                        Text('⏱').fontSize(14).fontColor(COLOR_F1_RED).margin({ left: 4 })
                      }
                    }
                    .width('100%').height(56)
                    .padding({ left: 12, right: 12 })
                    .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
                  }
                })
              }.width('100%')
            }
            .width('100%').padding({ left: 16, right: 16, top: 16, bottom: 24 })
          }
          .width('100%').layoutWeight(1)
        } else {
          Column({ space: 12 }) {
            Text('NO DATA').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(2)
          }
          .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        }
      }
      .width('100%').height('100%').backgroundColor(COLOR_BG)
    }
    .hideTitleBar(true)
    .onAppear(() => { if (this.gpId > 0) { this.load(); } })
  }
}

@Builder
export function RaceDetailBuilder() {
  RaceDetailComponent()
}

// ═══════════════════════════════════════════════════════════════════
// 3. TeamDetail Builder
// ═══════════════════════════════════════════════════════════════════
@Component
struct TeamDetailComponent {
  @Consume('pageStack') pageStack: NavPathStack;
  @State team: Team | undefined = undefined;
  @State drivers: DriverVO[] = [];
  @State isLoading: boolean = true;
  teamId: number = _pendingTeamId;

  aboutToAppear(): void { if (this.teamId > 0) { this.load(); } }

  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getTeamById(this.teamId);
      if (res.code === 200 && res.data) {
        const data: TeamDetailData = res.data;
        this.team = data.team || undefined;
        this.drivers = data.drivers || [];
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG).justifyContent(FlexAlign.Center)
      } else if (this.team != null) {
        Scroll() {
          Column({ space: 16 }) {
            Column({ space: 6 }) {
              Image(teamLogoRes(this.team!.teamId)).width(48).height(48).objectFit(ImageFit.Contain).margin({bottom:8})
              Text(this.team!.teamName)
                .fontSize(FONT_2XL).fontWeight(FontWeight.Bold)
                .fontColor(COLOR_TEXT_PRIMARY).letterSpacing(1)
              Text(`Team Principal: ${this.team!.teamLeader}`)
                .fontSize(13).fontColor(COLOR_TEXT_SECONDARY)
              Text(`HQ: ${this.team!.teamAddress}`)
                .fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
            }
            .width('100%').alignItems(HorizontalAlign.Start)
            .padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
            .border({ width: { top: 3, left: 0, right: 0, bottom: 0 }, color: teamColor(this.team!.teamName), radius: RADIUS_MD })

            Text('DRIVERS')
              .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
              .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4 })

            List({ space: 4 }) {
              ForEach(this.drivers, (d: DriverVO) => {
                ListItem() {
                  Row() {
                    Column() {}.width(4).height(44).backgroundColor(teamColor(d.teamName)).borderRadius(2)

                    Column({ space: 2 }) {
                      Text(d.driverName)
                        .fontSize(FONT_LG).fontWeight(FontWeight.Medium).fontColor(COLOR_TEXT_PRIMARY)
                      Text(`#${d.driverNum}  ${d.driverNation}  ${d.driverType}`)
                        .fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
                    }
                    .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })
                    Text('›').fontSize(18).fontColor(COLOR_TEXT_TERTIARY).opacity(0.4)
                  }
                  .width('100%').height(56)
                  .padding({ left: 12, right: 16 })
                  .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
                  .onClick(() => { navigateToDriverDetail(this.pageStack, d.driverId); })
                }
              })
            }.width('100%')
          }
          .width('100%').padding({ left: 16, right: 16, top: 16, bottom: 24 })
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG)
      } else {
        Column({ space: 12 }) {
          Text('NO DATA').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(2)
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG).justifyContent(FlexAlign.Center)
      }
    }
    .title(this.team != null ? this.team!.teamName : 'TEAM DETAIL')
    .backgroundColor(COLOR_BG)
    .onAppear(() => { if (this.teamId > 0) { this.load(); } })
  }
}

@Builder
export function TeamDetailBuilder() {
  TeamDetailComponent()
}

// ═══════════════════════════════════════════════════════════════════
// 4. DriverDetail Builder
// ═══════════════════════════════════════════════════════════════════
@Component
struct DriverDetailComponent {
  @Consume('pageStack') pageStack: NavPathStack;
  @State driver: DriverVO | undefined = undefined;
  @State results: DriverResultItem[] = [];
  @State isLoading: boolean = true;
  driverId: number = _pendingDriverId;

  aboutToAppear(): void { if (this.driverId > 0) { this.load(); } }

  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getDriverById(this.driverId);
      if (res.code === 200 && res.data) {
        const data: DriverDetailData = res.data;
        this.driver = data.driver || undefined;
        this.results = data.results || [];
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG).justifyContent(FlexAlign.Center)
      } else if (this.driver != null) {
        Scroll() {
          Column({ space: 16 }) {
            Column({ space: 6 }) {
              Row() {
                Text(`${this.driver!.driverName}`)
                  .fontSize(FONT_2XL).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY)
                Blank()
                Text(`#${this.driver!.driverNum}`)
                  .fontSize(32).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
              }.width('100%')

              Row({ space: 12 }) {
                Text(`${flagEmoji(this.driver!.driverNation)} ${this.driver!.driverNation}`).fontSize(13).fontColor(COLOR_TEXT_SECONDARY)
                Text(`Age ${this.driver!.driverAge}`).fontSize(13).fontColor(COLOR_TEXT_SECONDARY)
                Text(this.driver!.driverType)
                  .fontSize(13).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
              }

              Divider().color(COLOR_BORDER).strokeWidth(0.5)

              Row({ space: 16 }) {
                Text(`Team: ${this.driver!.teamName}`).fontSize(13).fontColor(COLOR_TEXT_PRIMARY)
                if (this.driver!.driverSalary) {
                  Text(`Salary: ${this.driver!.driverSalary}M`).fontSize(13).fontColor(COLOR_TEXT_TERTIARY)
                }
              }
            }
            .width('100%').padding(16)
            .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
            .border({ width: { top: 3, left: 0, right: 0, bottom: 0 }, color: COLOR_F1_RED, radius: RADIUS_MD })

            if (this.results.length > 0) {
              Text('RACE HISTORY')
                .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
                .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4 })

              List({ space: 4 }) {
                ForEach(this.results, (result: DriverResultItem) => {
                  ListItem() {
                    Row() {
                      Text(`P${result.resultRank}`)
                        .fontSize(FONT_MD).fontWeight(FontWeight.Bold)
                        .fontColor(rankColor(result.resultRank)).width(36)

                      Column({ space: 2 }) {
                        Text(`${result.gpName}`).fontSize(13).fontColor(COLOR_TEXT_PRIMARY)
                        Text(`${result.gpDate}`).fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
                      }
                      .alignItems(HorizontalAlign.Start).layoutWeight(1)

                      Text(`${result.resultPoints} PTS`)
                        .fontSize(FONT_MD).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                    }
                    .width('100%').height(48)
                    .padding({ left: 12, right: 12 })
                    .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
                  }
                })
              }.width('100%')
            }
          }
          .width('100%').padding({ left: 16, right: 16, top: 16, bottom: 24 })
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG)
      } else {
        Column({ space: 12 }) {
          Text('NO DATA').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY).letterSpacing(2)
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG).justifyContent(FlexAlign.Center)
      }
    }
    .title(this.driver != null ? `#${this.driver!.driverNum} ${this.driver!.driverName}` : 'DRIVER DETAIL')
    .backgroundColor(COLOR_BG)
    .onAppear(() => { if (this.driverId > 0) { this.load(); } })
  }
}

@Builder
export function DriverDetailBuilder() {
  DriverDetailComponent()
}

// ═══════════════════════════════════════════════════════════════════
// 5. StandingsPage Builder
// ═══════════════════════════════════════════════════════════════════
@Component
struct StandingsPageComponent {
  @Consume('pageStack') pageStack: NavPathStack;
  @State driverStandings: DriverStanding[] = [];
  @State teamStandings: TeamStanding[] = [];
  @State isLoading: boolean = true;
  @State season: number = _standingsSeason;
  @State nationFilter: string = '';
  @State numFilter: string = '';

  aboutToAppear(): void { this.season = _standingsSeason; this.load(); }

  getFilteredDrivers(): DriverStanding[] {
    let result: DriverStanding[] = this.driverStandings;
    if (this.nationFilter) {
      const n: string = this.nationFilter.toLowerCase();
      result = result.filter((d: DriverStanding) => d.driverNation.toLowerCase().includes(n));
    }
    if (this.numFilter) {
      const num: number = parseInt(this.numFilter);
      if (!isNaN(num)) { result = result.filter((d: DriverStanding) => d.driverNum === num); }
    }
    return result;
  }

  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const res = await PublicApi.getStandings(this.season);
      if (res.code === 200 && res.data) {
        const data: StandingsPageData = res.data;
        this.driverStandings = data.driverStandings || [];
        this.teamStandings = data.teamStandings || [];
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    NavDestination() {
      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG).justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 16 }) {
            // 筛选栏
            Row({ space: 8 }) {
              TextInput({ placeholder: 'NATION', text: $$this.nationFilter })
                .width(100).height(32).fontSize(FONT_XS).fontColor(COLOR_TEXT_PRIMARY)
                .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_2)
                .borderRadius(6).padding({ left: 8, right: 8 })
              TextInput({ placeholder: 'CAR #', text: $$this.numFilter })
                .width(72).height(32).fontSize(FONT_XS).fontColor(COLOR_TEXT_PRIMARY)
                .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_2)
                .borderRadius(6).padding({ left: 8, right: 8 })
              Text(`${this.getFilteredDrivers().length}/${this.driverStandings.length}`)
                .fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
              Blank()
              Text('📊 CHART').fontSize(FONT_XS).fontWeight(FontWeight.Bold)
                .fontColor(COLOR_F1_RED).letterSpacing(1)
                .padding({left:8,right:8,top:4,bottom:4})
                .border({width:1,color:COLOR_F1_RED,radius:4})
                .onClick(()=>{this.pageStack.pushPathByName('ChartView',null)})
            }
            .width('100%').padding({ left: 4, bottom: 4 })

            Text('DRIVER STANDINGS')
              .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
              .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4 })

            List({ space: 3 }) {
              ForEach(this.getFilteredDrivers(), (item: DriverStanding, index: number) => {
                ListItem() {
                  Row() {
                    Column() {}.width(4).height(40).backgroundColor(teamColor(item.teamName)).borderRadius(2)
                    Text(`${index + 1}`)
                      .fontSize(18).fontWeight(FontWeight.Bold)
                      .fontColor(rankColor(index + 1)).width(32).margin({ left: 8 })
                    Column({ space: 1 }) {
                      Text(item.driverName).fontSize(FONT_MD).fontColor(COLOR_F1_RED)
                      Text(`#${item.driverNum}  ${item.teamName}`)
                        .fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
                    }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                    Column({ space: 1 }) {
                      Text(`${item.totalPoints}`).fontSize(18).fontWeight(FontWeight.Bold)
                        .fontColor(COLOR_F1_RED)
                      Text(`${item.wins} wins`).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                    }.alignItems(HorizontalAlign.Center).width(56)
                  }
                  .width('100%').height(52)
                  .padding({ left: 8, right: 12 })
                  .backgroundColor(COLOR_SURFACE_2).borderRadius(6)
                }
              })
            }.width('100%')

            Text('CONSTRUCTOR STANDINGS')
              .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
              .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4, top: 12 })

            List({ space: 3 }) {
              ForEach(this.teamStandings, (item: TeamStanding, index: number) => {
                ListItem() {
                  Row() {
                    Column() {}.width(4).height(36).backgroundColor(teamColor(item.teamName)).borderRadius(2)
                    Text(`${index + 1}`).fontSize(18).fontWeight(FontWeight.Bold)
                      .fontColor(rankColor(index + 1)).width(32).margin({ left: 8 })
                    Text(`${item.teamName}`).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY).layoutWeight(1)
                    Text(`${item.totalPoints} PTS`).fontSize(FONT_LG).fontWeight(FontWeight.Bold)
                      .fontColor(COLOR_F1_RED)
                  }
                  .width('100%').height(44)
                  .padding({ left: 8, right: 12 })
                  .backgroundColor(COLOR_SURFACE_2).borderRadius(6)
                }
              })
            }.width('100%')
          }
          .width('100%').padding({ left: 16, right: 16, top: 16, bottom: 24 })
        }
        .width('100%').height('100%').backgroundColor(COLOR_BG)
      }
    }
    .title('CHAMPIONSHIP STANDINGS')
    .backgroundColor(COLOR_BG)
    .onAppear(() => { this.load(); })
  }
}

@Builder
export function StandingsPageBuilder() {
  StandingsPageComponent()
}
// ═══════════════════════════════════════════════════════════════════
// 7. ForumDetail Builder — 帖子详情 + 评论
// ═══════════════════════════════════════════════════════════════════
@Component
struct ForumDetailComponent {
  @Consume('pageStack') pageStack: NavPathStack;
  @State post: PostVO | undefined = undefined;
  @State comments: CommentVO[] = [];
  @State isLoading: boolean = true;
  @State replyText: string = '';
  postId: number = _pendingForumPostId;

  aboutToAppear(): void { this.postId = _pendingForumPostId; this.load(); }

  async load(): Promise<void> {
    this.isLoading = true;
    try {
      const pRes = await ForumApi.getPosts();
      if (pRes.code === 200 && pRes.data) {
        const found = (pRes.data as PostVO[]).find((p: PostVO) => p.postId === this.postId);
        if (found) this.post = found;
      }
      const cRes = await ForumApi.getComments(this.postId);
      if (cRes.code === 200 && cRes.data) this.comments = cRes.data as CommentVO[];
    } finally { this.isLoading = false; }
  }

  async addReply(): Promise<void> {
    if (!this.replyText) return;
    await ForumApi.addComment(this.postId, this.replyText);
    this.replyText = '';
    this.load();
  }

  canDelete(ownerId: number): boolean {
    const u = AuthViewModel.getCurrentUser();
    if (!u) return false;
    return u.userId === ownerId || u.userRole === 'Admin';
  }

  async deleteComment(id: number): Promise<void> {
    await ForumApi.deleteComment(id);
    this.load();
  }

  build() {
    NavDestination() {
      Column() {
        BackBar('POST', this.pageStack)
        if (this.isLoading) {
          Column({ space: 14 }) {
            LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
            Text('LOADING').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
          }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
        } else if (this.post != null) {
          Scroll() {
            Column({ space: 12 }) {
              // 帖子内容
              Column({ space: 8 }) {
                Text(this.post!.postTitle)
                  .fontSize(FONT_2XL).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY)
                Row() {
                  Text(this.post!.userName).fontSize(FONT_SM).fontColor(COLOR_F1_RED).fontWeight(FontWeight.Bold)
                  Blank()
                  Text(this.post!.postDate || '').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                }.width('100%')
                Divider().color(COLOR_BORDER).strokeWidth(0.5)
                Text(this.post!.postContent)
                  .fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY).lineHeight(20)
              }
              .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)

              // 评论区
              Text(`COMMENTS (${this.comments.length})`)
                .fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2)
                .fontColor(COLOR_TEXT_TERTIARY).padding({ left: 4 })

              ForEach(this.comments, (c: CommentVO) => {
                Row() {
                  Stack() {
                    Circle().width(32).height(32).fill(avatarColor(c.userName))
                    Text(c.userName.substring(0, 1).toUpperCase())
                      .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#FFF')
                  }.width(32).height(32)

                  Column({ space: 2 }) {
                    Text(c.userName).fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                    Text(c.commentContent).fontSize(FONT_SM).fontColor(COLOR_TEXT_PRIMARY)
                    Text(c.commentDate || '').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 10 })
                  if (this.canDelete(c.userId)) {
                    Text('✕').fontSize(FONT_SM).fontColor(COLOR_F1_RED).padding(6)
                      .onClick(() => { this.deleteComment(c.commentId); })
                  }
                }
                .width('100%').padding({ left: 16, right: 8, top: 10, bottom: 10 })
                .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
              })

              // 输入框
              Row({ space: 8 }) {
                TextInput({ placeholder: 'Add comment...', text: $$this.replyText })
                  .height(38).layoutWeight(1).fontSize(FONT_SM).fontColor(COLOR_TEXT_PRIMARY)
                  .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3)
                  .borderRadius(RADIUS_SM).padding({ left: 10 })
                Text('SEND').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
                  .onClick(() => { this.addReply(); })
              }.width('100%').margin({ top: 8 })
            }
            .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 24 })
          }.width('100%').layoutWeight(1)
        }
      }
      .width('100%').height('100%').backgroundColor(COLOR_BG)
    }
    .hideTitleBar(true)
  }
}

@Builder
export function ForumDetailBuilder() {
  ForumDetailComponent()
}

// ═══════════════════════════════════════════════════════════════════
// 8. ChartView Builder — 积分数据可视化图表
// ═══════════════════════════════════════════════════════════════════
@Builder
export function ChartViewBuilder() {
  NavDestination() {
    ChartView()
  }
  .hideTitleBar(true)
}

// ═══════════════════════════════════════════════════════════════════
// 6. AdminPanel Builder
// ═══════════════════════════════════════════════════════════════════
@Builder
export function AdminPanelBuilder() {
  NavDestination() {
    AdminPanelView()
  }
  .hideTitleBar(true)
}
