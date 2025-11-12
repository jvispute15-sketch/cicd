# Stage 1: Build Stage (If your app needs compiling, e.g., React/Angular)
# This is often skipped for a simple static NGINX setup.
# In a real-world scenario, you might have a 'builder' stage here.

# Stage 2: Final NGINX Image
FROM nginx:alpine

# Remove the default NGINX index page
RUN rm /usr/share/nginx/html/index.html

# Copy your static website files into the NGINX web directory
# Assuming your web files (index.html, etc.) are in the repo root
COPY . /usr/share/nginx/html

# Expose port 80 (default NGINX port)
EXPOSE 80

# NGINX starts automatically when the container runs
CMD ["nginx", "-g", "daemon off;"]
