# Dockerfile.simple
FROM node:20-alpine

WORKDIR /build

COPY . .
RUN npm install && npm run build

# 直接进入构建目录
WORKDIR /build/dist

# 挂载点提示
CMD ["echo", "Dist files are ready in /build/dist"]