package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Comment;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Map;

public interface CommentMapper extends BaseMapper<Comment> {

    @Select("SELECT c.comment_id AS commentId, c.comment_content AS commentContent, " +
            "c.user_id AS userId, c.post_id AS postId, c.comment_date AS commentDate, " +
            "u.user_name AS userName " +
            "FROM comment c JOIN user u ON c.user_id = u.user_id " +
            "WHERE c.post_id = #{postId} ORDER BY c.comment_date, c.comment_id")
    List<Map<String, Object>> getCommentsByPost(@Param("postId") Integer postId);

    @Delete("DELETE FROM comment WHERE comment_id = #{commentId}")
    int deleteComment(@Param("commentId") Integer commentId);

    @Select("SELECT user_id FROM comment WHERE comment_id = #{commentId}")
    Integer getCommentOwner(@Param("commentId") Integer commentId);
}
