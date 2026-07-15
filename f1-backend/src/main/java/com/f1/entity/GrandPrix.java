package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDate;

@TableName("grandprix")
public class GrandPrix {
    @TableId(type = IdType.AUTO)
    private Integer gpId;
    private String gpName;
    private LocalDate gpDate;
    private Integer gpSeason;
    private Integer gpLaps;
    private Integer trackId;
    private Integer auditUserId;

    public Integer getGpId() { return gpId; }
    public void setGpId(Integer gpId) { this.gpId = gpId; }
    public String getGpName() { return gpName; }
    public void setGpName(String gpName) { this.gpName = gpName; }
    public LocalDate getGpDate() { return gpDate; }
    public void setGpDate(LocalDate gpDate) { this.gpDate = gpDate; }
    public Integer getGpSeason() { return gpSeason; }
    public void setGpSeason(Integer gpSeason) { this.gpSeason = gpSeason; }
    public Integer getGpLaps() { return gpLaps; }
    public void setGpLaps(Integer gpLaps) { this.gpLaps = gpLaps; }
    public Integer getTrackId() { return trackId; }
    public void setTrackId(Integer trackId) { this.trackId = trackId; }
    public Integer getAuditUserId() { return auditUserId; }
    public void setAuditUserId(Integer auditUserId) { this.auditUserId = auditUserId; }
}
