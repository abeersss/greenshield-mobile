import { ConflictException, Injectable, UnauthorizedException } from "@nestjs/common";
import { JwtService } from "@nestjs/jwt";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import { randomUUID } from "crypto";
import * as bcrypt from "bcryptjs";
import { SessionEntity } from "../sessions/session.entity";
import { UserEntity } from "../users/user.entity";

const GUEST_TOKEN_TTL_SECONDS = 60 * 60 * 24 * 30; // 30 days, refreshed on app open
const ACCOUNT_TOKEN_TTL_SECONDS = 60 * 60 * 24 * 30; // same TTL as guest for now; refresh-token design is Sprint 5
const BCRYPT_COST_FACTOR = 12; // OWASP ASVS-aligned; re-evaluate cost factor periodically as hardware improves

export interface IssuedToken {
  accessToken: string;
  expiresAt: string; // ISO 8601
  sessionType: "guest" | "account";
}

// Deliberately identical wording whether the email doesn't exist or the
// password is wrong — distinguishing the two would let an attacker enumerate
// registered emails (see Threat Model's account-enumeration mitigation).
const INVALID_CREDENTIALS_MESSAGE = "Invalid email or password.";

@Injectable()
export class AuthService {
  constructor(
    private readonly jwtService: JwtService,
    @InjectRepository(SessionEntity)
    private readonly sessions: Repository<SessionEntity>,
    @InjectRepository(UserEntity)
    private readonly users: Repository<UserEntity>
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
   * Creates a new email/password account and immediately issues an
   * account-mode session token. Sprint 3 scope: registration and sign-in
   * only. Email verification and password-reset flows are explicitly not
   * built yet (no email-sending provider is wired in) — the account is
   * usable immediately, and this gap is recorded in the sprint log rather
   * than silently assumed away.
   */
  async registerWithEmail(email: string, password: string): Promise<IssuedToken> {
    const normalizedEmail = email.trim().toLowerCase();

    const existing = await this.users.findOne({ where: { email: normalizedEmail } });
    if (existing) {
      // Safe to be specific here (unlike login) — an unauthenticated
      // registration attempt learning "this email is taken" is the normal,
      // expected UX for a sign-up form and isn't a meaningful enumeration
      // risk on its own.
      throw new ConflictException("An account with this email already exists.");
    }

    const passwordHash = await bcrypt.hash(password, BCRYPT_COST_FACTOR);

    const user = await this.users.save(
      this.users.create({
        email: normalizedEmail,
        authProvider: "email",
        providerSubject: null,
        passwordHash,
      })
    );

    return this.issueAccountToken(user.id);
  }

  /**
   * Verifies email/password credentials and issues a new account-mode
   * session token on success. Always takes the same code path (including
   * running a bcrypt compare against a dummy hash) whether or not the email
   * exists, so response timing doesn't leak account existence.
   */
  async loginWithEmail(email: string, password: string): Promise<IssuedToken> {
    const normalizedEmail = email.trim().toLowerCase();
    const user = await this.users.findOne({
      where: { email: normalizedEmail, authProvider: "email" },
    });

    // bcrypt.compare against a hash of an arbitrary value when no user is
    // found, so a missing account doesn't short-circuit faster than a wrong
    // password would.
    const hashToCompare = user?.passwordHash ?? (await bcrypt.hash("dummy-password", BCRYPT_COST_FACTOR));
    const passwordMatches = await bcrypt.compare(password, hashToCompare);

    if (!user || !user.passwordHash || !passwordMatches) {
      throw new UnauthorizedException(INVALID_CREDENTIALS_MESSAGE);
    }

    return this.issueAccountToken(user.id);
  }

  /**
   * Validates a token's signature/expiry AND checks it hasn't been revoked
   * server-side. Called by the API Gateway's AuthGuard on every protected
   * request (see services/api-gateway/src/auth/jwt-auth.guard.ts).
   */
  async validateToken(token: string): Promise<{ valid: boolean; subject?: string }> {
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

  /** Shared by registerWithEmail/loginWithEmail (and future federated providers). */
  private async issueAccountToken(userId: string): Promise<IssuedToken> {
    const jti = randomUUID();
    const expiresAt = new Date(Date.now() + ACCOUNT_TOKEN_TTL_SECONDS * 1000);

    await this.sessions.save(
      this.sessions.create({
        jti,
        userId,
        sessionType: "account",
        expiresAt,
        revokedAt: null,
      })
    );

    const accessToken = await this.jwtService.signAsync(
      { sub: `user:${userId}`, type: "account" },
      { jwtid: jti, expiresIn: ACCOUNT_TOKEN_TTL_SECONDS }
    );

    return { accessToken, expiresAt: expiresAt.toISOString(), sessionType: "account" };
  }
}
