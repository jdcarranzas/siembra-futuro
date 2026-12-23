# syntax=docker/dockerfile:1
# Imagen multi-etapa de Siembra Futuro (OPS-01, ADR-001).

# Única versión de Node del proyecto: la usan la app y las herramientas de `just check`.
ARG NODE_IMAGE=node:24-alpine@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f

# 1) Dependencias (capa cacheada mientras no cambie package-lock.json)
FROM ${NODE_IMAGE} AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

# 2) Herramientas: código fuente + todas las dependencias.
#    La usa el servicio `migrate` (drizzle-kit, seed, índice RAG).
FROM deps AS tools
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1

# 3) Compilación de Next.js en modo standalone
FROM tools AS builder
RUN npm run build

# Herramientas de `just check` (scripts/tool.sh): el repositorio se monta en /repo. No forma parte de la imagen final.
FROM ${NODE_IMAGE} AS check
RUN apk add --no-cache git python3 && git config --system --add safe.directory '*'
COPY --from=deps /app/node_modules /repo/node_modules
# El contenedor corre con el usuario del host: Vitest guarda su caché en node_modules/.vite
RUN chmod 1777 /repo/node_modules
WORKDIR /repo

# 4) Imagen final mínima, sin herramientas de desarrollo, usuario sin privilegios
FROM ${NODE_IMAGE} AS runner
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0
# La app arranca con `node server.js`: npm, npx y corepack solo suman vulnerabilidades.
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack
RUN addgroup -S siembra && adduser -S siembra -G siembra
COPY --from=builder --chown=siembra:siembra /app/.next/standalone ./
COPY --from=builder --chown=siembra:siembra /app/.next/static ./.next/static
COPY --from=builder --chown=siembra:siembra /app/public ./public
USER siembra
EXPOSE 3000
CMD ["node", "server.js"]
