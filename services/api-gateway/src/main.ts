import "reflect-metadata";
import { NestFactory } from "@nestjs/core";
import { ValidationPipe } from "@nestjs/common";
import { AppModule } from "./app.module";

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

  const port = process.env.PORT ? Number(process.env.PORT) : 8080;
  await app.listen(port);
}

bootstrap();
