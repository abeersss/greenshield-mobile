import { CanActivate, ExecutionContext, Injectable, UnauthorizedException } from "@nestjs/common";
import { Request } from "express";
import { AuthClientService } from "./auth-client.service";

/**
 * Delegates real validation to the Authentication service on every request
 * (see AuthClientService) rather than verifying the JWT locally. This is a
 * deliberate Sprint 2 trade-off: it costs an extra internal network hop per
 * protected request, but it means session revocation (a required
 * account-design feature) takes effect immediately everywhere, with no
 * risk of the Gateway trusting a token the Authentication service has since
 * revoked. Revisit for a cached/JWKS-based local-verification optimization
 * once real traffic volume justifies it — tracked as a Sprint 3+ perf item,
 * not a correctness concern.
 */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly authClient: AuthClientService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<Request>();
    const authHeader = request.headers["authorization"];

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      throw new UnauthorizedException("Missing bearer token");
    }

    const token = authHeader.slice("Bearer ".length);
    const result = await this.authClient.validateToken(token);

    if (!result.valid) {
      throw new UnauthorizedException("Invalid or revoked session");
    }

    // Attach the validated subject for downstream handlers/authorization
    // checks (e.g., per-request ownership checks per the Threat Model).
    (request as Request & { subject?: string }).subject = result.subject;
    return true;
  }
}
