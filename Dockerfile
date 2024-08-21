# FROM alpine:latest
FROM ghcr.io/lm-firefly/subconverter:latest
LABEL maintainer="firefly.lzh@gmail.com"
# ADD https://github.com/LM-Firefly/subconverter/commits/main.atom cache_bust
# ARG THREADS="4"
# ARG VERSION=""
# ARG SHA=""

WORKDIR /
COPY base/ /base/
# RUN sed -i 's/cloudflare_analytics_token/9c01229792664b36962de8ac7d24e91c/g' /base/sub-web/index.html

# set entry
WORKDIR /base
CMD subconverter

EXPOSE 25500/tcp
