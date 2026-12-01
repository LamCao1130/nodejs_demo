FROM node:24-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

# Nếu project sử dụng Prisma
RUN DATABASE_URL="postgresql://postgres:123456@localhost:5432/mydb?schema=public" npx prisma generate

FROM node:24-alpine AS production

WORKDIR /app

ENV NODE_ENV=production

COPY package*.json ./

RUN npm ci --omit=dev

COPY --from=build /app ./
# Nếu sử dụng Prisma thì copy thêm các file cần thiết
COPY --from=build /app/prisma ./prisma

EXPOSE 8036

CMD ["npm", "start"]

# docker build -t express_be_img .
# docker run --name go_gin_be -d -p 8300:3000 --env-file=.env express_be_img

