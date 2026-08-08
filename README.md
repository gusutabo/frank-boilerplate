# Sinatra API Boilerplate

## Run it

> [!IMPORTANT]
> Requires Ruby 3.2+ and a PostgreSQL.

```bash
bundle install
cp .env.example .env          # set DATABASE_URL and JWT_SECRET
bundle exec rake db:prepare   # create + migrate
bundle exec rake db:seed      # optional: admin@example.com / password123
bundle exec puma -C config/puma.rb
```

The API is now on `http://localhost:9292`.

```bash
curl localhost:9292/health

TOKEN=$(curl -s -X POST localhost:9292/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"admin@example.com","password":"password123"}' | jq -r .token)

curl localhost:9292/api/v1/users -H "Authorization: Bearer $TOKEN"
```

With Docker, `docker compose up --build` starts the API and a PostgreSQL together.

## Tests

```bash
bundle exec rspec     # migrates and uses the test database automatically
bundle exec rubocop
```

## Endpoints

| Method | Path | Auth |
| --- | --- | --- |
| GET | `/health`, `/health/ready` | — |
| POST | `/api/v1/auth/register`, `/api/v1/auth/login` | — |
| GET | `/api/v1/auth/me` | JWT |
| GET | `/api/v1/users` | JWT |
| GET/PATCH/DELETE | `/api/v1/users/:id` | JWT |

## Docs

- [docs/overview.md](docs/overview.md) — how a request flows through the app, file by file
- [docs/architecture.md](docs/architecture.md) — the decisions behind it, and what they cost
- [docs/extending.md](docs/extending.md) — where to make your changes
