# Multi-stage Dockerfile for building Flutter web and serving with nginx
FROM cirrusci/flutter:latest AS build

WORKDIR /app

# Copy pubspec first for dependency caching
COPY pubspec.* ./
# Ensure the image has an up-to-date Flutter/Dart SDK compatible with the project
# (upgrade to the latest stable release inside the build image before resolving deps)
RUN set -eux; \
    if git -C /sdks/flutter remote | grep -q origin 2>/dev/null; then \
    git -C /sdks/flutter remote set-url origin https://github.com/flutter/flutter.git; \
    else \
    git -C /sdks/flutter remote add origin https://github.com/flutter/flutter.git; \
    fi; \
    git -C /sdks/flutter fetch --all --tags --prune; \
    # Checkout a specific Flutter tag that ships a Dart SDK compatible with the project
    git -C /sdks/flutter checkout -f tags/3.47.5 || git -C /sdks/flutter checkout -f 3.47.5 || true; \
    flutter --version; \
    flutter pub get

# Copy the rest of the project
COPY . .

# Build the web release (ensure .env exists for pubspec asset bundling)
RUN test -f .env || touch .env && flutter build web --release --no-tree-shake-icons

# Production image
FROM nginx:stable-alpine

# Replace default nginx config
COPY nginx/nginx.conf /etc/nginx/conf.d/default.conf

# Copy built web app
COPY --from=build /app/build/web /usr/share/nginx/html

# Bust browser/proxy cache for bootstrap and main bundle on every image build
RUN BUILD_ID="$(date +%s)"; \
    sed -i "s|src=\"flutter_bootstrap.js\"|src=\"flutter_bootstrap.js?v=${BUILD_ID}\"|g" /usr/share/nginx/html/index.html; \
    sed -i "s|\"mainJsPath\":\"main.dart.js\"|\"mainJsPath\":\"main.dart.js?v=${BUILD_ID}\"|g" /usr/share/nginx/html/flutter_bootstrap.js

EXPOSE 5195
CMD ["nginx", "-g", "daemon off;"]