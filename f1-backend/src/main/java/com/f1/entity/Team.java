package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;

@TableName("team")
public class Team {
    @TableId(type = IdType.AUTO)
    private Integer teamId;
    private String teamName;
    private String teamAddress;
    private String teamLeader;

    public Integer getTeamId() { return teamId; }
    public void setTeamId(Integer teamId) { this.teamId = teamId; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public String getTeamAddress() { return teamAddress; }
    public void setTeamAddress(String teamAddress) { this.teamAddress = teamAddress; }
    public String getTeamLeader() { return teamLeader; }
    public void setTeamLeader(String teamLeader) { this.teamLeader = teamLeader; }
}
