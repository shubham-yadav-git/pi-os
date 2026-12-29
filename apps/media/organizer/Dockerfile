# Packages are baked in, so the container also starts without internet.
FROM alpine:3.22
RUN apk add --no-cache curl python3
CMD ["python3", "/abs_uploader.py"]
