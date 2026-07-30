import { Controller, Get } from "@nestjs/common";
import { AuthClientService } from "../auth/auth-client.service";

@Controller("health")
export class HealthController {
  constructor(private readonly authClient: AuthClientService) {}

  @Get()
  async check() {
    // Real dependency check, not just a liveness stub: the Gateway now
    // actually calls the Authentication service's own /health endpoint.
    // Additional downstream services (url-analysis, file-analysis, etc.)
    // are added to this aggregate as each one gets its own client module.
    const authHealthy = await this.authClient.checkHealth();

    return {
      status: authHealthy ? "ok" : "degraded",
      service: "api-gateway",
      dependencies: {
        authentication: authHealthy ? "ok" : "unreachable",
      },
    };
  }
}
