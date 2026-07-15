package com.f1.controller;

import com.f1.entity.Comment;
import com.f1.entity.Post;
import com.f1.mapper.CommentMapper;
import com.f1.mapper.PostMapper;
import com.f1.utils.DeepSeekApiUtil;
import com.f1.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/forum")
public class ForumController {

    @Autowired private PostMapper postMapper;
    @Autowired private CommentMapper commentMapper;
    @Autowired private DeepSeekApiUtil deepSeekApiUtil;

    // ═══════════════════════ POST ═══════════════════════

    @GetMapping("/posts")
    public Result<?> listPosts() {
        return Result.ok(postMapper.getAllPosts());
    }

    @GetMapping("/posts/{id}")
    public Result<?> getPost(@PathVariable Integer id) {
        return Result.ok(postMapper.getPostById(id));
    }

    @PostMapping("/posts")
    public Result<?> createPost(@RequestBody Map<String, String> body, HttpServletRequest req) {
        Post p = new Post();
        p.setPostTitle(body.get("title"));
        p.setPostContent(body.get("content"));
        p.setUserId((Integer) req.getAttribute("userId"));
        p.setPostDate(LocalDate.now());
        postMapper.insert(p);
        return Result.ok("发布成功");
    }

    @DeleteMapping("/posts/{id}")
    public Result<?> deletePost(@PathVariable Integer id, HttpServletRequest req) {
        Integer owner = postMapper.getPostOwner(id);
        if (owner == null) return Result.error("帖子不存在");
        String role = (String) req.getAttribute("userRole");
        Integer userId = (Integer) req.getAttribute("userId");
        // 仅自己或 Admin 可删除
        if (!userId.equals(owner) && !"Admin".equals(role)) {
            return Result.error("无权删除他人帖子");
        }
        postMapper.deletePost(id);
        return Result.ok("帖子已删除");
    }

    // ═══════════════════════ COMMENT ═══════════════════════

    @GetMapping("/posts/{postId}/comments")
    public Result<?> listComments(@PathVariable Integer postId) {
        return Result.ok(commentMapper.getCommentsByPost(postId));
    }

    @PostMapping("/posts/{postId}/comments")
    public Result<?> addComment(@PathVariable Integer postId, @RequestBody Map<String, String> body,
                                 HttpServletRequest req) {
        Comment c = new Comment();
        c.setCommentContent(body.get("content"));
        c.setUserId((Integer) req.getAttribute("userId"));
        c.setPostId(postId);
        c.setCommentDate(LocalDate.now());
        commentMapper.insert(c);
        return Result.ok("评论成功");
    }

    @DeleteMapping("/comments/{id}")
    public Result<?> deleteComment(@PathVariable Integer id, HttpServletRequest req) {
        Integer owner = commentMapper.getCommentOwner(id);
        if (owner == null) return Result.error("评论不存在");
        String role = (String) req.getAttribute("userRole");
        Integer userId = (Integer) req.getAttribute("userId");
        if (!userId.equals(owner) && !"Admin".equals(role)) {
            return Result.error("无权删除他人评论");
        }
        commentMapper.deleteComment(id);
        return Result.ok("评论已删除");
    }

    // ═══════════════════════ AI Chat (DeepSeek) ═══════════════════════

    @PostMapping("/ai/chat")
    public Result<?> aiChat(@RequestBody Map<String, String> body) {
        String question = body.get("question");
        if (question == null || question.trim().isEmpty()) {
            return Result.error("问题不能为空");
        }
        try {
            Map<String, String> agentResult = deepSeekApiUtil.chat(question.trim());
            Map<String, String> data = new LinkedHashMap<>();
            data.put("aiReply", agentResult.get("reply"));
            if (agentResult.containsKey("imageBase64")) {
                data.put("imageBase64", agentResult.get("imageBase64"));
            }
            return Result.ok("请求成功", data);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
}
