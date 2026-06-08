/**
 * Driver View Object — 车手完整信息
 * 来源: DriverVO (backend, JOIN driver+team+subclass)
 */
export interface DriverVO {
  driverId: number;
  driverName: string;
  driverNum: number;
  driverNation: string;
  driverAge: number;
  teamId: number;
  teamName: string;
  driverType: string;        // '全职' | '储备'
  driverSalary: number;      // fulltime only
  testHours: number;         // reserve only
}
