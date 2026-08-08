FROM ruby:3.3-slim

ENV RACK_ENV=production \
    BUNDLE_WITHOUT=development:test \
    PORT=9292

RUN apt-get update -qq \
 && apt-get install -y --no-install-recommends build-essential libpq-dev \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock* ./
RUN bundle install --jobs 4 --retry 3

COPY . .

EXPOSE 9292
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
