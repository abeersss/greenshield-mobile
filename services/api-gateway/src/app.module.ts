import { Module } from "@nestjs/common";
import { ConfigModule } from "@nestjs/config";
import { ThrottlerModule } from "@nestjs/throttler";
import { HealthController } from "./health/health.controller";
import { AuthClientModule } from "./auth/auth-client.module";
import { SessionController } from "./session/session.controller";
import { MeController } from "./me/me.controller";
import { AppLinksModule } from "./config/app-links.module";

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    // Baseline rate limiting — tightened per-route in later sprints once
    // real traffic patterns for URL/file-analysis endpoints are known.
    ThrottlerModule.forRoot([
      {
        ttl: 60_000,
        limit: 100,
      },
    ]),
    AuthClientModule,
    AppLinksModule,
  ],
  controllers: [HealthController, SessionController, MeController],
})
export class AppModule {}
