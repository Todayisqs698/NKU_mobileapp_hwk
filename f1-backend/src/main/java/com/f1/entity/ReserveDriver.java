package com.f1.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.math.BigDecimal;

@TableName("reserve_driver")
public class ReserveDriver {
    @TableId
    private Integer driverId;
    private BigDecimal testHours;

    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }
    public BigDecimal getTestHours() { return testHours; }
    public void setTestHours(BigDecimal testHours) { this.testHours = testHours; }
}
