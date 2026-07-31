import { Controller, Get } from "@nestjs/common";
import { AppLinks, AppLinksService } from "./app-links.service";

/**
 * Public, unauthenticated endpoint so the mobile app (and any future web
 * frontend) never needs its own hardcoded copy of support/legal/status
 * URLs — it asks the Gateway, which reads them from environment
 * configuration. See docs/product/domain-and-service-map.md.
 */
@Controller("config")
export class AppLinksController {
  constructor(private readonly appLinks: AppLinksService) {}

  @Get("app-links")
  getAppLinks(): AppLinks {
    return this.appLinks.getLinks();
  }
}
