package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.ReserveDriver;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

public interface ReserveDriverMapper extends BaseMapper<ReserveDriver> {

    @Insert("INSERT INTO reserve_driver (driver_id, test_hours) VALUES (#{driverId}, #{testHours})")
    int insert(@Param("driverId") Integer driverId, @Param("testHours") java.math.BigDecimal testHours);

    @Delete("DELETE FROM reserve_driver WHERE driver_id = #{driverId}")
    int deleteByDriverId(@Param("driverId") Integer driverId);
}
