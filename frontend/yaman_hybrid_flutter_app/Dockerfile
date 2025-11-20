# ============================================================================
# Flutter Web Build and Deployment
# ============================================================================

# Stage 1: Build
FROM cirrusci/flutter:stable AS builder
WORKDIR /app

# Copy project files
COPY . .

# Get dependencies
RUN flutter pub get

# Build web version
RUN flutter build web --release

# Stage 2: Serve with Nginx
FROM nginx:alpine
WORKDIR /usr/share/nginx/html

# Remove default nginx config
RUN rm -rf ./*

# Copy built web app
COPY --from=builder /app/build/web .

# Copy custom nginx config
COPY ./nginx.conf /etc/nginx/nginx.conf

# Expose port
EXPOSE 80

# Start nginx
CMD ["nginx", "-g", "daemon off;"]