import { Test, TestingModule } from "@nestjs/testing";
import { HealthController } from "./health.controller";
import { AuthClientService } from "../auth/auth-client.service";

describe("HealthController", () => {
  let controller: HealthController;
  const authClientMock = { checkHealth: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [{ provide: AuthClientService, useValue: authClientMock }],
    }).compile();

    controller = module.get<HealthController>(HealthController);
  });

  it("reports ok when the authentication service is reachable", async () => {
    authClientMock.checkHealth.mockResolvedValueOnce(true);
    await expect(controller.check()).resolves.toEqual({
      status: "ok",
      service: "api-gateway",
      dependencies: { authentication: "ok" },
    });
  });

  it("reports degraded when the authentication service is unreachable", async () => {
    authClientMock.checkHealth.mockResolvedValueOnce(false);
    await expect(controller.check()).resolves.toEqual({
      status: "degraded",
      service: "api-gateway",
      dependencies: { authentication: "unreachable" },
    });
  });
});
