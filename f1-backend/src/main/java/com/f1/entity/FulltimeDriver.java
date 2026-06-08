package com.f1.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.math.BigDecimal;

@TableName("fulltime_driver")
public class FulltimeDriver {
    @TableId
    private Integer driverId;
    private BigDecimal driverSalary;

    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }
    public BigDecimal getDriverSalary() { return driverSalary; }
    public void setDriverSalary(BigDecimal driverSalary) { this.driverSalary = driverSalary; }
}
