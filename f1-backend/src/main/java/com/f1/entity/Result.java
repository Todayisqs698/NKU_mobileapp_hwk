package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalTime;

@TableName("result")
public class Result {
    @TableId(type = IdType.AUTO)
    private Integer resultId;
    private Integer resultRank;
    private Integer resultPoints;
    private LocalTime fastestLap;
    private LocalTime finishTime;
    private String penaltyInfo;
    private Integer driverId;
    private Integer gpId;

    public Integer getResultId() { return resultId; }
    public void setResultId(Integer resultId) { this.resultId = resultId; }
    public Integer getResultRank() { return resultRank; }
    public void setResultRank(Integer resultRank) { this.resultRank = resultRank; }
    public Integer getResultPoints() { return resultPoints; }
    public void setResultPoints(Integer resultPoints) { this.resultPoints = resultPoints; }
    public LocalTime getFastestLap() { return fastestLap; }
    public void setFastestLap(LocalTime fastestLap) { this.fastestLap = fastestLap; }
    public LocalTime getFinishTime() { return finishTime; }
    public void setFinishTime(LocalTime finishTime) { this.finishTime = finishTime; }
    public String getPenaltyInfo() { return penaltyInfo; }
    public void setPenaltyInfo(String penaltyInfo) { this.penaltyInfo = penaltyInfo; }
    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }
    public Integer getGpId() { return gpId; }
    public void setGpId(Integer gpId) { this.gpId = gpId; }
}
