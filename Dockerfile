FROM ruby:2.7.2-alpine

ARG WORKDIR
ARG RUNTIME_PACKAGES="nodejs tzdata postgresql-dev postgresql git"
ARG DEV_PACKAGES="build-base curl-dev libxml2-dev libxslt-dev"

ENV HOME=/${WORKDIR} \
  LANG=C.UTF-8 \
  TZ=Asia/Tokyo \
  BUNDLE_FORCE_RUBY_PLATFORM=1

WORKDIR ${HOME}

COPY Gemfile* ./

# Ensure native gems compile on Alpine (avoid wrong precompiled variants)
RUN bundle config set force_ruby_platform true \
  && bundle lock --add-platform ruby

RUN apk update && \
  apk upgrade && \
  apk add --no-cache ${RUNTIME_PACKAGES} && \
  apk add --virtual build-dependencies --no-cache ${DEV_PACKAGES} && \
  bundle update nokogiri && \
  bundle install -j4 && \
  apk del build-dependencies

COPY . ./
