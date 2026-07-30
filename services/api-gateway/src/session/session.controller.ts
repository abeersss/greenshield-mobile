import { Controller, HttpCode, Post } from "@nestjs/common";
import { AuthClientService, IssuedToken } from "../auth/auth-client.service";

/**
 * Client-facing entry point for guest-mode session creation. This is the
 * real routing path exercised on first app open when the user has not
 * signed in: mobile client → API Gateway (this controller) → Authentication
 * service → Postgres session row → signed JWT returned back through the
 * Gateway to the client.
 */
@Controller("session")
export class SessionController {
  constructor(private readonly authClient: AuthClientService) {}

  @Post("guest")
  @HttpCode(201)
  async createGuestSession(): Promise<IssuedToken> {
    return this.authClient.issueGuestToken();
  }
}
