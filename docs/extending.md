# Where to make your changes

## Add a resource

Four files, in this order. (This exact example was run end to end before being documented.)

**1.** `db/migrate/002_create_posts.rb` → `bundle exec rake db:migrate`

```ruby
Sequel.migration do
  change do
    create_table(:posts) do
      primary_key :id
      foreign_key :user_id, :users, null: false, on_delete: :cascade
      String :title, null: false
      String :body, text: true
      DateTime :created_at
      DateTime :updated_at
    end
  end
end
```

**2.** `app/models/post.rb`

```ruby
class Post < Sequel::Model
  many_to_one :user

  def to_api_h
    { id: id, title: title, body: body, user_id: user_id, created_at: created_at&.iso8601 }
  end

  def validate
    super
    validates_presence %i[title user_id]
  end
end
```

**3.** `app/routes/posts.rb`

```ruby
module Routes
  class Posts < Base
    before { authenticate! }

    get '/' do
      json paginate(Post.order(Sequel.desc(:id)))
    end

    get '/:id' do
      json find!(Post, params['id']).to_api_h
    end

    post '/' do
      params_require(:title)
      post = Post.create(title: payload[:title], body: payload[:body], user_id: current_user.id)
      json post.to_api_h, 201
    end
  end
end
```

**4.** `app/application.rb`

```ruby
map('/api/v1/posts') { run Routes::Posts }
```

**5.** `spec/requests/posts_spec.rb` — copy `users_spec.rb`

```ruby
it 'creates a post' do
  post_json '/api/v1/posts', { title: 'Hello' }, auth_header(user)

  expect(last_response.status).to eq(201)
end
```

## Helpers available in any route

| Helper | Does | On failure |
| --- | --- | --- |
| `payload` | body parsed as JSON, symbol keys | 400 on malformed JSON |
| `params_require(:a, :b)` | asserts presence | 422 listing what's missing |
| `int_param(:page, default: 1)` | integer query param | 400 if not an integer |
| `find!(Post, id)` | record by id | 404 (non-numeric ids too) |
| `paginate(dataset)` | `{data:, meta:{page, per_page, total}}` | — |
| `authenticate!` | validates the JWT | 401. No query. |
| `current_user` | the user row | 401. One query, memoized. |
| `json(obj, status)` | serialize + set status | — |

## Common changes

```ruby
# Make an endpoint public — drop the class-wide filter, or narrow it
before { authenticate! }                     # remove, or move into specific routes

# Return a different error — anywhere in routes or models
raise Errors::Forbidden, 'not your post'

# Add a status code: one class in lib/errors.rb, mapping is automatic
class TooManyRequests < ApiError
  def initialize(message = 'Slow down') = super(message, status: 429, code: 'rate_limited')
end

# Change what a user looks like in every response — one place
def to_api_h = { id: id, name: name }        # app/models/user.rb

# Add claims to the token
JsonToken.encode(sub: user.id, email: user.email, role: user.role)   # app/routes/auth.rb
token_claims['role']                                                 # read it back

# Add middleware — class in app/middleware/ (autoloaded), then wrap in application.rb
use Rack::Attack

# Add an env var — declare it with its default, document it in .env.example
def feature_x_enabled? = ENV.fetch('FEATURE_X', 'false') == 'true'   # config/env.rb
```

| Knob | Where |
| --- | --- |
| Token lifetime | `JWT_TTL` (seconds) |
| Max page size | `MAX_PER_PAGE` in `app/routes/base.rb` |
| Pool / threads | `DB_POOL`, `MAX_THREADS`, `WEB_CONCURRENCY` |

## Gotchas

```ruby
# Inside a model, always prefix with :: — otherwise your 422 becomes a 500
raise ::Errors::UnprocessableEntity, 'too short'

# New directory under app/? Add it to config/environment.rb or it is never required
Dir[File.join(APP_ROOT, 'app', 'services', '**', '*.rb')].sort.each { |f| require f }

# paginate runs a COUNT per request; on a big table, prefer a has_more flag
dataset.limit(per_page + 1, offset)
```

- `DB_POOL` should be ≥ `MAX_THREADS`, or threads queue for a connection. It defaults to
  `MAX_THREADS` for that reason.
- Run `rake db:prepare` (idempotent) before boot in deploy and CI — models need the schema.
