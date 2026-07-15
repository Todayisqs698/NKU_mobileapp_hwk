import { ApiClient } from './ApiClient';
import { ApiResponse } from '../model/ApiResponse';
import { PostVO, CommentVO } from '../model/ForumModel';

interface PostBody { title: string; content: string }
interface CommentBody { content: string }

export class ForumApi {
  static async getPosts(): Promise<ApiResponse<PostVO[]>> {
    return ApiClient.get<PostVO[]>('/forum/posts');
  }

  static async createPost(title: string, content: string): Promise<ApiResponse<string>> {
    const body: PostBody = { title: title, content: content };
    return ApiClient.post<string>('/forum/posts', body);
  }

  static async deletePost(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/forum/posts/${id}`);
  }

  static async getComments(postId: number): Promise<ApiResponse<CommentVO[]>> {
    return ApiClient.get<CommentVO[]>(`/forum/posts/${postId}/comments`);
  }

  static async addComment(postId: number, content: string): Promise<ApiResponse<string>> {
    const body: CommentBody = { content: content };
    return ApiClient.post<string>(`/forum/posts/${postId}/comments`, body);
  }

  static async deleteComment(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/forum/comments/${id}`);
  }

  /** AI 问答 */
  static async aiChat(question: string): Promise<ApiResponse<AiReply>> {
    const body: AiChatBody = { question: question };
    return ApiClient.post<AiReply>('/forum/ai/chat', body);
  }
}

interface AiChatBody { question: string }
export interface AiReply {
  aiReply: string;
  imageBase64?: string;  // F1 Agent 生成的图表图片 (base64)
}
