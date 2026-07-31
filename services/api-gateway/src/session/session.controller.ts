import { Body, Controller, HttpCode, Post } from "@nestjs/common";
import { IsEmail, MinLength } from "class-validator";
import { AuthClientService, IssuedToken } from "../auth/auth-client.service";

class EmailRegisterRequest {
  @IsEmail()
  email!: string;

  @MinLength(10)
  password!: string;
}

class EmailLoginRequest {
  @IsEmail()
  email!: string;

  @MinLength(1)
  password!: string;
}

/**
 * Client-facing entry point for session creation: guest mode and, as of
 * Sprint 3, email/password sign-up and sign-in. This is the real routing
 * path exercised on first app open: mobile client → API Gateway (this
 * controller) → Authentication service → Postgres → signed JWT returned
 * back through the Gateway to the client.
 *
 * Validation happens here too (not just in the Authentication service) —
 * defense in depth per the Threat Model, and it means a malformed request
 * gets rejected with a clear 400 before an internal service call is even made.
 */
@Controller("session")
export class SessionController {
  constructor(private readonly authClient: AuthClientService) {}

  @Post("guest")
  @HttpCode(201)
  async createGuestSession(): Promise<IssuedToken> {
    return this.authClient.issueGuestToken();
  }

  @Post("email/register")
  @HttpCode(201)
  async registerEmail(@Body() dto: EmailRegisterRequest): Promise<IssuedToken> {
    return this.authClient.registerWithEmail(dto.email, dto.password);
  }

  @Post("email/login")
  @HttpCode(200)
  async loginEmail(@Body() dto: EmailLoginRequest): Promise<IssuedToken> {
    return this.authClient.loginWithEmail(dto.email, dto.password);
  }
}
