# Helm

Helm is a tiny web framework native to [Ship](https://ship-lang.dev). It rides Ship's typed HTML, scoped `css {}` blocks, `Http.Reply`, and SQLite `database` declarations instead of inventing a second stack.

## App Layout

Ship workspaces store packages as CAD databases. The beginner layout still maps cleanly:

```
myapp/
  app.ship          # routes + serve   →  apps/hello in this repo
  db.ship           # optional schema  →  AppDb in apps/notes
  views/
    home.ship       # view functions   →  home_doc next to the routes
  public/           # optional static assets
```

Routes live with the app. Views stay ordinary Ship functions that return `Std.Html.Document`.

## Hello World

```ship
let page = css {
  font-family: system-ui, sans-serif;
  max-width: 40rem;
  margin: 2rem auto;
  line-height: 1.5;
};

fn home_doc(): Std.Html.Document =
  Std.Html.Document.of_root(
    Std.Html.Document.Head.of("Hello, Helm"),
    Std.Html.main(
      class = page,
      Std.Html.h1(Std.Html.text("Hello, Helm")),
      Std.Html.p(Std.Html.text("A tiny web framework native to Ship."))
    )
  );

fn home(_req: Std.Http.Request, _params: helm.Helm.Params): Std.Http.Reply =
  helm.Helm.html(home_doc());

fn build(): helm.Helm.t = {
  let app = helm.Helm.app();
  helm.Helm.get(app, "/", home);
  app
};

fn program main(_args: Std.Array(String)): Std.Exit = {
  helm.Helm.serve_public(build());
  Std.Exit.Success
};
```

`helm.Helm.html` turns a `Document` into a reply with `Html.Document.to_string`, `Http.Response.html`, and `Http.Reply.fixed`.

Run the hello app:

```sh
ship test apps/hello -t @live --mode=interpreted
ship run apps/hello -t @live
```

Then open `http://127.0.0.1:8080`.

## Routing

```ship
let app = helm.Helm.app();
helm.Helm.get(app, "/", home);
helm.Helm.get(app, "/notes/:id", show);
helm.Helm.post(app, "/notes", save);
helm.Helm.serve(app);
```

Path captures are available with `helm.Helm.param(params, "id")`. Helm compiles each pattern when the route is registered, then splits the request path once per dispatch.

`serve`, `serve_public`, and `serve_handler` also answer Ship runtime assets under `/__ship/`, including the scoped stylesheet that `Std.Html.Document` links from each page.

## Views and `html { }`

Ship already has typed `Std.Html` builders and scoped `css {}` classes. Helm does not add an ERB-style template language.

The intended sugar is an `html { }` block, parallel to `css { }`:

```ship
fn render(title: String, body: String): Std.Html.Document =
  html {
    document(title) {
      main(class = page) {
        h1(class = heading) { title }
        p(class = note) { body }
      }
    }
  };
```

This Ship nightly does not yet accept a user-defined `html { }` special form. Views in this repo expand to the same typed builders the book uses. When the language grows that form, it should emit these calls.

## Middleware

Middleware is a function from handler to handler. Compose with `|>`:

```ship
let handle =
  helm.Helm.router(app)
  |> helm.Helm.logger
  |> helm.Helm.static(dir = "public");
helm.Helm.serve_handler(handle);
```

`Helm.static("public")` cannot return a middleware value in this Ship version: a callback cannot return a borrowed function. `static(dir = "public")` is the pipe-friendly form. `serve_public` serves `public/` for you.

## Database

Declare a Ship SQLite schema:

```ship
database AppDb: Sqlite {
  table Note {
    id: Int #{ database.key = Generated; };
    body: String;
  }
}
```

Tests use the generated provider:

```ship
provide AppDb.test_db() {
  AppDb.transaction(fn() {
    AppDb.Note.insert(AppDb.Note.New { body = "first mate" })
  })
}
```

Helm does not wrap the typed inserts and queries. It only keeps the connection alive for the server with `provide`.

## Examples

| App | What It Shows |
| --- | --- |
| `apps/hello` | Hello world, typed HTML, `css {}`, `public/` |
| `apps/notes` | SQLite schema, `test_db`, POST redirect |
| `apps/fortune` | A one-page fortune cookie |
| `apps/tea` | A tiny steep-time list |
| `apps/lighthouse` | A night-harbor status page |

## Deploy

Helm apps are ordinary Ship programs. Production is three steps:

1. Build a release binary.
2. Copy the binary and `public/` to the server.
3. Run it with `HOST=0.0.0.0` and `PORT`.

```sh
./deploy/build.sh apps/hello hello
HOST=0.0.0.0 PORT=8080 ./dist/hello
```

`deploy/Dockerfile` and `deploy/helm.service` wrap the same binary for a container or systemd. `HOST` and `PORT` are read by `helm.Helm.serve`.

## Library Surface

Apps mount the `helm` library and call `helm.Helm.*`.

- `app`, `get`, `post`, `serve`, `serve_public`, `serve_handler`
- `html`, `text`, `redirect`, `not_found`
- `logger`, `static`, `router`
- `param`, `body_text`

## Notes on This Ship Nightly

- HTTP handlers return `Std.Http.Reply`.
- `Http.Server.serve` is the listener.
- Native `ship build` in this environment needs the full Ship vendor tree, including SQLite shims.
- `AppDb.test_db()` needs `Std.Database.Sqlite.TestHost` at runtime. The notes insert test follows the book and may need a full Ship install to execute.
