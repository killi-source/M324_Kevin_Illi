FROM node:22.22.0-slim

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY index.js ./

USER node
CMD ["node", "index.js"]
