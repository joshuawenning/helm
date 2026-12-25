(mount Std)
(mount helm)

(add
  (module App
    (fn build () (returns helm.Helm.t)
      (do (let app (helm.Helm.app)) (helm.Helm.get app "/" home) app))

    (fn handle ((req (at (global) Std.Http.Request)) (params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply))
      (effects Std.Console.Service Std.Files.Read.Service AppDb)
      (if (== (.method req) Std.Http.Method.Post) (save req params) (home req params)))

    (let heading_css (css (decl color "#1b3a4b") (decl margin-bottom "0.4rem")))

    (fn home ((_req (at (global) Std.Http.Request)) (_params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply)) (effects Std.Console.Service Std.Files.Read.Service)
      (helm.Helm.html (home_doc)))

    (fn home_doc () (returns Std.Html.Document)
      (Std.Html.Document.of_root
        (Std.Html.Document.Head.of "Harbor notes")
        (Std.Html.main
          (~class page_css)
          (Std.Html.h1 (~class heading_css) (Std.Html.text "Harbor notes"))
          (Std.Html.p
            (~class note_css)
            (Std.Html.text "Leave a one-line note. Helm stores it in SQLite."))
          (Std.Html.form
            (~method Std.Html.FormMethod.Post)
            (~action (Std.Html.FormAction.Route (Std.Http.RoutePath.parse_href "/notes")))
            (Std.Html.p (Std.Html.text "Note"))
            (Std.Html.button (Std.Html.text "Save a sample note"))))))

    (fn (program) main ((_args (Std.Array String)))
      (returns Std.Exit)
      (effects
        Std.Env.Service
        Std.Console.Service
        Std.Files.Read.Service
        Std.Net.Tcp.Service
        Std.Reactor.Service
        Std.Crypto.Random.Service
        Std.Crypto.KeyExchange.Service
        Std.Time.Clock.Service
        Std.Database.Sqlite.TestHost
        AppDb)
      (errors)
      (provide (((AppDb.test_db)))
        (match (helm.Helm.serve_handler handle)
          (_ Std.Exit.Success)
          ((error _) (Std.Exit.Failure 1)))))

    (let note_css (css (decl color "#555")))

    (let page_css
      (css
        (decl font-family "system-ui, sans-serif")
        (decl max-width "36rem")
        (decl margin "2rem auto")
        (decl line-height "1.5")))

    (fn save ((_req (at (global) Std.Http.Request)) (_params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply))
      (effects Std.Console.Service Std.Files.Read.Service AppDb)
      (match (AppDb.transaction
          (fn () (AppDb.Note.insert (AppDb.Note.New .body "A note from the harbor"))))
        (_saved (helm.Helm.redirect "/"))
        ((error _) (helm.Helm.text_status 500 "Could not save note"))))

    (test "notes test_db inserts a row"
      (do
        (let saved
          (match (provide (((AppDb.test_db)))
              (AppDb.transaction (fn () (AppDb.Note.insert (AppDb.Note.New .body "first mate")))))
            (row (.body row))
            ((error _) "err")))
        (#expect (== saved "first mate")))))

  (module (database Sqlite)
    AppDb
    (doc "Tiny notes schema for the Helm notes example.")
    (module (table) Note
      (column body String)
      (column id Int (meta (database.key Std.Database.Key.Generated))))))
