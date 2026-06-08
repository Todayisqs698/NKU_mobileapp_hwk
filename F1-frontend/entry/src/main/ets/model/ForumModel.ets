/** 帖子 */
export interface PostVO {
  postId: number;
  postTitle: string;
  postContent: string;
  userId: number;
  userName: string;
  postDate: string;
}

/** 评论 */
export interface CommentVO {
  commentId: number;
  commentContent: string;
  userId: number;
  userName: string;
  postId: number;
  commentDate: string;
}
