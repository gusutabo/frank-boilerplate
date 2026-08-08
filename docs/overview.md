# Overview

## Layout

```
app/
  application.rb      # Rack stack + route mounting
  routes/base.rb      # shared: JSON, helpers, error mapping
  routes/*.rb         # one file per resource
  models/             # Sequel::Model — validations + to_api_h
  middleware/         # Rack middleware
config/
  env.rb              # the only place ENV is read
  environment.rb      # boot: database, then load in order
  database.rb         # Sequel connection + plugins
db/migrate/           # migrations
lib/                  # errors.rb, json_token.rb
spec/                 # request specs
```

## Request flow

```
config.ru
  └─ config/environment.rb      config → DB → lib → models → middleware → routes
       └─ app/application.rb    Deflater → RequestLogger → map(...)
            ├─ /health          → Routes::Health
            ├─ /api/v1/auth     → Routes::Auth
            ├─ /api/v1/users    → Routes::Users
            └─ (unmapped)       → Routes::Base   # JSON 404, same envelope
```

Load order is enforced: `Sequel::Model` reads the table schema when the class is defined,
so the database must be migrated before `app/models/*.rb` load.

## A route, in full

Everything shared lives in the base class, so route files stay this small:

```ruby
module Routes
  class Users < Base
    before { authenticate! }

    get '/' do
      json paginate(User.order(:id))
    end

    get '/:id' do
      json find!(User, params['id']).to_api_h
    end
  end
end
```

No `rescue`, no error rendering, no pagination math — see [extending.md](extending.md)
for the helper list.

## Errors

Raise, don't return. `Routes::Base` maps the exception to JSON:

```ruby
raise Errors::NotFound, 'post not found'      # → 404
raise Errors::Forbidden                       # → 403
User.create(email: 'bad')                     # → 422, field details from Sequel
User.create(email: taken)                     # → 409 (unique constraint)
nil.upcase                                    # → 500, logged, no internals leaked
```

Same envelope every time:

```json
{ "error": { "code": "not_found", "message": "post not found" } }
{ "error": { "code": "unprocessable_entity", "message": "...", "details": { "email": ["is not a valid email"] } } }
```

| Class | Status |
| --- | --- |
| `BadRequest` | 400 |
| `Unauthorized` | 401 |
| `Forbidden` | 403 |
| `NotFound` | 404 |
| `Conflict` | 409 |
| `UnprocessableEntity` | 422 |

## Auth

```bash
curl -X POST localhost:9292/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"password123"}'
# → {"token":"eyJhbGci...","user":{...}}

curl localhost:9292/api/v1/users -H "Authorization: Bearer $TOKEN"
```

```ruby
authenticate!   # verifies signature + expiry. No query.
token_claims    # => {"sub" => 1, "email" => "...", "iat" => ..., "exp" => ...}
current_user    # loads the row — one query, memoized, only where you call it
```

`JWT_SECRET` has no default: the app raises rather than signing with a guessable secret.
