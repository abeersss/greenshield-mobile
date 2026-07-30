import { Test, TestingModule } from "@nestjs/testing";
import { JwtService } from "@nestjs/jwt";
import { getRepositoryToken } from "@nestjs/typeorm";
import { AuthService } from "./auth.service";
import { SessionEntity } from "../sessions/session.entity";

describe("AuthService", () => {
  let service: AuthService;
  const sessionsRepoMock = {
    create: jest.fn((data) => data),
    save: jest.fn(async (data) => data),
    findOne: jest.fn(),
    update: jest.fn(),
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
});
