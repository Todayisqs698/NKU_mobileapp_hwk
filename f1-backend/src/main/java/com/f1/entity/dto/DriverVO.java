package com.f1.entity.dto;

import java.math.BigDecimal;

/**
 * Driver View Object — JOIN driver + team + fulltime_driver + reserve_driver
 */
public class DriverVO {
    private Integer driverId;
    private String driverName;
    private Integer driverNum;
    private String driverNation;
    private Integer driverAge;
    private Integer teamId;
    private String teamName;
    private String driverType;
    private BigDecimal driverSalary;
    private BigDecimal testHours;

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
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public String getDriverType() { return driverType; }
    public void setDriverType(String driverType) { this.driverType = driverType; }
    public BigDecimal getDriverSalary() { return driverSalary; }
    public void setDriverSalary(BigDecimal driverSalary) { this.driverSalary = driverSalary; }
    public BigDecimal getTestHours() { return testHours; }
    public void setTestHours(BigDecimal testHours) { this.testHours = testHours; }
}
