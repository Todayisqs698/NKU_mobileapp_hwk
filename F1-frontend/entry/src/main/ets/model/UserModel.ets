/**
 * UserInfo — login response + /api/auth/me
 * 来源: UserInfoDTO (backend)
 */
export interface UserInfo {
  userId: number;
  userName: string;
  userRole: string;
  teamId: number | null;
  token: string;
  email?: string;
  phone?: string;
  address?: string;
}

/**
 * Login request body
 */
export interface LoginRequest {
  username: string;
  password: string;
}
