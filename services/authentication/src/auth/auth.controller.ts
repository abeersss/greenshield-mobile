import { Body, Controller, HttpCode, Post } from "@nestjs/common";
import { IsJWT } from "class-validator";
import { AuthService, IssuedToken } from "./auth.service";

class ValidateTokenDto {
  @IsJWT()
  token!: string;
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

  @Post("validate")
  @HttpCode(200)
  async validate(@Body() dto: ValidateTokenDto) {
    return this.authService.validateToken(dto.token);
  }
}
