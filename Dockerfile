# --- Build stage ---
# Node is only needed to build the app. This stage is thrown away afterwards.
FROM node:24.23.0-alpine3.24 AS build

WORKDIR /app

# Copy only the package files first, so Docker reuses the npm ci layer as long
# as the dependencies do not change.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# --- Run stage ---
# Only nginx and the built files: no Node, source code or node_modules.
FROM nginx:1.30.8-alpine3.24 AS run

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
