import { Module } from "@nestjs/common";
import { HttpModule } from "@nestjs/axios";
import { AuthClientService } from "./auth-client.service";
import { JwtAuthGuard } from "./jwt-auth.guard";

@Module({
  imports: [HttpModule],
  providers: [AuthClientService, JwtAuthGuard],
  exports: [AuthClientService, JwtAuthGuard],
})
export class AuthClientModule {}
