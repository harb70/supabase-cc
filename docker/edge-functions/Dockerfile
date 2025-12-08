FROM supabase/edge-runtime:v1.69.25

# Create functions directory
RUN mkdir -p /home/deno/functions

# Copy main entry point and example functions
# Path is relative to repo root (Clever Cloud context)
COPY docker/edge-functions/functions/ /home/deno/functions/

# Set working directory
WORKDIR /home/deno

# Expose port
EXPOSE 9000

# Start edge runtime
CMD ["start", "--main-service", "/home/deno/functions/main"]
