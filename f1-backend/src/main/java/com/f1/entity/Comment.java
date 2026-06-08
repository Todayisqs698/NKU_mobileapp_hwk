package com.f1.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import java.time.LocalDate;

@TableName("comment")
public class Comment {
    @TableId(type = IdType.AUTO)
    private Integer commentId;
    private String commentContent;
    private Integer userId;
    private Integer postId;
    private LocalDate commentDate;

    public Integer getCommentId() { return commentId; }
    public void setCommentId(Integer commentId) { this.commentId = commentId; }
    public String getCommentContent() { return commentContent; }
    public void setCommentContent(String commentContent) { this.commentContent = commentContent; }
    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }
    public Integer getPostId() { return postId; }
    public void setPostId(Integer postId) { this.postId = postId; }
    public LocalDate getCommentDate() { return commentDate; }
    public void setCommentDate(LocalDate commentDate) { this.commentDate = commentDate; }
}
