# FROM alpine:latest
FROM ghcr.io/lm-firefly/subconverter:latest
LABEL maintainer="firefly.lzh@gmail.com"
# ADD https://github.com/LM-Firefly/subconverter/commits/main.atom cache_bust
# ARG THREADS="4"
# ARG VERSION=""
# ARG SHA=""

WORKDIR /
COPY base/ /base/
RUN sed -i 's/cloudflare_analytics_token/0a74d831a03642bea3a2740624990aaa/g' /base/sub-web/index.html

# set entry
WORKDIR /base
CMD subconverter

EXPOSE 25500/tcp
