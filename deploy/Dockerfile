# Production image for a Helm app.
# Build the binary first: ./deploy/build.sh apps/hello hello
FROM debian:bookworm-slim
WORKDIR /app
COPY dist/hello /app/hello
COPY apps/hello/public /app/public
ENV HOST=0.0.0.0
ENV PORT=8080
EXPOSE 8080
CMD ["/app/hello"]
