package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Post;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Map;

public interface PostMapper extends BaseMapper<Post> {

    @Select("SELECT p.post_id AS postId, p.post_title AS postTitle, p.post_content AS postContent, " +
            "p.user_id AS userId, p.post_date AS postDate, u.user_name AS userName " +
            "FROM post p JOIN user u ON p.user_id = u.user_id ORDER BY p.post_date DESC, p.post_id DESC")
    List<Map<String, Object>> getAllPosts();

    @Select("SELECT p.post_id AS postId, p.post_title AS postTitle, p.post_content AS postContent, " +
            "p.user_id AS userId, p.post_date AS postDate, u.user_name AS userName " +
            "FROM post p JOIN user u ON p.user_id = u.user_id WHERE p.post_id = #{postId}")
    Map<String, Object> getPostById(@Param("postId") Integer postId);

    @Delete("DELETE FROM post WHERE post_id = #{postId}")
    int deletePost(@Param("postId") Integer postId);

    @Select("SELECT user_id FROM post WHERE post_id = #{postId}")
    Integer getPostOwner(@Param("postId") Integer postId);
}
