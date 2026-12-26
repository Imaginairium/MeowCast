# The finished MeowCast phone server. The base only adds the certificates that phone alerts need.
FROM gcr.io/distroless/static-debian12
ARG TARGETARCH
ADD phone-linux-${TARGETARCH}.tar.gz /
VOLUME /data
EXPOSE 8420
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s CMD ["/phone", "check"]
ENTRYPOINT ["/phone"]
