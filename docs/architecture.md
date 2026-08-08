# Architectural decisions

What was chosen, and what it costs — so you can reverse it knowingly.

## Modular Sinatra, not the classic DSL

```ruby
class Users < Base; end                    # a class you can subclass, test, and mount
map('/api/v1/users') { run Routes::Users } # explicit mounting
```

**Cost:** one extra file per resource, and you must remember to mount it.

## Everything shared lives in `Routes::Base`

`users.rb` is a template to be copied, so anything left in it gets duplicated forever.

```ruby
# in users.rb — resource-specific only
json paginate(User.order(:id))

# in base.rb — every resource gets it
def paginate(dataset, serialize: :to_api_h) = ...
def find!(model, id) = ...
```

**Rule of thumb:** if you copy more than the route bodies out of `users.rb`,
what you copied belongs in `Routes::Base`.

## Errors are raised and mapped once

```ruby
# route
raise Errors::NotFound

# base.rb, bottom of the file
error Errors::ApiError do
  err = env['sinatra.error']
  json err.to_h, err.status
end
```

**Cost:** exceptions as control flow. The payoff: a new status is one class in
`lib/errors.rb`, not a convention every route has to remember.

## Sequel instead of ActiveRecord

Lighter, no Rails, explicit datasets, plain-Ruby migrations. Two consequences:

```ruby
# 1. Models read the schema at class-definition time.
#    Boot fails with `relation "users" does not exist` if you skip: rake db:prepare

# 2. Sequel::Model defines its own Errors constant.
class User < Sequel::Model
  raise Errors::NotFound     # ✗ resolves to Sequel::Model::Errors → NameError → 500
  raise ::Errors::NotFound   # ✓
end
```

## One config surface: `config/env.rb`

```ruby
# ✗ scattered — app, rake and specs drift apart silently
ENV.fetch('DATABASE_URL', "postgres://localhost/myapp_#{ENV['RACK_ENV']}")

# ✓ one place, three consumers
Settings.database_url   # config/environment.rb, Rakefile, spec_helper.rb
```

In tests the URL comes from `TEST_DATABASE_URL`, so a `.env` pointing at your development
database can never be picked up by specs.

## Models own their public shape

```ruby
def to_api_h
  { id: id, name: name, email: email, created_at: created_at&.iso8601 }
end
```

No serializer layer — for a handful of fields it's indirection updated in lockstep with the
model anyway. `paginate` calls `to_api_h` on each record, so any model with it works.

**Revisit when:** one model needs several representations (list summary vs. detail vs.
admin). Add serializers then, not before.

## No service layer by default

Login is four lines in the route:

```ruby
user = User.first(email: payload[:email].to_s.downcase.strip)
raise Errors::Unauthorized, 'Invalid credentials' unless user&.password_matches?(payload[:password])
json token: token_for(user), user: user.to_api_h
```

**Revisit when:** an operation spans multiple models, needs a transaction, or has more than
one caller. Then add `app/services/` — and register it in `config/environment.rb`.

## Request specs against the real stack

```ruby
config.around { |ex| DB.transaction(rollback: :always, auto_savepoint: true) { ex.run } }
```

Real Rack, real routes, real PostgreSQL, no mocks — specs fail when behaviour changes, not
when code moves. Each example rolls back, so no truncation between tests.

**Cost:** specs need a database and are slower than unit tests.

## Not included

Rate limiting, CORS, background jobs, refresh/revocable tokens, roles and permissions,
structured observability, versioning beyond the `/api/v1` prefix. Most would enter as
middleware in `app/application.rb`.
