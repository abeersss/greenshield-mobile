import { Injectable } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";

export interface AppLinks {
  productWebsiteUrl: string | null;
  apiPublicUrl: string | null;
  supportUrl: string | null;
  statusPageUrl: string | null;
  privacyPolicyUrl: string | null;
  termsUrl: string | null;
  accountDeletionUrl: string | null;
  securityDisclosureUrl: string | null;
  supportEmail: string | null;
  securityEmail: string | null;
  privacyEmail: string | null;
  noReplyEmail: string | null;
}

/**
 * Single source of truth for every public-facing domain, URL, and email
 * address GreenShield uses — see docs/product/domain-and-service-map.md.
 *
 * Every value here comes from an environment variable, deliberately with NO
 * hardcoded domain literal anywhere in this file or its callers. A missing
 * env var resolves to `null` rather than a fallback string — in local
 * development, most of these are genuinely unset (there is no real support
 * page or status page to link to locally), and `null` is the honest answer
 * rather than a placeholder that looks real. Downstream consumers (the
 * mobile app, a future web frontend) are expected to treat `null` as
 * "not configured in this environment" and hide/disable the corresponding
 * UI, not to silently substitute a guessed URL.
 */
@Injectable()
export class AppLinksService {
  constructor(private readonly config: ConfigService) {}

  private get(key: string): string | null {
    return this.config.get<string>(key) ?? null;
  }

  getLinks(): AppLinks {
    return {
      productWebsiteUrl: this.get("PRODUCT_WEBSITE_URL"),
      apiPublicUrl: this.get("API_PUBLIC_URL"),
      supportUrl: this.get("SUPPORT_URL"),
      statusPageUrl: this.get("STATUS_PAGE_URL"),
      privacyPolicyUrl: this.get("PRIVACY_POLICY_URL"),
      termsUrl: this.get("TERMS_URL"),
      accountDeletionUrl: this.get("ACCOUNT_DELETION_URL"),
      securityDisclosureUrl: this.get("SECURITY_DISCLOSURE_URL"),
      supportEmail: this.get("SUPPORT_EMAIL"),
      securityEmail: this.get("SECURITY_EMAIL"),
      privacyEmail: this.get("PRIVACY_EMAIL"),
      noReplyEmail: this.get("NO_REPLY_EMAIL"),
    };
  }

  /** Comma-separated CORS allowlist, parsed into an array. Empty when unset. */
  getCorsAllowedOrigins(): string[] {
    const raw = this.get("CORS_ALLOWED_ORIGINS");
    if (!raw) return [];
    return raw
      .split(",")
      .map((origin) => origin.trim())
      .filter((origin) => origin.length > 0);
  }
}
