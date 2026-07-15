/**
 * Team entity — 车队
 * 来源: Team.java (backend entity)
 */
export interface Team {
  teamId: number;
  teamName: string;
  teamAddress: string;
  teamLeader: string;
}

/**
 * Team standings — 车队积分榜
 * 来源: StandingsVO (backend, team aggregation)
 */
export interface TeamStanding {
  teamId: number;
  teamName: string;
  totalPoints: number;
}
