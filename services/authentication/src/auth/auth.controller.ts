import { Body, Controller, HttpCode, Post } from "@nestjs/common";
import { IsEmail, IsJWT, MinLength } from "class-validator";
import { AuthService, IssuedToken } from "./auth.service";

class ValidateTokenDto {
  @IsJWT()
  token!: string;
}

class EmailRegisterDto {
  @IsEmail()
  email!: string;

  // 10 chars minimum — long-passphrase-friendly rather than a composition
  // rule (arbitrary uppercase/symbol requirements push users toward
  // predictable substitutions without meaningfully raising entropy; see
  // NIST SP 800-63B §5.1.1.2, which this policy follows).
  @MinLength(10)
  password!: string;
}

class EmailLoginDto {
  @IsEmail()
  email!: string;

  @MinLength(1)
  password!: string;
}

/**
 * Internal-facing endpoints called by the API Gateway (not exposed directly
 * to mobile clients — the Gateway is the only caller, per the architecture's
 * "API Gateway ↔ internal services" trust boundary in the Threat Model).
 */
@Controller("auth")
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post("guest")
  @HttpCode(201)
  async issueGuest(): Promise<IssuedToken> {
    return this.authService.issueGuestToken();
  }

  @Post("register/email")
  @HttpCode(201)
  async registerEmail(@Body() dto: EmailRegisterDto): Promise<IssuedToken> {
    return this.authService.registerWithEmail(dto.email, dto.password);
  }

  @Post("login/email")
  @HttpCode(200)
  async loginEmail(@Body() dto: EmailLoginDto): Promise<IssuedToken> {
    return this.authService.loginWithEmail(dto.email, dto.password);
  }

  @Post("validate")
  @HttpCode(200)
  async validate(@Body() dto: ValidateTokenDto) {
    return this.authService.validateToken(dto.token);
  }
}
