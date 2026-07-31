import { Test, TestingModule } from "@nestjs/testing";
import { JwtService } from "@nestjs/jwt";
import { getRepositoryToken } from "@nestjs/typeorm";
import { ConflictException, UnauthorizedException } from "@nestjs/common";
import * as bcrypt from "bcryptjs";
import { AuthService } from "./auth.service";
import { SessionEntity } from "../sessions/session.entity";
import { UserEntity } from "../users/user.entity";

describe("AuthService", () => {
  let service: AuthService;
  const sessionsRepoMock = {
    create: jest.fn((data) => data),
    save: jest.fn(async (data) => data),
    findOne: jest.fn(),
    update: jest.fn(),
  };
  const usersRepoMock = {
    create: jest.fn((data) => data),
    save: jest.fn(async (data) => ({ id: "user-1", ...data })),
    findOne: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: JwtService,
          useValue: {
            signAsync: jest.fn(async () => "signed.jwt.token"),
            verifyAsync: jest.fn(async () => ({ sub: "guest:abc", jti: "abc" })),
          },
        },
        { provide: getRepositoryToken(SessionEntity), useValue: sessionsRepoMock },
        { provide: getRepositoryToken(UserEntity), useValue: usersRepoMock },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
  });

  it("issues a guest token and records a session row", async () => {
    const result = await service.issueGuestToken();
    expect(result.accessToken).toBe("signed.jwt.token");
    expect(result.sessionType).toBe("guest");
    expect(sessionsRepoMock.save).toHaveBeenCalledTimes(1);
  });

  it("rejects a token whose session was revoked", async () => {
    sessionsRepoMock.findOne.mockResolvedValueOnce({ jti: "abc", revokedAt: new Date() });
    const result = await service.validateToken("some.jwt.token");
    expect(result.valid).toBe(false);
  });

  it("accepts a token with a live, non-revoked session", async () => {
    sessionsRepoMock.findOne.mockResolvedValueOnce({ jti: "abc", revokedAt: null });
    const result = await service.validateToken("some.jwt.token");
    expect(result.valid).toBe(true);
    expect(result.subject).toBe("guest:abc");
  });

  describe("registerWithEmail", () => {
    it("creates an account and issues an account-mode token", async () => {
      usersRepoMock.findOne.mockResolvedValueOnce(null);
      const result = await service.registerWithEmail("New@Example.com", "a-long-enough-passphrase");

      expect(usersRepoMock.findOne).toHaveBeenCalledWith({
        where: { email: "new@example.com" },
      });
      expect(usersRepoMock.save).toHaveBeenCalledTimes(1);
      const savedArg = usersRepoMock.save.mock.calls[0][0];
      expect(savedArg.email).toBe("new@example.com");
      expect(savedArg.authProvider).toBe("email");
      expect(savedArg.passwordHash).not.toBe("a-long-enough-passphrase"); // never store plaintext
      expect(result.sessionType).toBe("account");
      expect(sessionsRepoMock.save).toHaveBeenCalledTimes(1);
    });

    it("rejects registration when the email is already taken", async () => {
      usersRepoMock.findOne.mockResolvedValueOnce({ id: "existing-user" });
      await expect(
        service.registerWithEmail("taken@example.com", "a-long-enough-passphrase")
      ).rejects.toBeInstanceOf(ConflictException);
      expect(usersRepoMock.save).not.toHaveBeenCalled();
    });
  });

  describe("loginWithEmail", () => {
    it("issues an account-mode token for correct credentials", async () => {
      const passwordHash = await bcrypt.hash("correct-passphrase", 4); // low cost factor, test speed only
      usersRepoMock.findOne.mockResolvedValueOnce({
        id: "user-1",
        email: "user@example.com",
        authProvider: "email",
        passwordHash,
      });

      const result = await service.loginWithEmail("user@example.com", "correct-passphrase");
      expect(result.sessionType).toBe("account");
    });

    it("rejects an unknown email with a generic error", async () => {
      usersRepoMock.findOne.mockResolvedValueOnce(null);
      await expect(
        service.loginWithEmail("nobody@example.com", "whatever-password")
      ).rejects.toBeInstanceOf(UnauthorizedException);
    });

    it("rejects a wrong password with the same generic error", async () => {
      const passwordHash = await bcrypt.hash("correct-passphrase", 4);
      usersRepoMock.findOne.mockResolvedValueOnce({
        id: "user-1",
        email: "user@example.com",
        authProvider: "email",
        passwordHash,
      });

      await expect(
        service.loginWithEmail("user@example.com", "wrong-passphrase")
      ).rejects.toBeInstanceOf(UnauthorizedException);
    });
  });
});
