import { Test, TestingModule } from "@nestjs/testing";
import { ConfigService } from "@nestjs/config";
import { AppLinksService } from "./app-links.service";

describe("AppLinksService", () => {
  let service: AppLinksService;
  const configMock = { get: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [AppLinksService, { provide: ConfigService, useValue: configMock }],
    }).compile();

    service = module.get<AppLinksService>(AppLinksService);
  });

  it("returns null for every link when no env vars are set — never a hardcoded fallback", () => {
    configMock.get.mockReturnValue(undefined);
    expect(service.getLinks()).toEqual({
      productWebsiteUrl: null,
      apiPublicUrl: null,
      supportUrl: null,
      statusPageUrl: null,
      privacyPolicyUrl: null,
      termsUrl: null,
      accountDeletionUrl: null,
      securityDisclosureUrl: null,
      supportEmail: null,
      securityEmail: null,
      privacyEmail: null,
      noReplyEmail: null,
    });
  });

  it("passes through whatever value ConfigService provides, unmodified", () => {
    configMock.get.mockImplementation((key: string) =>
      key === "SUPPORT_URL" ? "https://support.cyberabeer.com" : undefined
    );
    expect(service.getLinks().supportUrl).toBe("https://support.cyberabeer.com");
    expect(service.getLinks().privacyPolicyUrl).toBeNull();
  });

  describe("getCorsAllowedOrigins", () => {
    it("returns an empty array when unset", () => {
      configMock.get.mockReturnValue(undefined);
      expect(service.getCorsAllowedOrigins()).toEqual([]);
    });

    it("parses a comma-separated list and trims whitespace", () => {
      configMock.get.mockReturnValue("https://a.example.com, https://b.example.com ,https://c.example.com");
      expect(service.getCorsAllowedOrigins()).toEqual([
        "https://a.example.com",
        "https://b.example.com",
        "https://c.example.com",
      ]);
    });
  });
});
