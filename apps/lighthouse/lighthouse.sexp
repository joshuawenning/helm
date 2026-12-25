(mount Std)
(mount helm)

(add
  (module App
    (fn build () (returns helm.Helm.t)
      (do (let app (helm.Helm.app)) (helm.Helm.get app "/" home) app))

    (fn home ((_req (at (global) Std.Http.Request)) (_params helm.Helm.Params))
      (returns (at (local) Std.Http.Reply)) (effects Std.Console.Service Std.Files.Read.Service)
      (helm.Helm.html (home_doc)))

    (fn home_doc () (returns Std.Html.Document)
      (Std.Html.Document.of_root
        (Std.Html.Document.Head.of "Night lighthouse")
        (Std.Html.main
          (~class page_css)
          (Std.Html.p (~class lamp_css) (Std.Html.text "LIGHT ON"))
          (Std.Html.h1 (Std.Html.text "Night lighthouse"))
          (Std.Html.p
            (Std.Html.text "The lamp is lit. Mind the rocks and ship something small.")))))

    (let lamp_css (css (decl color "#f6c453") (decl letter-spacing "0.08em")))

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
        (decl font-family "system-ui, sans-serif")
        (decl max-width "36rem")
        (decl margin "2rem auto")
        (decl background-color "#0f1720")
        (decl color "#f4efe6")
        (decl padding "1.5rem")))

    (test "lighthouse page says the light is on"
      (do
        (let markup (Std.Html.Document.to_string (home_doc)))
        (#expect (Std.String.contains markup (~needle "LIGHT ON")))))))
