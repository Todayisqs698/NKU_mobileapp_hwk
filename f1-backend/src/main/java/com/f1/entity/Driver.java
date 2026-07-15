package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;

@TableName("driver")
public class Driver {
    @TableId(type = IdType.AUTO)
    private Integer driverId;
    private String driverName;
    private Integer driverNum;
    private String driverNation;
    private Integer driverAge;
    private Integer teamId;

    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }
    public String getDriverName() { return driverName; }
    public void setDriverName(String driverName) { this.driverName = driverName; }
    public Integer getDriverNum() { return driverNum; }
    public void setDriverNum(Integer driverNum) { this.driverNum = driverNum; }
    public String getDriverNation() { return driverNation; }
    public void setDriverNation(String driverNation) { this.driverNation = driverNation; }
    public Integer getDriverAge() { return driverAge; }
    public void setDriverAge(Integer driverAge) { this.driverAge = driverAge; }
    public Integer getTeamId() { return teamId; }
    public void setTeamId(Integer teamId) { this.teamId = teamId; }
}
