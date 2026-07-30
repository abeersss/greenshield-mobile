import { Injectable, Logger } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { HttpService } from "@nestjs/axios";
import { firstValueFrom } from "rxjs";

export interface IssuedToken {
  accessToken: string;
  expiresAt: string;
  sessionType: "guest" | "account";
}

export interface TokenValidation {
  valid: boolean;
  subject?: string;
}

/**
 * The API Gateway never issues or verifies tokens itself — that stays the
 * Authentication service's job, so there is exactly one place in the system
 * that owns session state and revocation (see Threat Model's "Broken
 * object-level authorization" mitigation and the Authentication service's
 * SessionEntity). This client makes the real internal HTTP calls between
 * the two services.
 */
@Injectable()
export class AuthClientService {
  private readonly logger = new Logger(AuthClientService.name);
  private readonly baseUrl: string;

  constructor(
    private readonly http: HttpService,
    private readonly config: ConfigService
  ) {
    this.baseUrl = this.config.get<string>("AUTH_SERVICE_URL") ?? "http://localhost:8081";
  }

  async issueGuestToken(): Promise<IssuedToken> {
    const response = await firstValueFrom(
      this.http.post<IssuedToken>(`${this.baseUrl}/auth/guest`)
    );
    return response.data;
  }

  async validateToken(token: string): Promise<TokenValidation> {
    try {
      const response = await firstValueFrom(
        this.http.post<TokenValidation>(`${this.baseUrl}/auth/validate`, { token })
      );
      return response.data;
    } catch (err) {
      // A downstream failure must never be treated as "authenticated" —
      // fail closed, not open.
      this.logger.warn(`Authentication service validate call failed: ${(err as Error).message}`);
      return { valid: false };
    }
  }

  async checkHealth(): Promise<boolean> {
    try {
      await firstValueFrom(this.http.get(`${this.baseUrl}/health`, { timeout: 3000 }));
      return true;
    } catch {
      return false;
    }
  }
}
