FROM node:20-alpine AS base
RUN apk add --no-cache openssl netcat-openbsd libc6-compat postgresql16-client
WORKDIR /app

# Stage 1: Install dependencies & build production Next.js
FROM base AS builder
COPY package.json package-lock.json* ./
COPY prisma ./prisma/
RUN npm ci
RUN npx prisma generate

COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
RUN npm run build

# Normalisasi line-ending entrypoint
RUN tr -d '\r' < /app/entrypoint.sh > /app/entrypoint_fixed.sh && \
    mv /app/entrypoint_fixed.sh /app/entrypoint.sh && \
    chmod +x /app/entrypoint.sh

# Stage 2: Production runner (non-root user + healthcheck)
FROM base AS runner
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/entrypoint.sh ./entrypoint.sh

RUN mkdir -p /app/public/uploads /backups && \
    chown -R nextjs:nodejs /app/public/uploads /app/.next /app/entrypoint.sh

USER nextjs

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/api/health || exit 1

ENTRYPOINT ["/app/entrypoint.sh"]
