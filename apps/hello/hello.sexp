(mount Std)
(mount helm)

(add
  (module App
    (fn build () (returns helm.Helm.t)
      (do (let app (helm.Helm.app)) (helm.Helm.get app "/" home) app))

    (let heading_css (css (decl color "#111") (decl margin-bottom "0.5rem")))

    (fn home ((req (at (global) Std.Http.Request)) (_params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply)) (effects Std.Console.Service Std.Files.Read.Service)
      (helm.Helm.html (home_doc)))

    (fn home_doc
      (doc "Hello world view using typed Std.Html and scoped css.")
      () (returns Std.Html.Document)
      (Std.Html.Document.of_root
        (Std.Html.Document.Head.of "Hello, Helm")
        (Std.Html.main
          (~class page_css)
          (Std.Html.h1 (~class heading_css) (Std.Html.text "Hello, Helm"))
          (Std.Html.p (~class note_css) (Std.Html.text "A tiny web framework native to Ship.")))))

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
        Std.Time.Clock.Service)
      (errors)
      (match (helm.Helm.serve_public (build))
        (_ Std.Exit.Success)
        ((error _) (Std.Exit.Failure 1))))

    (let note_css (css (decl color "#555")))

    (let page_css
      (css
        (decl font-family "system-ui, sans-serif")
        (decl max-width "40rem")
        (decl margin "2rem auto")
        (decl line-height "1.5")))

    (test "hello view renders the greeting"
      (do
        (let markup (Std.Html.Document.to_string (home_doc)))
        (#expect (Std.String.contains markup (~needle "Hello, Helm")))
        (#expect (Std.String.contains markup (~needle "<main")))))))
