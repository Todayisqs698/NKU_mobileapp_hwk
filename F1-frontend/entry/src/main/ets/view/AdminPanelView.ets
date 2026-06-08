import { AdminApi, AdminUserItem } from '../api/AdminApi';
import { AdminTeamItem, AdminTrackItem, AdminRaceItem, RaceDetailData } from '../model/ResponseData';
import { RaceResult, RaceInfo } from '../model/RaceModel';
import { promptAction } from '@kit.ArkUI';

// ── Design Tokens ──
const COLOR_BG = '#222232';
const COLOR_SURFACE_1 = '#222232';
const COLOR_SURFACE_2 = '#222232';
const COLOR_SURFACE_3 = '#222232';
const COLOR_F1_RED = '#F4A58A';
const COLOR_F1_RED_BORDER = '#3D0A00';
const COLOR_TEXT_PRIMARY = '#FFFFFF';
const COLOR_TEXT_SECONDARY = '#65656B';
const COLOR_TEXT_TERTIARY = '#65656B';
const COLOR_GREEN = '#00D04A';
const COLOR_BORDER = '#222232';
const RADIUS_SM = 8;
const RADIUS_MD = 12;
const FONT_XS = 10;
const FONT_SM = 12;
const FONT_MD = 14;
const FONT_LG = 16;
const FONT_XL = 20;

const ADMIN_TABS: string[] = ['users', 'teams', 'tracks', 'races'];
const MODE_NONE = 0;
const MODE_ADD = 1;
const MODE_EDIT = 2;

//  API body 接口
interface TeamBody { name: string; address: string; leader: string; stewardUser?: string; stewardPass?: string }
interface TrackBody { name: string; city: string; length: string }
interface RaceBody { name: string; date: string; season: string; laps: string; trackId: string }
interface ResultBody { rank: string; points: string; driverId: string; fastestLap?: string; finishTime?: string; penalty?: string }

@Component
export struct AdminPanelView {
  @Consume('pageStack') pageStack: NavPathStack;
  @State activeTab: string = 'teams';
  @State isLoading: boolean = true;

  @State users: AdminUserItem[] = [];
  @State teams: AdminTeamItem[] = [];
  @State tracks: AdminTrackItem[] = [];
  @State races: AdminRaceItem[] = [];
  @State raceResults: RaceResult[] = [];
  @State selectedRace: AdminRaceItem | undefined = undefined;
  @State showResults: boolean = false;

  @State formMode: number = MODE_NONE;
  @State editingId: number = 0;
  @State tfName: string = ''; @State tfAddr: string = ''; @State tfLeader: string = '';
  @State tfStewUser: string = ''; @State tfStewPass: string = '';
  @State tkName: string = ''; @State tkCity: string = ''; @State tkLength: string = '';
  @State rcName: string = ''; @State rcDate: string = ''; @State rcSeason: string = '2024';
  @State rcLaps: string = ''; @State rcTrackId: string = '';
  @State rfRank: string = ''; @State rfPoints: string = ''; @State rfFastLap: string = '';
  @State rfFinish: string = ''; @State rfPenalty: string = ''; @State rfDriverId: string = '';
  @State rfGpId: number = 0;
  @State resultFormMode: number = MODE_NONE;
  @State editingResultId: number = 0;

  aboutToAppear(): void { this.loadData(); }

  async loadData(): Promise<void> {
    this.isLoading = true;
    try {
      const uRes = await AdminApi.getUsers();
      const tRes = await AdminApi.getTeams();
      const trRes = await AdminApi.getTracks();
      const rRes = await AdminApi.getRaces();
      if (uRes.code === 200 && uRes.data) this.users = uRes.data;
      if (tRes.code === 200 && tRes.data) this.teams = tRes.data;
      if (trRes.code === 200 && trRes.data) this.tracks = trRes.data;
      if (rRes.code === 200 && rRes.data) this.races = rRes.data;
    } finally { this.isLoading = false; }
  }

  async loadResults(gpId: number): Promise<void> {
    this.isLoading = true;
    try {
      const res = await AdminApi.getResults(gpId);
      if (res.code === 200 && res.data) {
        const d: RaceDetailData = res.data as RaceDetailData;
        this.raceResults = d.results || [];
      }
    } finally { this.isLoading = false; }
  }

  // ── CRUD ──
  async deleteUser(id: number, name: string): Promise<void> {
    await AdminApi.deleteUser(id);
    promptAction.showToast({ message: `用户 ${name} 已删除`, duration: 1500 });
    this.loadData();
  }

  async submitTeam(): Promise<void> {
    const body: TeamBody = { name: this.tfName, address: this.tfAddr, leader: this.tfLeader };
    if (this.tfStewUser) { body.stewardUser = this.tfStewUser; body.stewardPass = this.tfStewPass; }
    const res = this.formMode === MODE_ADD ? await AdminApi.addTeam(body)
      : await AdminApi.editTeam(this.editingId, body);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.resetTeamForm(); this.loadData();
  }

  async deleteTeam(id: number): Promise<void> {
    await AdminApi.deleteTeam(id);
    promptAction.showToast({ message: '车队已删除', duration: 1500 });
    this.loadData();
  }

  async submitTrack(): Promise<void> {
    const body: TrackBody = { name: this.tkName, city: this.tkCity, length: this.tkLength };
    const res = await AdminApi.addTrack(body);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.resetTrackForm(); this.loadData();
  }

  async deleteTrack(id: number): Promise<void> {
    const res = await AdminApi.deleteTrack(id);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.loadData();
  }

  async submitRace(): Promise<void> {
    const body: RaceBody = { name: this.rcName, date: this.rcDate, season: this.rcSeason, laps: this.rcLaps, trackId: this.rcTrackId };
    const res = this.formMode === MODE_ADD ? await AdminApi.addRace(body)
      : await AdminApi.editRace(this.editingId, body);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.resetRaceForm(); this.loadData();
  }

  async submitResult(): Promise<void> {
    const body: ResultBody = { rank: this.rfRank, points: this.rfPoints, driverId: this.rfDriverId };
    if (this.rfFastLap) body.fastestLap = this.rfFastLap;
    if (this.rfFinish) body.finishTime = this.rfFinish;
    if (this.rfPenalty) body.penalty = this.rfPenalty;
    const gpId = this.rfGpId;
    const res = this.resultFormMode === MODE_ADD
      ? await AdminApi.addResult(gpId, body)
      : await AdminApi.editResult(this.editingResultId, body);
    promptAction.showToast({ message: res.msg, duration: 1500 });
    this.resetResultForm(); this.loadResults(gpId);
  }

  async deleteResult(id: number): Promise<void> {
    await AdminApi.deleteResult(id);
    promptAction.showToast({ message: '成绩已删除', duration: 1500 });
    this.loadResults(this.rfGpId);
  }

  async callStoredProc(): Promise<void> {
    const body: ResultBody = { rank: this.rfRank, points: this.rfPoints, driverId: this.rfDriverId };
    if (this.rfFastLap) body.fastestLap = this.rfFastLap;
    if (this.rfFinish) body.finishTime = this.rfFinish;
    if (this.rfPenalty) body.penalty = this.rfPenalty;
    await AdminApi.editResult(this.editingResultId, body);
    promptAction.showToast({ message: '积分更新已提交', duration: 1500 });
    this.loadResults(this.rfGpId);
  }

  resetTeamForm(): void { this.formMode = MODE_NONE; this.tfName = ''; this.tfAddr = ''; this.tfLeader = ''; this.tfStewUser = ''; this.tfStewPass = ''; }
  resetTrackForm(): void { this.formMode = MODE_NONE; this.tkName = ''; this.tkCity = ''; this.tkLength = ''; }
  resetRaceForm(): void { this.formMode = MODE_NONE; this.rcName = ''; this.rcDate = ''; this.rcSeason = '2024'; this.rcLaps = ''; this.rcTrackId = ''; }
  resetResultForm(): void { this.resultFormMode = MODE_NONE; this.rfRank = ''; this.rfPoints = ''; this.rfFastLap = ''; this.rfFinish = ''; this.rfPenalty = ''; this.rfDriverId = ''; }

  editTeam(t: AdminTeamItem): void {
    this.editingId = t.teamId; this.formMode = MODE_EDIT;
    this.tfName = t.teamName; this.tfAddr = t.teamAddress; this.tfLeader = t.teamLeader;
  }
  editRace(r: AdminRaceItem): void {
    this.editingId = r.gpId; this.formMode = MODE_EDIT;
    this.rcName = r.gpName; this.rcDate = r.gpDate; this.rcSeason = `${r.gpSeason}`;
    this.rcLaps = `${r.gpLaps}`; this.rcTrackId = `${r.trackId}`;
  }

  build() {
    Column() {
      Row() {
        Text('← ADMIN').fontSize(FONT_LG).fontWeight(FontWeight.Bold)
          .fontColor(COLOR_F1_RED).letterSpacing(1)
          .padding({ left: 8, right: 16, top: 6, bottom: 6 })
          .onClick(() => { this.pageStack.pop(); })
      }.width('100%').height(44).backgroundColor(COLOR_BG)

      Row() {
        ForEach(ADMIN_TABS, (tab: string) => {
          Text(tab.toUpperCase())
            .fontSize(FONT_SM).fontWeight(FontWeight.Bold).letterSpacing(1.5)
            .fontColor(this.activeTab === tab ? COLOR_F1_RED : COLOR_TEXT_TERTIARY)
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .border({ width: { bottom: 2 }, color: this.activeTab === tab ? COLOR_F1_RED : 'transparent' })
            .onClick(() => { this.activeTab = tab; })
        })
      }
      .width('100%').backgroundColor(COLOR_SURFACE_1)
      .justifyContent(FlexAlign.Center)
      Divider().strokeWidth(0.5).color(COLOR_BORDER)

      if (this.isLoading) {
        Column({ space: 14 }) {
          LoadingProgress().width(28).height(28).color(COLOR_F1_RED)
          Text('LOADING').fontSize(FONT_XS).letterSpacing(2).fontColor(COLOR_TEXT_TERTIARY)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 4 }) {
            if (this.activeTab === 'users') { this.buildUsersTab() }
            if (this.activeTab === 'teams') { this.buildTeamsTab() }
            if (this.activeTab === 'tracks') { this.buildTracksTab() }
            if (this.activeTab === 'races') { this.buildRacesTab() }
          }
        }.layoutWeight(1).scrollBar(BarState.Off).padding({ left: 16, right: 16, top: 8, bottom: 24 })
      }
    }
    .width('100%').height('100%').backgroundColor(COLOR_BG)
  }

  @Builder buildUsersTab() {
    Column({ space: 4 }) {
      ForEach(this.users, (u: AdminUserItem) => {
        Row() {
          Column({ space: 2 }) {
            Text(u.userName).fontSize(FONT_MD).fontWeight(FontWeight.Medium).fontColor(COLOR_TEXT_PRIMARY)
            Text(u.userRole).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          if (u.userRole !== 'Admin') {
            Text('DEL').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: 4 })
              .onClick(() => { this.deleteUser(u.userId, u.userName); })
          }
        }
        .width('100%').height(48).padding({ left: 16, right: 12 })
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
      })
    }
  }

  @Builder buildTeamsTab() {
    Column({ space: 4 }) {
      if (this.formMode !== MODE_NONE) { this.buildTeamForm() }
      if (this.formMode === MODE_NONE) {
        Row() {
          Text('+ ADD TEAM').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)
        }
        .width('100%').height(44).justifyContent(FlexAlign.Center)
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
        .onClick(() => { this.formMode = MODE_ADD; })
      }
      ForEach(this.teams, (t: AdminTeamItem) => {
        Row() {
          Text(t.teamName).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY).layoutWeight(1)
          Text(t.teamLeader).fontSize(11).fontColor(COLOR_TEXT_TERTIARY).maxLines(1).width(90)
          Text('✎').fontSize(FONT_MD).fontColor(COLOR_TEXT_SECONDARY).padding(8)
            .onClick(() => { this.editTeam(t); })
          Text('✕').fontSize(FONT_MD).fontColor(COLOR_F1_RED).padding(8)
            .onClick(() => { this.deleteTeam(t.teamId); })
        }
        .width('100%').height(48).padding({ left: 16, right: 8 })
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
      })
    }
  }

  @Builder buildTeamForm() {
    Column({ space: 10 }) {
      Text(this.formMode === MODE_ADD ? 'NEW TEAM' : 'EDIT TEAM')
        .fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1)
      this.FormField('NAME', this.tfName, (v: string) => { this.tfName = v; })
      this.FormField('ADDRESS', this.tfAddr, (v: string) => { this.tfAddr = v; })
      this.FormField('TEAM PRINCIPAL', this.tfLeader, (v: string) => { this.tfLeader = v; })
      this.FormField('STEWARD USER (opt)', this.tfStewUser, (v: string) => { this.tfStewUser = v; })
      this.FormField('STEWARD PASS (opt)', this.tfStewPass, (v: string) => { this.tfStewPass = v; })
      Row({ space: 12 }) {
        Button('SAVE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF')
          .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.submitTeam(); })
        Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
          .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.resetTeamForm(); })
      }.width('100%')
    }
    .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
    .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_MD })
  }

  @Builder buildTracksTab() {
    Column({ space: 4 }) {
      if (this.formMode !== MODE_NONE) { this.buildTrackForm() }
      if (this.formMode === MODE_NONE) {
        Row() {
          Text('+ ADD TRACK').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)
        }
        .width('100%').height(44).justifyContent(FlexAlign.Center)
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
        .onClick(() => { this.formMode = MODE_ADD; })
      }
      ForEach(this.tracks, (t: AdminTrackItem) => {
        Row() {
          Text(t.trackName).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY).layoutWeight(1)
          Text(`${t.trackCity} ${t.trackLength}km`).fontSize(11).fontColor(COLOR_TEXT_TERTIARY)
          Text('✕').fontSize(FONT_MD).fontColor(COLOR_F1_RED).padding(8)
            .onClick(() => { this.deleteTrack(t.trackId); })
        }
        .width('100%').height(48).padding({ left: 16, right: 8 })
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
      })
    }
  }

  @Builder buildTrackForm() {
    Column({ space: 10 }) {
      Text('NEW TRACK').fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1)
      this.FormField('NAME', this.tkName, (v: string) => { this.tkName = v; })
      this.FormField('CITY', this.tkCity, (v: string) => { this.tkCity = v; })
      this.FormField('LENGTH (km)', this.tkLength, (v: string) => { this.tkLength = v; })
      Row({ space: 12 }) {
        Button('SAVE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF')
          .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.submitTrack(); })
        Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
          .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.resetTrackForm(); })
      }.width('100%')
    }
    .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
    .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_MD })
  }

  @Builder buildRacesTab() {
    Column({ space: 4 }) {
      if (this.formMode !== MODE_NONE) { this.buildRaceForm() }
      if (this.formMode === MODE_NONE) {
        Row() {
          Text('+ ADD RACE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)
        }
        .width('100%').height(44).justifyContent(FlexAlign.Center)
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
        .onClick(() => { this.formMode = MODE_ADD; })
      }
      if (this.showResults) { this.buildResultsPanel() }
      ForEach(this.races, (r: AdminRaceItem) => {
        Row() {
          Column({ space: 2 }) {
            Text(r.gpName).fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
            Text(`S${r.gpSeason} · ${r.trackCity}`).fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Text('RES').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: 4 })
            .onClick(() => {
              this.rfGpId = r.gpId;
              this.selectedRace = r;
              this.showResults = true;
              this.loadResults(r.gpId);
            })
          Text('✎').fontSize(FONT_MD).fontColor(COLOR_TEXT_SECONDARY).padding(8)
            .onClick(() => { this.editRace(r); })
        }
        .width('100%').height(48).padding({ left: 16, right: 8 })
        .backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_SM)
      })
    }
  }

  @Builder buildRaceForm() {
    Column({ space: 10 }) {
      Text(this.formMode === MODE_ADD ? 'NEW RACE' : 'EDIT RACE')
        .fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1)
      this.FormField('NAME', this.rcName, (v: string) => { this.rcName = v; })
      this.FormField('DATE (YYYY-MM-DD)', this.rcDate, (v: string) => { this.rcDate = v; })
      this.FormField('SEASON', this.rcSeason, (v: string) => { this.rcSeason = v; })
      this.FormField('LAPS', this.rcLaps, (v: string) => { this.rcLaps = v; })
      this.FormField('TRACK ID', this.rcTrackId, (v: string) => { this.rcTrackId = v; })
      Row({ space: 12 }) {
        Button('SAVE').fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor('#FFF')
          .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.submitRace(); })
        Button('CANCEL').fontSize(FONT_SM).fontColor(COLOR_TEXT_TERTIARY)
          .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(40).layoutWeight(1)
          .onClick(() => { this.resetRaceForm(); })
      }.width('100%')
    }
    .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
    .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_MD })
  }

  @Builder buildResultsPanel() {
    Column({ space: 8 }) {
      Row() {
        Text(`RESULTS: ${this.selectedRace?.gpName || ''}`)
          .fontSize(FONT_MD).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).layoutWeight(1)
        Text('✕').fontSize(FONT_LG).fontColor(COLOR_TEXT_TERTIARY)
          .onClick(() => { this.showResults = false; })
      }.width('100%')

      if (this.resultFormMode !== MODE_NONE) { this.buildResultForm() }
      if (this.resultFormMode === MODE_NONE) {
        Row() {
          Text('+ ADD RESULT').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor(COLOR_GREEN).letterSpacing(1)
        }
        .width('100%').height(36).justifyContent(FlexAlign.Center)
        .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM)
        .onClick(() => { this.resultFormMode = MODE_ADD; })
      }

      ForEach(this.raceResults, (r: RaceResult) => {
        Row() {
          Text(`P${r.resultRank}`).fontSize(FONT_MD).fontWeight(FontWeight.Bold)
            .fontColor(r.resultRank === 1 ? '#FFD600' : COLOR_TEXT_SECONDARY).width(32)
          Text(r.driverName).fontSize(FONT_SM).fontColor(COLOR_TEXT_PRIMARY).layoutWeight(1)
          Text(`${r.resultPoints}P`).fontSize(FONT_SM).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED)
          if (r.penaltyInfo) { Text('⚑').fontSize(12).fontColor('#FF6B6B').margin({ left: 4 }) }
          Text('✎').fontSize(FONT_SM).fontColor(COLOR_TEXT_SECONDARY).padding(6)
            .onClick(() => {
              this.resultFormMode = MODE_EDIT;
              this.editingResultId = r.resultId;
              this.rfRank = `${r.resultRank}`; this.rfPoints = `${r.resultPoints}`;
              this.rfFastLap = r.fastestLap || ''; this.rfFinish = r.finishTime || '';
              this.rfPenalty = r.penaltyInfo || ''; this.rfDriverId = `${r.driverId}`;
            })
          Text('✕').fontSize(FONT_SM).fontColor(COLOR_F1_RED).padding(6)
            .onClick(() => { this.deleteResult(r.resultId); })
        }
        .width('100%').height(44).padding({ left: 12, right: 4 })
        .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM)
      })
    }
    .width('100%').padding(12).backgroundColor(COLOR_SURFACE_1).borderRadius(RADIUS_MD)
    .border({ width: 1, color: COLOR_BORDER, radius: RADIUS_MD })
  }

  @Builder buildResultForm() {
    Column({ space: 10 }) {
      Text(this.resultFormMode === MODE_ADD ? 'NEW RESULT' : 'EDIT RESULT')
        .fontSize(FONT_LG).fontWeight(FontWeight.Bold).fontColor(COLOR_F1_RED).letterSpacing(1)
      this.FormField('RANK', this.rfRank, (v: string) => { this.rfRank = v; })
      this.FormField('POINTS (0-25)', this.rfPoints, (v: string) => { this.rfPoints = v; })
      this.FormField('DRIVER ID', this.rfDriverId, (v: string) => { this.rfDriverId = v; })
      this.FormField('FASTEST LAP', this.rfFastLap, (v: string) => { this.rfFastLap = v; })
      this.FormField('FINISH TIME', this.rfFinish, (v: string) => { this.rfFinish = v; })
      this.FormField('PENALTY', this.rfPenalty, (v: string) => { this.rfPenalty = v; })
      Row({ space: 8 }) {
        Button('SAVE').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor('#FFF')
          .backgroundColor(COLOR_F1_RED).borderRadius(RADIUS_SM).height(36).layoutWeight(1)
          .onClick(() => { this.submitResult(); })
        if (this.resultFormMode === MODE_EDIT) {
          Button('RECALC PTS').fontSize(FONT_XS).fontWeight(FontWeight.Bold).fontColor('#FFF')
            .backgroundColor('#F4A58A').borderRadius(RADIUS_SM).height(36).layoutWeight(1)
            .onClick(() => { this.callStoredProc(); })
        }
        Button('CANCEL').fontSize(FONT_XS).fontColor(COLOR_TEXT_TERTIARY)
          .backgroundColor(COLOR_SURFACE_3).borderRadius(RADIUS_SM).height(36).layoutWeight(1)
          .onClick(() => { this.resetResultForm(); })
      }.width('100%')
    }
    .width('100%').padding(16).backgroundColor(COLOR_SURFACE_2).borderRadius(RADIUS_MD)
    .border({ width: 1, color: COLOR_F1_RED_BORDER, radius: RADIUS_MD })
  }

  // ── 可复用表单字段 @Builder ──
  @Builder FormField(label: string, value: string, onChange: (v: string) => void) {
    Column({ space: 4 }) {
      Text(label.toUpperCase()).fontSize(FONT_XS).fontWeight(FontWeight.Bold)
        .fontColor(COLOR_F1_RED).letterSpacing(1.5)
      TextInput({ placeholder: label, text: value })
        .height(42).width('100%').fontSize(FONT_MD).fontColor(COLOR_TEXT_PRIMARY)
        .placeholderColor(COLOR_TEXT_TERTIARY).backgroundColor(COLOR_SURFACE_3)
        .borderRadius(RADIUS_SM).padding({ left: 12, right: 12 })
        .onChange(onChange)
    }
  }
}
