import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { PublicApi } from '../api/PublicApi';
import { StewardApi } from '../api/StewardApi';
import { Team } from '../model/TeamModel';
import { DriverVO } from '../model/DriverModel';
import { StewardDashboardData } from '../model/ResponseData';
import { navigateToTeamDetail } from './Pagemap';
import { promptAction } from '@kit.ArkUI';

const COLOR_BG = '#222232';
const COLOR_SURFACE_2 = '#222232';
const COLOR_SURFACE_3 = '#222232';
const COLOR_F1_RED = '#F4A58A';
const COLOR_F1_RED_DIM = '#1A0600';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_GOLD = '#FFD600';
const COLOR_GREEN = '#00D04A';
const COLOR_TEXT_PRIMARY = '#FFFFFF';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_TEAM_CARD    = '#FFFFFF';
const COLOR_TEXT_DARK    = '#1A1A1A';
const COLOR_BORDER = '#222232';
const RADIUS_SM = 8; const RADIUS_MD = 12;
const FONT_XS = 10; const FONT_SM = 12; const FONT_MD = 14; const FONT_LG = 16; const FONT_XL = 20;

// ── 车队 ──
function teamColor(n: string): string {
  const l = n.toLowerCase();
  if (l.includes('red bull')) return '#1E41FF';
  if (l.includes('mercedes')) return '#00D2BE';
  if (l.includes('ferrari')) return '#DC0000';
  if (l.includes('mclaren')) return '#FF8700';
  if (l.includes('aston')) return '#006F62';
  return COLOR_F1_RED;
}
// 车队 ID → 本地 Logo 图片 (team1.png ~ team5.png)
function teamLogoRes(teamId: number, teamName: string): Resource {
  const n = teamName.toLowerCase();
  if (teamId === 1 || n.includes('red bull')) return $r('app.media.team1');
  if (teamId === 2 || n.includes('mercedes')) return $r('app.media.team2');
  if (teamId === 3 || n.includes('ferrari')) return $r('app.media.team3');
  if (teamId === 4 || n.includes('mclaren')) return $r('app.media.team4');
  if (teamId === 5 || n.includes('aston')) return $r('app.media.team5');
  return $r('app.media.team1');
}

// ── 国旗 ──
function flag(n: string): string {
  const l = n.toLowerCase();
  if (l.includes('dutch')||l.includes('nether')) return '🇳🇱';
  if (l.includes('british')||l.includes('uk')) return '🇬🇧';
  if (l.includes('mexican')) return '🇲🇽';
  if (l.includes('monégasque')||l.includes('monegasque')||l.includes('monaco')) return '🇲🇨';
  if (l.includes('spanish')) return '🇪🇸';
  if (l.includes('australian')) return '🇦🇺';
  if (l.includes('german')) return '🇩🇪';
  if (l.includes('new zeal')) return '🇳🇿';
  if (l.includes('brazilian')) return '🇧🇷'; if (l.includes('italian')) return '🇮🇹';
  return '';
}

interface SignFormData { name: string; num: string; nation: string; age: string; driverType: string; salary: string; testHours: string }
interface SignDriverBody { name: string; num: number; nation: string; age: number; driverType: string; salary?: number; testHours?: number }

@Component
export struct TeamHubView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State teams: Team[] = []; @State drivers: DriverVO[] = [];
  @State isLoading: boolean = true; @State userRole: string = ''; @State userName: string = '';
  @State teamId: number | null = null; @State teamName: string = '';
  @State showSignForm: boolean = false;
  @State sf: SignFormData = { name: '', num: '', nation: '', age: '', driverType: 'fulltime', salary: '', testHours: '' };

  async aboutToAppear(): Promise<void> {
    const u = AuthViewModel.getCurrentUser();
    if (u) { this.userRole = u.userRole; this.userName = u.userName; this.teamId = u.teamId; }
    this.isLoading = true;
    try {
      if (this.userRole === 'Steward') { await this.loadSteward(); }
      else { const r = await PublicApi.getTeams(2024); if (r.code===200&&r.data) this.teams = r.data.teams||[]; }
    } finally { this.isLoading = false; }
  }

  async loadSteward(): Promise<void> {
    const r = await StewardApi.dashboard();
    if (r.code===200&&r.data) { const d = r.data as StewardDashboardData; this.teamName = d.teamName||''; this.drivers = d.drivers||[]; }
  }

  async sign(): Promise<void> {
    if (!this.sf.name||!this.sf.num||!this.sf.nation||!this.sf.age) { promptAction.showToast({message:'请填写必填字段',duration:1500}); return; }
    const b: SignDriverBody = { name:this.sf.name, num:parseInt(this.sf.num), nation:this.sf.nation, age:parseInt(this.sf.age), driverType:this.sf.driverType };
    if (this.sf.driverType==='fulltime'&&this.sf.salary) b.salary=parseFloat(this.sf.salary);
    if (this.sf.driverType==='reserve'&&this.sf.testHours) b.testHours=parseFloat(this.sf.testHours);
    const r = await StewardApi.addDriver(b); promptAction.showToast({message:r.msg,duration:2000});
    this.showSignForm=false; this.sf={name:'',num:'',nation:'',age:'',driverType:'fulltime',salary:'',testHours:''}; this.loadSteward();
  }

  async release(id: number): Promise<void> {
    const r = await StewardApi.deleteDriver(id); promptAction.showToast({message:r.msg,duration:1500}); this.loadSteward();
  }

  build() {
    Column() {
      Row() {
        Text(this.userRole==='Admin'?'ADMIN PANEL':this.userRole==='Steward'?'MY TEAM':'TEAMS').fontSize(FONT_XL).fontWeight(FontWeight.Bold).fontColor(COLOR_TEXT_PRIMARY).letterSpacing(2)
        Blank()
        Text(this.userRole.toUpperCase()).fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(1.5).fontColor(this.userRole==='Admin'?COLOR_F1_RED:this.userRole==='Steward'?COLOR_GOLD:COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_2).border({width:1,color:this.userRole==='Admin'?COLOR_F1_RED:this.userRole==='Steward'?COLOR_GOLD:COLOR_TEXT_TERTIARY,radius:4}).padding({left:10,right:10,top:3,bottom:3})
      }.width('100%').height(56).padding({left:20,right:20}).backgroundColor(COLOR_BG).border({width:{bottom:0.5},color:COLOR_BORDER})

      if (this.isLoading) {
        Column(){LoadingProgress().width(32).height(32).color(COLOR_F1_RED);Text('LOADING').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)}.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Scroll() { Column({space:12}) {
          // Admin entry
          if (this.userRole==='Admin') {
            Row({space:12}) {
              Image($r('app.media.icon_admin')).width(40).height(40).objectFit(ImageFit.Contain)
              Column({space:3}){Text('MANAGEMENT CONSOLE').fontSize(13).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1.5);Text('Teams · Tracks · Races · Results').fontSize(11).fontColor(COLOR_TEXT_DARK)}.alignItems(HorizontalAlign.Start).layoutWeight(1)
              Text('›').fontSize(22).fontColor(COLOR_F1_RED)
            }.width('100%').height(60).padding({left:16,right:16}).backgroundColor(COLOR_TEAM_CARD).border({width:1,color:COLOR_F1_RED_BORDER,radius:RADIUS_MD}).margin({bottom:4}).onClick(()=>{this.pageStack.pushPathByName('AdminPanel',null)})
          }

          // Steward panel
          if (this.userRole==='Steward') {
            Text(this.teamName.toUpperCase()).fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_GOLD).letterSpacing(1).padding({left:4})
            if (this.showSignForm) { this.buildSignForm() }
            if (!this.showSignForm) { Row(){Text('+ SIGN DRIVER').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)}.width('100%').height(44).justifyContent(FlexAlign.Center).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM).onClick(()=>{this.showSignForm=true}) }
            Text('DRIVERS').fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY).padding({left:4,top:4})
            ForEach(this.drivers, (d:DriverVO) => {
              Row() {
                Text(flag(d.driverNation)).fontSize(22)
                Column(){Text(d.driverName).fontSize(FONT_MD).fontWeight(FontWeight.Medium).fontColor(COLOR_TEXT_PRIMARY);Text(`#${d.driverNum}  ${d.driverType}`).fontSize(11).fontColor(COLOR_TEXT_TERTIARY)}.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({left:10})
                Text('RELEASE').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).padding({left:10,right:10,top:5,bottom:5}).border({width:1,color:COLOR_F1_RED_BORDER,radius:4}).onClick(()=>{this.release(d.driverId)})
              }.width('100%').height(52).padding({left:16,right:10}).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
            })
          }

          // Team list (Guest/Admin)
          if (this.userRole!=='Steward') {
            Text('CONSTRUCTORS').fontSize(FONT_XS).fontWeight(FontWeight.Bold).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY).padding({left:4,top:8})
            ForEach(this.teams, (t:Team) => {
              Row() {
                Column(){}.width(4).height(44).backgroundColor(teamColor(t.teamName)).borderRadius(2)
                Image(teamLogoRes(t.teamId, t.teamName)).width(32).height(32).objectFit(ImageFit.Contain).margin({left:10,right:6})
                Column(){Text(t.teamName.toUpperCase()).fontSize(15).fontWeight(FontWeight.Medium).fontColor(COLOR_TEXT_DARK);Text(`TP: ${t.teamLeader}`).fontSize(11).fontColor(COLOR_TEXT_TERTIARY)}.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({left:8})
                Text('›').fontSize(18).fontColor(COLOR_TEXT_TERTIARY).opacity(0.4)
              }.width('100%').height(60).padding({left:12,right:16}).backgroundColor(COLOR_TEAM_CARD).borderRadius(RADIUS_SM).onClick(()=>{navigateToTeamDetail(this.pageStack,t.teamId)})
            })
          }
        }}.layoutWeight(1).scrollBar(BarState.Off).padding({left:16,right:16})
      }
    }.width('100%').height('100%').backgroundColor(COLOR_BG)
  }

  @Builder buildSignForm() {
    Column({space:10}) {
      Text('SIGN NEW DRIVER').fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)
      this.F('NAME *', this.sf.name, (v:string)=>{this.sf.name=v})
      this.F('NUMBER *', this.sf.num, (v:string)=>{this.sf.num=v})
      this.F('NATION *', this.sf.nation, (v:string)=>{this.sf.nation=v})
      this.F('AGE *', this.sf.age, (v:string)=>{this.sf.age=v})
      Row({space:8}) {
        Text('FULLTIME').fontSize(FONT_SM).fontWeight(this.sf.driverType==='fulltime'?FontWeight.Bold:FontWeight.Normal).fontColor(this.sf.driverType==='fulltime'?COLOR_GREEN:COLOR_TEXT_TERTIARY).padding({left:10,right:10,top:4,bottom:4}).border({width:1,color:this.sf.driverType==='fulltime'?COLOR_GREEN:COLOR_BORDER,radius:4}).onClick(()=>{this.sf.driverType='fulltime'})
        Text('RESERVE').fontSize(FONT_SM).fontWeight(this.sf.driverType==='reserve'?FontWeight.Bold:FontWeight.Normal).fontColor(this.sf.driverType==='reserve'?COLOR_GREEN:COLOR_TEXT_TERTIARY).padding({left:10,right:10,top:4,bottom:4}).border({width:1,color:this.sf.driverType==='reserve'?COLOR_GREEN:COLOR_BORDER,radius:4}).onClick(()=>{this.sf.driverType='reserve'})
      }
      if (this.sf.driverType==='fulltime') this.F('SALARY (M/yr)', this.sf.salary, (v:string)=>{this.sf.salary=v})
      else this.F('TEST HOURS', this.sf.testHours, (v:string)=>{this.sf.testHours=v})
      Row({space:12}) {
        Button('SIGN').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF').backgroundColor(COLOR_GREEN).borderRadius(RADIUS_SM).height(40).layoutWeight(1).onClick(()=>{this.sign()})
        Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(40).layoutWeight(1).onClick(()=>{this.showSignForm=false;this.sf={name:'',num:'',nation:'',age:'',driverType:'fulltime',salary:'',testHours:''}})
      }.width('100%')
    }.width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD).border({width:1,color:COLOR_BORDER,radius:RADIUS_MD})
  }

  @Builder F(label:string, value:string, onChange:(v:string)=>void) {
    Column({space:3}) {
      Text(label.toUpperCase()).fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1)
      TextInput({placeholder:label,text:value}).height(38).width('100%').fontSize(FONT_SM).fontColor(COLOR_TEXT_PRIMARY).placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).padding({left:10,right:10}).onChange(onChange)
    }
  }
}
