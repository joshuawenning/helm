(mount Std)
(mount helm)

(add
  (module App
    (fn build () (returns helm.Helm.t)
      (do (let app (helm.Helm.app)) (helm.Helm.get app "/" home) app))

    (let cookie_css (css (decl font-size "3rem") (decl margin "0")))

    (fn home ((_req (at (global) Std.Http.Request)) (_params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply)) (effects Std.Console.Service Std.Files.Read.Service)
      (helm.Helm.html (home_doc)))

    (fn home_doc () (returns Std.Html.Document)
      (Std.Html.Document.of_root
        (Std.Html.Document.Head.of "Tiny fortune")
        (Std.Html.main
          (~class page_css)
          (Std.Html.p (~class cookie_css) (Std.Html.text "🥠"))
          (Std.Html.h1 (Std.Html.text "A tiny fortune"))
          (Std.Html.p
            (~class line_css)
            (Std.Html.text "A small diff today becomes a calm harbor tomorrow.")))))

    (let line_css (css (decl color "#6b4f3a") (decl font-size "1.2rem")))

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
      (match (helm.Helm.serve (build))
        (_ Std.Exit.Success)
        ((error _) (Std.Exit.Failure 1))))

    (let page_css
      (css
        (decl font-family "Georgia, serif")
        (decl max-width "32rem")
        (decl margin "3rem auto")
        (decl text-align "center")))

    (test "fortune page includes the cookie"
      (do
        (let markup (Std.Html.Document.to_string (home_doc)))
        (#expect (Std.String.contains markup (~needle "tiny fortune")))))))
