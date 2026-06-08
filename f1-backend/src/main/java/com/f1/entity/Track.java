package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.math.BigDecimal;

@TableName("track")
public class Track {
    @TableId(type = IdType.AUTO)
    private Integer trackId;
    private String trackName;
    private String trackCity;
    private BigDecimal trackLength;

    public Integer getTrackId() { return trackId; }
    public void setTrackId(Integer trackId) { this.trackId = trackId; }
    public String getTrackName() { return trackName; }
    public void setTrackName(String trackName) { this.trackName = trackName; }
    public String getTrackCity() { return trackCity; }
    public void setTrackCity(String trackCity) { this.trackCity = trackCity; }
    public BigDecimal getTrackLength() { return trackLength; }
    public void setTrackLength(BigDecimal trackLength) { this.trackLength = trackLength; }
}
