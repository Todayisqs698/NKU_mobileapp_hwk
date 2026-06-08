package com.f1.service;

import com.f1.entity.Driver;
import com.f1.entity.dto.DriverVO;
import com.f1.mapper.DriverMapper;
import com.f1.mapper.FulltimeDriverMapper;
import com.f1.mapper.ReserveDriverMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class DriverService {

    @Autowired
    private DriverMapper driverMapper;
    @Autowired
    private FulltimeDriverMapper fulltimeDriverMapper;
    @Autowired
    private ReserveDriverMapper reserveDriverMapper;

    /**
     * Get all drivers with team name and subclass info (LEFT JOIN both child tables).
     * Replicates Flask get_all_drivers().
     */
    public List<DriverVO> getAllDrivers() {
        return driverMapper.getAllDrivers();
    }

    public DriverVO getDriverById(Integer driverId) {
        return driverMapper.getDriverById(driverId);
    }

    public List<DriverVO> getDriversByTeam(Integer teamId) {
        return driverMapper.getDriversByTeam(teamId);
    }

    /**
     * Create driver — transactional write to driver main table + subclass table.
     * Replicates Flask create_driver() with transaction management.
     * Trigger before_driver_insert validates age >= 18 at MySQL level.
     */
    @Transactional(rollbackFor = Exception.class)
    public int createDriver(String name, Integer num, String nation, Integer age,
                            Integer teamId, String driverType,
                            BigDecimal salary, BigDecimal testHours) {
        Driver driver = new Driver();
        driver.setDriverName(name);
        driver.setDriverNum(num);
        driver.setDriverNation(nation);
        driver.setDriverAge(age);
        driver.setTeamId(teamId);
        driverMapper.insertDriver(driver);
        int driverId = driver.getDriverId();

        if ("fulltime".equals(driverType)) {
            fulltimeDriverMapper.insert(driverId, salary);
        } else {
            reserveDriverMapper.insert(driverId, testHours);
        }
        return driverId;
    }

    /** Single-table query: by nation. Replicates Flask get_drivers_by_nation(). */
    public List<Driver> getDriversByNation(String nation) {
        return driverMapper.getDriversByNation(nation);
    }

    /** Nested subquery: by team leader. Replicates Flask get_drivers_by_team_leader(). */
    public List<String> getDriversByTeamLeader(String leader) {
        return driverMapper.getDriversByTeamLeader(leader);
    }

    /** EXISTS query: race winners. Replicates Flask get_race_winners(). */
    public List<Driver> getRaceWinners() {
        return driverMapper.getRaceWinners();
    }

    /** Get driver IDs that have won at least one race. Replicates Flask get_champion_driver_ids(). */
    public Set<Integer> getChampionDriverIds() {
        List<Integer> ids = driverMapper.getChampionDriverIds();
        return Set.copyOf(ids);
    }

    /**
     * Delete driver (CASCADE deletes subclass records + results).
     * Replicates Flask delete_driver().
     */
    public void deleteDriver(Integer driverId) {
        driverMapper.deleteDriver(driverId);
    }
}
