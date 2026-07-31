import { Module } from "@nestjs/common";
import { ConfigModule, ConfigService } from "@nestjs/config";
import { JwtModule } from "@nestjs/jwt";
import { TypeOrmModule } from "@nestjs/typeorm";
import { SessionEntity } from "../sessions/session.entity";
import { UserEntity } from "../users/user.entity";
import { AuthController } from "./auth.controller";
import { AuthService } from "./auth.service";

@Module({
  imports: [
    TypeOrmModule.forFeature([SessionEntity, UserEntity]),
    JwtModule.registerAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => {
        const secret = config.get<string>("JWT_SECRET");
        if (!secret) {
          // Fail loudly rather than silently signing tokens with an empty
          // secret — a missing JWT_SECRET must never fall back to a
          // hardcoded default (Development Rule: "Do not expose API keys
          // in mobile code" / by extension, no hardcoded backend secrets).
          throw new Error(
            "JWT_SECRET is not set. Provide it via environment variable — see .env.example."
          );
        }
        return { secret };
      },
    }),
  ],
  controllers: [AuthController],
  providers: [AuthService],
  exports: [AuthService],
})
export class AuthModule {}
