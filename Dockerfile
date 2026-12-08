FROM node:22.18.0-bookworm-slim AS base
WORKDIR /app

FROM base AS tests
COPY server/package.json server/package-lock.json ./server/
RUN npm --prefix server ci
COPY server/ ./server/

FROM tests AS server-build
RUN npm --prefix server run build && npm --prefix server prune --omit=dev

FROM base AS client-build
COPY client/package.json client/package-lock.json ./client/
RUN npm --prefix client ci
COPY client/ ./client/
RUN VITE_API_BASE_URL=/api npm --prefix client run build

FROM base AS app
COPY --from=server-build /app/server /app/server
COPY --from=client-build /app/client/dist /app/client/dist
ENV EIRENE_CLIENT_DIR=/app/client/dist
WORKDIR /app/server
USER node
EXPOSE 5000
CMD ["node", "dist/index.js"]
