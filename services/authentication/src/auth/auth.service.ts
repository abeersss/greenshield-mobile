import { Injectable } from "@nestjs/common";
import { JwtService } from "@nestjs/jwt";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import { randomUUID } from "crypto";
import { SessionEntity } from "../sessions/session.entity";

const GUEST_TOKEN_TTL_SECONDS = 60 * 60 * 24 * 30; // 30 days, refreshed on app open

export interface IssuedToken {
  accessToken: string;
  expiresAt: string; // ISO 8601
  sessionType: "guest" | "account";
}

@Injectable()
export class AuthService {
  constructor(
    private readonly jwtService: JwtService,
    @InjectRepository(SessionEntity)
    private readonly sessions: Repository<SessionEntity>
  ) {}

  /**
   * Issues a guest-mode token. Guest mode is deliberately account-less: no
   * UserEntity row is created, per the brief's requirement that basic local
   * cleaning features never require account creation. The token still gets
   * a Session row so it can be individually revoked (e.g., if abuse is
   * detected against the API Gateway's rate limiter).
   */
  async issueGuestToken(): Promise<IssuedToken> {
    const jti = randomUUID();
    const expiresAt = new Date(Date.now() + GUEST_TOKEN_TTL_SECONDS * 1000);

    await this.sessions.save(
      this.sessions.create({
        jti,
        userId: null,
        sessionType: "guest",
        expiresAt,
        revokedAt: null,
      })
    );

    const accessToken = await this.jwtService.signAsync(
      { sub: `guest:${jti}`, type: "guest" },
      { jwtid: jti, expiresIn: GUEST_TOKEN_TTL_SECONDS }
    );

    return { accessToken, expiresAt: expiresAt.toISOString(), sessionType: "guest" };
  }

  /**
   * Validates a token's signature/expiry AND checks it hasn't been revoked
   * server-side. Called by the API Gateway's AuthGuard on every protected
   * request (see services/api-gateway/src/auth/jwt-auth.guard.ts).
   */
  async validateToken(token: string): Promise<{ valid: boolean; subject?: string } > {
    let payload: { sub: string; jti?: string };
    try {
      payload = await this.jwtService.verifyAsync(token);
    } catch {
      return { valid: false };
    }

    if (!payload.jti) {
      return { valid: false };
    }

    const session = await this.sessions.findOne({ where: { jti: payload.jti } });
    if (!session || session.revokedAt) {
      return { valid: false };
    }

    return { valid: true, subject: payload.sub };
  }

  /** Session revocation — required by the brief's account-design section. */
  async revokeSession(jti: string): Promise<void> {
    await this.sessions.update({ jti }, { revokedAt: new Date() });
  }
}
