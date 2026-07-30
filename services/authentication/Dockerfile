# Sprint 2 development image. Multi-stage build hardened before first
# deployment (non-root user, pinned base digest, distroless/slim runtime
# image) — tracked as a DevSecOps task alongside the CI signed-build gate.

FROM node:20-alpine AS build
WORKDIR /app
COPY package.json ./
RUN npm install
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
EXPOSE 8081
CMD ["node", "dist/main.js"]
