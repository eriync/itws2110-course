# Week 14 — in class: log in with RPI

**Tue 12/1**, after the Quiz 2 review. [Slides](../../slides/25a_quiz2_review.pdf), last section.

Your project keeps its own login from Homework 9 and gains a second one: the course platform's
hub, https://ta.biggermatrix.com, with an RPI account. One setting, `PRD`, picks which.

| `PRD` | Where | Log in |
|---|---|---|
| unset or `false` | your laptop, your lab address on Azure | your own `/api/login` and `/api/register`, as now |
| `true` | the course platform, set by the instructor | the hub, with an RPI account |

**What you do.** One person types, on `main`; the team watches and reads along. About 45 minutes.

1. Run one script. It copies in everything that is the same for every team.
2. Make three small changes in `api/`.
3. Change two settings files.
4. Let the Docker builds see `packages/`. **Check 1**, then push.
5. Make the pages follow the switch. **Check 2**, then push.

**What is checked.** Nothing here is graded in Homework 10. You are done when:

- Homework 10's deploy check still says `0 failed` on your laptop (nothing broke);
- with `PRD=true`, **Log in** leaves your app for `ta.biggermatrix.com`;
- on the hub, the two checks that were red, *Logs in through the hub* and
  *api/.env.example lists the platform settings*, are green.

**Before you start:** Homework 10 steps 1–6 are done (your production image runs on your
laptop), and your copy of the course repo is up to date (`git pull`) and sits next to your
team repo. The finished version of every file below is in
[`project/pantry-example-final`](../../project/pantry-example-final).

---

## Step 1 — run the script

From the root of your team repo (the folder with `api/` and `web/`), with Docker running.
On Windows use Git Bash or WSL, as for `check-deploy.sh`:

```bash
bash ../itws2110-course/inclass/wk14/hub-login.sh
```

It only adds things, and you can run it twice. When it ends it lists what changed:

| Changed | What it is |
|---|---|
| `packages/hub-auth-laravel/`, `packages/rpi-ui/` | The hub login for Laravel, and the platform bar for React |
| `api/composer.json`, `api/composer.lock` | Your API now requires the hub login package |
| `api/database/migrations/2026_11_01_000000_add_hub_columns_to_users_table.php` | Adds `hub_id` to `users` and lets `password` be empty |
| `api/.env.example` | `PRD=false` and four `HUB_` settings |
| `web/package.json`, `web/package-lock.json` | Your pages can now use the platform bar |

The package gives your API three routes: `/auth/redirect`, `/auth/callback`, `/auth/logout`.
You write none of the login itself.

## Step 2 — three changes in `api/`

**`api/config/app.php`**, on the line after `'debug' => ...`:

```php
    // true on the course platform only: people log in through the hub.
    'prd' => (bool) env('PRD', false),
```

It is off unless something turns it on, for the same reason `APP_DEBUG` is: a forgotten
setting falls back to the login every earlier check uses.

**`api/routes/api.php`**: add the `/platform` route, and wrap your two password routes in the `if`.
Keep your own lines inside it; only the `if` is new:

```php
Route::get('/platform', [AuthController::class, 'platform']);

if (! config('app.prd')) {
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');
    Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:register');
}
```

**Your `AuthController`**: add one method. Delete nothing.

```php
    /** GET /api/platform -- which login this copy uses, so the pages show the right button. */
    public function platform()
    {
        $prd = (bool) config('app.prd');

        return ['data' => [
            'login' => $prd ? 'hub' : 'password',
            'hub_url' => $prd ? config('hub-auth.hub_url') : null,
            'app_name' => config('app.name'),
        ]];
    }
```

The pages cannot read `PRD`, because it is a server setting. This route is how they ask.

## Step 3 — two settings files

**`api/.env.example`**: the platform runs PostgreSQL, and the hub checks for this line. Change
your two database lines to:

```
DB_CONNECTION=pgsql
DB_PORT=5432
```

**`docker-compose.yml`**: keep development on MySQL. Under your API service's `environment:`
add two lines. A container's settings win over `.env`:

```yaml
      DB_CONNECTION: mysql
      DB_PORT: 3306
```

**`docker-compose.prod.yml`**: under `app:` → `environment:` add two lines:

```yaml
      PRD: ${PRD:-false}
      HUB_URL: https://ta.biggermatrix.com
```

## Step 4 — the Docker builds must see `packages/`

You have two kinds of Dockerfile. The one at the root is Homework 10's: the production image.
`api/Dockerfile` and the one in `web/` are older: `docker compose watch` builds them for
development. Both kinds install your dependencies, and a Docker build sees only its own
folder. `packages/` is at the root, outside `api/` and `web/`, so each build needs one more
`COPY`. Production is two lines. Development is more, because it was built from inside
`api/` and `web/`.

**`Dockerfile`** (the production image from Homework 10; nothing else in it changes): two
new lines, each right after a `WORKDIR`. In every Dockerfile below, type only the line under a `# NEW` or `# WAS` comment:

```dockerfile
FROM node:22-bookworm-slim AS web
WORKDIR /src/web
# NEW
COPY packages/rpi-ui /src/packages/rpi-ui
```

```dockerfile
FROM composer:2 AS api
WORKDIR /app
# NEW
COPY packages/hub-auth-laravel /packages/hub-auth-laravel
```

**`docker-compose.yml`** (development): build every service that is built from `api/` or
`web/` from the root instead (in the pantry: `app`, `unit` and `web`). Keep your own file
name after `dockerfile:`; in most teams the second one is `web/Dockerfile`. The `web` files move one
folder down inside the container, so its three `sync` targets change too:

```yaml
  app:
    build: { context: ., dockerfile: api/Dockerfile }        # was: build: ./api
  unit:
    build: { context: ., dockerfile: api/Dockerfile }        # was: build: ./api
  web:
    build: { context: ., dockerfile: web/Dockerfile.dev }    # was: context: ./web
    develop:
      watch:
        - { action: sync, path: ./web/src, target: /app/web/src }
        - { action: sync, path: ./web/index.html, target: /app/web/index.html }
        - { action: sync+restart, path: ./web/vite.config.js, target: /app/web/vite.config.js }
```

**`api/Dockerfile`**: the build now starts at the root, so each `COPY` names its folder:

```dockerfile
# NEW, before composer install
COPY packages/hub-auth-laravel /packages/hub-auth-laravel
# WAS: COPY composer.json composer.lock ./
COPY api/composer.json api/composer.lock ./
RUN composer install ...
# WAS: COPY . .
COPY api .
```

**Your development Dockerfile in `web/`** (`web/Dockerfile` in most teams, `web/Dockerfile.dev`
in the pantry), the same idea. Your install line stays as it is:

```dockerfile
# WAS: WORKDIR /app
WORKDIR /app/web
# NEW
COPY packages/rpi-ui /app/packages/rpi-ui
# WAS: COPY package.json package-lock.json ./
COPY web/package.json web/package-lock.json ./
RUN npm ci
# WAS: COPY . .
COPY web .
```

**A separate Playwright image**, if you have one that installs from `web/package.json` (the
pantry's is `web/Dockerfile.test`), needs only Playwright. Replace its
`COPY package.json package-lock.json ./` and its install line with one line, using the
version in your `web/package.json`:

```dockerfile
RUN npm init -y >/dev/null && npm install --no-audit --no-fund @playwright/test@1.62.1
```

### Check 1 — stop here until it passes

Your own login, as before:

```bash
docker compose -f docker-compose.prod.yml up --build -d
```

```bash
bash ../itws2110-course/homework/hw10/check-deploy.sh http://localhost:8090 reviews
```

`0 failed`, with 8 or 9 passed, exactly as in Homework 10 (`reviews` is your resource's name).
Then the platform login:

```bash
PRD=true docker compose -f docker-compose.prod.yml up -d
```

Give it ten seconds to start, then:

```bash
curl -s http://localhost:8090/api/platform
```

```bash
curl -sI 'http://localhost:8090/auth/redirect?return=/' | grep -i location
```

| You should see | It means |
|---|---|
| `"login":"hub"` | The switch is on |
| `Location: https://ta.biggermatrix.com/oauth/authorize?...` | **Log in** starts the trip to the hub |

Put it back, then commit and push:

```bash
docker compose -f docker-compose.prod.yml up -d
```

```bash
git add -A && git commit -m "Hub login behind the PRD switch" && git push
```

On the hub, open your submission and press **Check again**: the two hub-login checks are green.
Your pipeline deploys this push to your lab address with `PRD` off, so nothing there changes.

---

## Step 5 — the pages follow the switch

The pages ask `GET /api/platform` once. With `hub`, **Log in** is a plain link that leaves React
for Laravel's `/auth/redirect`, and the platform bar shows at the top. The names below are the
pantry's; use the files in your project that do the same job.

**`web/src/api.js`**: add two functions.

```js
/** GET /api/platform -- { login: 'password' | 'hub', hub_url, app_name }. */
export const platform = () => request('GET', '/api/platform').then((body) => body.data);

/** The address that sends someone to the hub and back to `returnTo`. */
export const loginHref = (returnTo = '/') => `/auth/redirect?return=${encodeURIComponent(returnTo)}`;
```

**`web/src/session.jsx`** (where your app keeps the logged-in user): three additions.

```jsx
  // 1. next to the user state
  const [platform, setPlatform] = useState({ login: 'password', hub_url: null });

  // 2. inside the effect that loads the user
  api.platform().then((p) => { if (!ignore) setPlatform(p); }).catch(() => {});

  // 3. in the value the provider shares: platform, hub, and a logout that knows about the hub
  platform,
  hub: platform.login === 'hub',
  async logout() {
    // On the platform, log out is a page trip: this app, then the hub, then back here.
    if (platform.login === 'hub') { window.location.assign('/auth/logout'); return; }
    await api.logout();
    setUser(null);
  },
```

**Every Log in link**: with `hub`, an `<a href>`, not a `<Link>`. `/auth/redirect` is a Laravel
route, and React Router has no such page.

```jsx
const { pathname, search } = useLocation();

{hub
  ? <a href={loginHref(pathname + search)}>Log in</a>
  : <Link to="/login">Log in</Link>}
```

**`web/src/App.jsx`**: on the platform, `/login` and `/register` go to the hub instead of showing
the forms. Keep the forms: `PRD=false` still uses them.

```jsx
function PasswordOnly({ children }) {
  const { hub } = useSession();
  useEffect(() => { if (hub) window.location.replace(loginHref('/')); }, [hub]);
  return hub ? null : children;
}

<Route path="login" element={<PasswordOnly><LoginPage /></PasswordOnly>} />
<Route path="register" element={<PasswordOnly><RegisterPage /></PasswordOnly>} />
```

**The platform bar**, in your layout, above your own header:

```jsx
import { PlatformBar } from '@rpi-platform/ui';

{hub && <PlatformBar appName={platform.app_name} hubUrl={platform.hub_url} user={user}
                     onLogin={loginHref(pathname + search)} onLogout="/auth/logout" />}
```

**`web/src/index.css`**, after your other `@import` lines:

```css
@import "@rpi-platform/ui/theme.css";
@source "../node_modules/@rpi-platform/ui/src";
```

**`web/vite.config.js`**: use one copy of React, and forward `/auth` to Laravel like `/api`:

```js
resolve: { alias: { /* as before */ }, dedupe: ['react', 'react-dom', 'react-router-dom'] },

// in server.proxy, beside '/api' and '/sanctum':
'/auth': { target: process.env.API_URL ?? 'http://127.0.0.1:8000', changeOrigin: false },
```

### Check 2

```bash
docker compose watch
```

Your app in development looks and logs in exactly as before, and your tests still pass. Then
the platform mode:

```bash
PRD=true docker compose -f docker-compose.prod.yml up --build -d
```

Open http://localhost:8090. The platform bar is at the top, and **Log in** takes you to
`ta.biggermatrix.com`. The hub then says it does not know this app. That is expected: the hub
sends people back only to addresses the instructor has registered, so the full round trip
first works when your project is deployed on the platform.

Put it back with `docker compose -f docker-compose.prod.yml up -d`, then commit and push.

---

## What happens next

The instructor approves your submission, sets `PRD=true` with your client id and secret on
the platform's copy, and deploys your `main` there. Your lab address keeps deploying on every
push, with `PRD` off and your own login.

## Troubleshooting

| What you see | What to do |
|---|---|
| The script says `STOPPED` | Read its last line: it names the cause (wrong folder, Docker not running, course repo not pulled). |
| The script cannot run on your laptop | Do step 1 by hand. Copy the two folders in `project/pantry-example-final/packages/` to `packages/`, and the migration named above to `api/database/migrations/`. Copy the `PRD` and `HUB_` lines from the pantry's `api/.env.example`. In `api/composer.json` add `"rpi-platform/hub-auth": "*"` to `require`, and the pantry's `repositories` block. Then, from your repo root, run the two `docker run` lines at the end of this page. |
| `composer install` fails in a build: *rpi-platform/hub-auth ... could not be found* | That build cannot see `packages/`. Step 4: its `context` must be `.`, and the `COPY packages/...` line must come before `composer install`. |
| `npm ci` or `npm install` fails in a build on `@rpi-platform/ui` | The same, for `web`: step 4. |
| Development cannot reach the database after step 3 | The two `DB_` lines under your API service in `docker-compose.yml` (step 3). If your development database is not MySQL, put your own connection name and port there. |
| The deploy check fails at 7 and 8 after this | `PRD` is `true` on that copy. On your laptop and your lab address it must be unset or `false`. `GET /api/platform` says which login is on. |
| `PRD=true docker compose ...` is not recognized (PowerShell) | Run `$env:PRD='true'` first, then the command without `PRD=true`. Afterwards, `$env:PRD='false'`. |
| A blank page, and the console mentions two copies of React | `dedupe` in `web/vite.config.js` (step 5). |
| **Log in** shows your app's *Not found* page with `PRD=true` | That link is still a `<Link>`. It must be an `<a href={loginHref(...)}>`. |
| The hub check *API routes* stays amber | Expected. It points at your `/login` and `/register` routes, which you keep. |
| Your API is not in `api/`, or your pages not in `web/` | Use your folder names in every path above, and name them on your hub submission. Ask in class. |

The two commands for doing step 1 by hand (PowerShell: write `${PWD}` for `$PWD`):

```bash
docker run --rm -v "$PWD":/repo -w /repo/api composer:2 composer update rpi-platform/hub-auth --no-install --no-scripts --ignore-platform-reqs
```

```bash
docker run --rm -v "$PWD":/repo -w /repo/web node:22-bookworm-slim npm install ../packages/rpi-ui --package-lock-only
```
