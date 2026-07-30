import { Module } from "@nestjs/common";
import { ConfigModule, ConfigService } from "@nestjs/config";
import { TypeOrmModule } from "@nestjs/typeorm";
import { HealthController } from "./health/health.controller";
import { AuthModule } from "./auth/auth.module";
import { UserEntity } from "./users/user.entity";
import { SessionEntity } from "./sessions/session.entity";

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: "postgres" as const,
        url: config.get<string>("DATABASE_URL"),
        entities: [UserEntity, SessionEntity],
        // Migrations only, never true in any environment beyond a
        // throwaway local sandbox — schema changes go through
        // migrations/*.sql, reviewed like any other change, so the schema
        // history stays auditable.
        synchronize: false,
        migrationsRun: false,
      }),
    }),
    AuthModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
