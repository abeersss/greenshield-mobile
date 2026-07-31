import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { ValidationPipe } from "@nestjs/common";
import { AppModule } from "./app.module";

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  // This service is internal-only (the API Gateway is the sole caller, and
  // the Gateway already validates every request body). This pipe is
  // defense-in-depth, not the primary control — but as of Sprint 3 this
  // service handles raw passwords in registerEmail/loginEmail, so it gets
  // its own validation rather than relying entirely on an upstream caller
  // behaving correctly.
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    })
  );

  const port = process.env.PORT ? Number(process.env.PORT) : 8081;
  await app.listen(port);
}

bootstrap();
