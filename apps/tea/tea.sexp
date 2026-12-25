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
        (Std.Html.Document.Head.of "Tea timer")
        (Std.Html.main
          (~class page_css)
          (Std.Html.h1 (Std.Html.text "Tea timer"))
          (Std.Html.p (Std.Html.text "Steep times for a quiet compile."))
          (Std.Html.ul
            (Std.Html.li (~class item_css) (Std.Html.text "Green tea · 2 minutes"))
            (Std.Html.li (~class item_css) (Std.Html.text "Oolong · 3 minutes"))
            (Std.Html.li (~class item_css) (Std.Html.text "Black tea · 4 minutes"))))))

    (let item_css (css (decl margin "0.4rem 0") (decl color "#2f4f3e")))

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
        (decl max-width "34rem")
        (decl margin "2rem auto")))

    (test "tea page lists three steeps"
      (do
        (let markup (Std.Html.Document.to_string (home_doc)))
        (#expect (Std.String.contains markup (~needle "Oolong")))))))
