import { Controller, Get, Req, UseGuards } from "@nestjs/common";
import { Request } from "express";
import { JwtAuthGuard } from "../auth/jwt-auth.guard";

/**
 * Minimal protected route proving the end-to-end auth wiring works: no
 * bearer token (or a revoked one) → 401 from JwtAuthGuard; a valid guest or
 * account token → 200 with the validated subject. Real profile data is
 * added once the account-management endpoints exist (Sprint 5).
 */
@Controller("me")
export class MeController {
  @Get()
  @UseGuards(JwtAuthGuard)
  getSelf(@Req() request: Request & { subject?: string }) {
    return { subject: request.subject };
  }
}
