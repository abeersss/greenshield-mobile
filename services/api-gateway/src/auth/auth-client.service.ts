import {
  BadRequestException,
  ConflictException,
  HttpException,
  Injectable,
  InternalServerErrorException,
  Logger,
  UnauthorizedException,
} from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { HttpService } from "@nestjs/axios";
import { AxiosError } from "axios";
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

  async registerWithEmail(email: string, password: string): Promise<IssuedToken> {
    try {
      const response = await firstValueFrom(
        this.http.post<IssuedToken>(`${this.baseUrl}/auth/register/email`, { email, password })
      );
      return response.data;
    } catch (err) {
      throw this.translateUpstreamError(err as AxiosError, "register");
    }
  }

  async loginWithEmail(email: string, password: string): Promise<IssuedToken> {
    try {
      const response = await firstValueFrom(
        this.http.post<IssuedToken>(`${this.baseUrl}/auth/login/email`, { email, password })
      );
      return response.data;
    } catch (err) {
      throw this.translateUpstreamError(err as AxiosError, "login");
    }
  }

  /**
   * Unlike validateToken (which fails closed and swallows every downstream
   * error into `valid: false`, by design — an auth *check* must never treat
   * "the auth service is unreachable" as "authenticated"), register/login
   * are user-facing actions: the caller needs to know *why* it failed
   * (duplicate email, wrong password, bad input) to show the right message.
   * This maps the Authentication service's real HTTP status back onto the
   * Gateway's response rather than collapsing every failure into one code.
   */
  private translateUpstreamError(err: AxiosError, action: "register" | "login"): HttpException {
    const status = err.response?.status;
    const upstreamMessage = (err.response?.data as { message?: string } | undefined)?.message;

    if (status === 409) {
      return new ConflictException(upstreamMessage ?? "An account with this email already exists.");
    }
    if (status === 401) {
      return new UnauthorizedException(upstreamMessage ?? "Invalid email or password.");
    }
    if (status === 400) {
      return new BadRequestException(upstreamMessage ?? "Invalid request.");
    }

    this.logger.error(`Authentication service ${action} call failed: ${err.message}`);
    return new InternalServerErrorException("Unable to complete this request right now.");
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
