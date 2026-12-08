FROM node:22-alpine AS frontend
WORKDIR /app/web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

FROM python:3.12-slim
WORKDIR /app
COPY api/ ./api/
COPY scripts/ ./scripts/
COPY research/ ./research/
COPY results/ ./results/
COPY docs/ ./docs/
COPY --from=frontend /app/web/dist ./web/dist
ENV HOST=0.0.0.0
CMD ["python", "-m", "api.server"]
