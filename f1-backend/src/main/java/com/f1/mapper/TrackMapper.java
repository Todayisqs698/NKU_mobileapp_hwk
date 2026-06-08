package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Track;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface TrackMapper extends BaseMapper<Track> {

    @Select("SELECT * FROM track ORDER BY track_name")
    List<Track> getAllTracks();

    @Select("SELECT DISTINCT track_city FROM track ORDER BY track_city")
    List<String> getTrackCities();

    @Select("SELECT COUNT(*) FROM grandprix WHERE track_id = #{trackId}")
    int countRaceRefs(@Param("trackId") Integer trackId);

    @Delete("DELETE FROM track WHERE track_id = #{trackId}")
    int deleteTrack(@Param("trackId") Integer trackId);
}
