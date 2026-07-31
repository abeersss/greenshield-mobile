import { Test, TestingModule } from "@nestjs/testing";
import { AppLinksController } from "./app-links.controller";
import { AppLinksService } from "./app-links.service";

describe("AppLinksController", () => {
  let controller: AppLinksController;
  const appLinksMock = { getLinks: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AppLinksController],
      providers: [{ provide: AppLinksService, useValue: appLinksMock }],
    }).compile();

    controller = module.get<AppLinksController>(AppLinksController);
  });

  it("returns exactly what AppLinksService.getLinks() provides", () => {
    const links = { productWebsiteUrl: "https://greenshield.cyberabeer.com" } as never;
    appLinksMock.getLinks.mockReturnValueOnce(links);
    expect(controller.getAppLinks()).toBe(links);
  });
});
