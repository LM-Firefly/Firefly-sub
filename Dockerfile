# FROM alpine:latest
FROM ghcr.io/lm-firefly/subconverter:latest
LABEL maintainer="firefly.lzh@gmail.com"
# ADD https://github.com/LM-Firefly/subconverter/commits/main.atom cache_bust
# ARG THREADS="4"
# ARG VERSION=""
# ARG SHA=""

WORKDIR /
COPY base/ /base/
RUN sed -i 's/cloudflare_analytics_token/53df9c68f0664efaa935363dac7c0e2b/g' /base/sub-web/index.html

# set entry
WORKDIR /base
CMD subconverter

EXPOSE 25500/tcp
