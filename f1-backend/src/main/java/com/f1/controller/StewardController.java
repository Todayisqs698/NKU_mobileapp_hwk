package com.f1.controller;

import com.f1.entity.dto.DriverVO;
import com.f1.service.DriverService;
import com.f1.service.TeamService;
import com.f1.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Steward controller — /api/steward/*
 * Replicates all Flask routes/steward.py functionality.
 * Role: Steward or Admin.
 */
@RestController
@RequestMapping("/api/steward")
public class StewardController {

    @Autowired
    private DriverService driverService;
    @Autowired
    private TeamService teamService;

    private boolean isAdmin(HttpServletRequest request) {
        return "Admin".equals(request.getAttribute("userRole"));
    }

    private Result<?> requireStewardOrAdmin(HttpServletRequest request) {
        String role = (String) request.getAttribute("userRole");
        if (!"Admin".equals(role) && !"Steward".equals(role)) {
            return Result.forbidden();
        }
        return null;
    }

    /**
     * Dashboard — GET /api/steward/dashboard
     * Replicates Flask /steward/ GET
     * Admin sees all teams with drivers; Steward sees own team.
     */
    @GetMapping("/dashboard")
    public Result<?> dashboard(HttpServletRequest request) {
        Result<?> denied = requireStewardOrAdmin(request);
        if (denied != null) return denied;

        if (isAdmin(request)) {
            // Admin sees all teams with their drivers
            var teams = teamService.getAllTeams();
            Map<String, Object> allTeamsDrivers = new LinkedHashMap<>();
            for (var team : teams) {
                List<DriverVO> drivers = driverService.getDriversByTeam(team.getTeamId());
                Map<String, Object> teamData = new LinkedHashMap<>();
                teamData.put("teamName", team.getTeamName());
                teamData.put("teamLeader", team.getTeamLeader());
                teamData.put("drivers", drivers);
                teamData.put("driversCount", drivers.size());
                allTeamsDrivers.put(String.valueOf(team.getTeamId()), teamData);
            }
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("allTeams", allTeamsDrivers);
            result.put("teamsCount", teams.size());
            return Result.ok(result);
        } else {
            Integer teamId = (Integer) request.getAttribute("teamId");
            if (teamId == null) {
                return Result.error("未关联到任何车队，请联系管理员");
            }
            var team = teamService.getTeamById(teamId);
            List<DriverVO> drivers = driverService.getDriversByTeam(teamId);
            Map<String, Object> result = new LinkedHashMap<>();
            result.put("teamName", team != null ? team.getTeamName() : null);
            result.put("teamLeader", team != null ? team.getTeamLeader() : null);
            result.put("drivers", drivers);
            result.put("driversCount", drivers.size());
            return Result.ok(result);
        }
    }

    /**
     * Add driver (signing) — POST /api/steward/drivers
     * Replicates Flask /steward/drivers/add POST
     */
    @PostMapping("/drivers")
    public Result<?> addDriver(@RequestBody Map<String, Object> body, HttpServletRequest request) {
        Result<?> denied = requireStewardOrAdmin(request);
        if (denied != null) return denied;

        Integer teamId;
        String teamName;

        if (isAdmin(request)) {
            teamId = body.get("teamId") != null ?
                    Integer.parseInt(body.get("teamId").toString()) : null;
            if (teamId == null) {
                return Result.error("请选择目标车队");
            }
            var team = teamService.getTeamById(teamId);
            teamName = team != null ? team.getTeamName() : "未知车队";
        } else {
            teamId = (Integer) request.getAttribute("teamId");
            if (teamId == null) {
                return Result.error("未关联到任何车队");
            }
            var team = teamService.getTeamById(teamId);
            teamName = team != null ? team.getTeamName() : "未知车队";
        }

        String name = body.get("name") != null ? body.get("name").toString().trim() : "";
        Integer num = body.get("num") != null ?
                Integer.parseInt(body.get("num").toString()) : null;
        String nation = body.get("nation") != null ?
                body.get("nation").toString().trim() : "";
        Integer age = body.get("age") != null ?
                Integer.parseInt(body.get("age").toString()) : null;
        String driverType = body.getOrDefault("driverType", "fulltime").toString();
        BigDecimal salary = null;
        BigDecimal testHours = null;
        if ("fulltime".equals(driverType) && body.get("salary") != null) {
            salary = new BigDecimal(body.get("salary").toString());
        }
        if ("reserve".equals(driverType) && body.get("testHours") != null) {
            testHours = new BigDecimal(body.get("testHours").toString());
        }

        if (name.isEmpty() || num == null || nation.isEmpty() || age == null) {
            return Result.error("请填写所有必填字段 (姓名/车号/国籍/年龄)");
        }

        try {
            int driverId = driverService.createDriver(name, num, nation, age, teamId,
                    driverType, salary, testHours);
            return Result.ok("车手 " + name + " (#" + num + ") 签约成功，已加入 " + teamName);
        } catch (Exception e) {
            String msg = e.getMessage();
            if (msg.contains("45000") || msg.contains("年龄")) {
                return Result.error("签约失败 — 触发器拒绝: " + msg);
            } else if (msg.contains("Duplicate")) {
                return Result.error("签约失败 — 车号 #" + num + " 已被使用");
            }
            return Result.error("签约失败: " + msg);
        }
    }

    /**
     * Delete driver → release driver — DELETE /api/steward/drivers/{id}
     * Replicates Flask /steward/drivers/delete/<id> POST
     */
    @DeleteMapping("/drivers/{id}")
    public Result<?> deleteDriver(@PathVariable Integer id, HttpServletRequest request) {
        Result<?> denied = requireStewardOrAdmin(request);
        if (denied != null) return denied;

        DriverVO driver = driverService.getDriverById(id);
        if (driver == null) {
            return Result.error("车手不存在");
        }

        // Steward can only delete own team's drivers
        if (!isAdmin(request)) {
            Integer teamId = (Integer) request.getAttribute("teamId");
            if (!driver.getTeamId().equals(teamId)) {
                return Result.error("无权操作其他车队的车手");
            }
        }

        try {
            driverService.deleteDriver(id);
            return Result.ok("车手 " + driver.getDriverName() +
                    " (#" + driver.getDriverNum() + ") 已解约，相关成绩已清除");
        } catch (Exception e) {
            return Result.error("解约失败: " + e.getMessage());
        }
    }
}
