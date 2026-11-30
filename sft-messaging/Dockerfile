FROM node:24-alpine

WORKDIR /app

ENV NODE_ENV=production

# Install dependencies first for better layer caching.
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci --omit=dev; else npm install --omit=dev; fi

# Copy application source.
COPY . .

EXPOSE 3000

CMD ["node", "src/server.ts"]
