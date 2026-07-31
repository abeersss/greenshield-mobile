import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { ValidationPipe } from "@nestjs/common";
import { AppModule } from "./app.module";
import { AppLinksService } from "./config/app-links.service";

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // Reject unknown/extra fields on every request body by default — part of the
  // "minimum necessary data" and threat-intel-payload-schema-enforcement
  // commitments in the Threat Model and Privacy Impact Assessment.
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    })
  );

  // CORS allowlist is entirely environment-driven — see
  // docs/product/domain-and-service-map.md. No domain is hardcoded here:
  // an empty CORS_ALLOWED_ORIGINS (the default) leaves CORS disabled, which
  // is the correct, safe default for a native-mobile-only client with no
  // browser-based caller yet.
  const appLinks = app.get(AppLinksService);
  const corsOrigins = appLinks.getCorsAllowedOrigins();
  if (corsOrigins.length > 0) {
    app.enableCors({ origin: corsOrigins });
  }

  const port = process.env.PORT ? Number(process.env.PORT) : 8080;
  await app.listen(port);
}

bootstrap();
