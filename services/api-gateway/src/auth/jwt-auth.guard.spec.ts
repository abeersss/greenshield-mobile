import { ExecutionContext, UnauthorizedException } from "@nestjs/common";
import { JwtAuthGuard } from "./jwt-auth.guard";
import { AuthClientService } from "./auth-client.service";

function mockContext(headers: Record<string, string>): ExecutionContext {
  return {
    switchToHttp: () => ({
      getRequest: () => ({ headers }),
    }),
  } as unknown as ExecutionContext;
}

describe("JwtAuthGuard", () => {
  const authClientMock = { validateToken: jest.fn() } as unknown as AuthClientService;
  const guard = new JwtAuthGuard(authClientMock);

  beforeEach(() => jest.clearAllMocks());

  it("rejects requests with no Authorization header", async () => {
    await expect(guard.canActivate(mockContext({}))).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it("rejects a token the Authentication service reports invalid", async () => {
    (authClientMock.validateToken as jest.Mock).mockResolvedValueOnce({ valid: false });
    await expect(
      guard.canActivate(mockContext({ authorization: "Bearer bad.token" }))
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it("allows a token the Authentication service confirms valid", async () => {
    (authClientMock.validateToken as jest.Mock).mockResolvedValueOnce({
      valid: true,
      subject: "guest:abc",
    });
    await expect(
      guard.canActivate(mockContext({ authorization: "Bearer good.token" }))
    ).resolves.toBe(true);
  });
});
