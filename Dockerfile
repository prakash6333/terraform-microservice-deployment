# Dockerfile
FROM nginx:alpine
# Copy the static page into the Nginx content directory
COPY index.html /usr/share/nginx/html
# Expose port 80 (standard HTTP)
EXPOSE 80
