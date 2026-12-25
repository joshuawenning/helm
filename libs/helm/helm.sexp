(mount Std)

(add
  (module Helm
    (type Handler
      (doc "A route or middleware handler.")
      (fn ((at (global) Std.Http.Request) Params)
        (at (local) Std.Http.Reply)
        (effects Std.Console.Service Std.Files.Read.Service)))

    (type Param (doc "A named path capture such as :id.") (record (.name String) (.value String)))
    (type Params (doc "Path captures for the matched route.") (Std.Array Param))

    (type Route
      (doc "One method + path pattern bound to a handler.")
      (record
        (.method Std.Http.Method)
        (.path String)
        (.segments (Std.Array Segment))
        (.handler Handler)))

    (type Segment
      (doc "One compiled route pattern piece: a literal or a :capture.")
      (variant (Lit String) (Capture String)))

    (fn add_route
      (doc "Register a method + path handler on the app.")
      ((self t) (method Std.Http.Method) (path String) (handler Handler)) (returns t)
      (do
        (Std.Array.Buf.push
          (.routes self)
          (Route .method method .path path .segments (compile_pattern path) .handler handler))
        self))

    (fn app
      (doc "Create an empty Helm application.")
      () (returns t)
      (t .routes (Std.Array.Buf.new)))

    (fn bind_addr
      (doc "Read HOST and PORT, defaulting to 127.0.0.1:8080. Production deploys set HOST=0.0.0.0.")
      () (returns (at (global) String)) (effects Std.Env.Service) (errors (:invalid_utf8 String))
      (interpolate
        (hole (Std.Env.get_or "HOST" "127.0.0.1"))
        ":"
        (hole (Std.Env.get_or "PORT" "8080"))))

    (fn body_text
      (doc "Decode a request body as UTF-8 text, or None when the bytes are not text.")
      ((req (at (global) Std.Http.Request))) (returns (Std.Option String))
      (Std.Bytes.to_utf8 (.body req)))

    (fn compile_pattern
      (doc "Split a route pattern into literal and capture segments.")
      ((pattern String)) (returns (Std.Array Segment))
      (do
        (let parts (path_segments pattern))
        (let out (Std.Array.Buf.new))
        (let (mut i) 0)
        (let n (Std.Array.len parts))
        (while (< i n)
          (do
            (let part (Std.Array.at parts i))
            (match (Std.String.Slice.strip_prefix part (~prefix ":"))
              ((Std.Option.Some name)
                (Std.Array.Buf.push out (Segment.Capture (Std.Clone.clone name))))
              (Std.Option.None (Std.Array.Buf.push out (Segment.Lit part))))
            (set i (+ i 1))))
        (Std.Array.Buf.take out)))

    (fn content_type
      (doc "Guess a static file Content-Type from its path.")
      ((path String)) (returns String)
      (if (Std.String.ends_with path (~suffix ".css"))
        "text/css; charset=utf-8"
        (if (Std.String.ends_with path (~suffix ".js"))
          "text/javascript; charset=utf-8"
          (if (Std.String.ends_with path (~suffix ".html"))
            "text/html; charset=utf-8"
            (if (Std.String.ends_with path (~suffix ".svg"))
              "image/svg+xml"
              (if (Std.String.ends_with path (~suffix ".png"))
                "image/png"
                (if (Std.String.ends_with path (~suffix ".jpg"))
                  "image/jpeg"
                  (if (Std.String.ends_with path (~suffix ".txt"))
                    "text/plain; charset=utf-8"
                    "application/octet-stream"))))))))

    (fn dispatch
      (doc "Find the first matching route and run it, or return 404.")
      ((self t) (req (at (global) Std.Http.Request))) (returns (at (local) Std.Http.Reply))
      (dispatch_from self req (path_segments (Std.Http.Request.path req)) 0))

    (fn dispatch_from
      (doc "Walk routes from index i until one matches.")
      ((self t) (req (at (global) Std.Http.Request)) (actual (Std.Array String)) (i Int))
      (returns (at (local) Std.Http.Reply))
      (if (>= i (Std.Array.Buf.len (.routes self)))
        (not_found)
        (do
          (let route (Std.Array.Buf.at (.routes self) i))
          (if (== (.method route) (.method req))
            (match (match_segments (.segments route) actual)
              ((Std.Option.Some params) ((.handler route) req params))
              (Std.Option.None (dispatch_from self req actual (+ i 1))))
            (dispatch_from self req actual (+ i 1))))))

    (fn get
      (doc "Register a GET route.")
      ((self t) (path String) (handler Handler)) (returns t)
      (add_route self Std.Http.Method.Get path handler))

    (fn html
      (doc "Turn a typed Html.Document into a 200 HTML reply.")
      ((doc Std.Html.Document)) (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed (Std.Http.Response.html 200 (Std.Html.Document.to_string doc))))

    (fn html_status
      (doc "Turn a typed Html.Document into an HTML reply with an explicit status.")
      ((status Int) (doc Std.Html.Document)) (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed (Std.Http.Response.html status (Std.Html.Document.to_string doc))))

    (fn identity
      (doc "Middleware that leaves the handler unchanged.")
      ((next Handler)) (returns Handler)
      (fn ((req (at (global) Std.Http.Request)) (params Params)) (next req params)))

    (fn logger
      (doc "Log each request method and path, then call the next handler.")
      ((next Handler)) (returns Handler) (effects Std.Console.Service)
      (fn ((req (at (global) Std.Http.Request)) (params Params))
        (do
          (Std.Console.Service.print
            (interpolate
              (hole (Std.Http.Method.to_string (.method req)))
              " "
              (hole (Std.Http.Request.path req))))
          (next req params))))

    (fn match_pattern
      (doc "Match a route pattern against a request path, returning captures on success.")
      ((pattern String) (path String)) (returns (Std.Option Params))
      (match_segments (compile_pattern pattern) (path_segments path)))

    (fn match_segments
      (doc "Match compiled route segments against already-split path segments.")
      ((expected (Std.Array Segment)) (actual (Std.Array String))) (returns (Std.Option Params))
      (if (!= (Std.Array.len expected) (Std.Array.len actual))
        Std.Option.None
        (do
          (let captures (Std.Array.Buf.new))
          (let (mut i) 0)
          (let n (Std.Array.len expected))
          (let (mut ok) true)
          (while (&& ok (< i n))
            (do
              (let want (Std.Array.at expected i))
              (let got (Std.Array.at actual i))
              (match want
                ((Segment.Lit lit) (if (== lit got) () (set ok false)))
                ((Segment.Capture name)
                  (Std.Array.Buf.push captures (Param .name name .value got))))
              (set i (+ i 1))))
          (if ok (Std.Option.Some (Std.Array.Buf.take captures)) Std.Option.None))))

    (fn not_found
      (doc "Return Helm's plain 404 reply.")
      () (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed (Std.Http.Response.text 404 "Not found")))

    (fn param
      (doc "Look up a path capture by name.")
      ((params Params) (name String)) (returns (Std.Option String))
      (do
        (let (mut found) Std.Option.None)
        (let (mut i) 0)
        (let n (Std.Array.len params))
        (while (&& (< i n) (Std.Option.is_none found))
          (do
            (let item (Std.Array.at params i))
            (if (== (.name item) name) (set found (Std.Option.Some (.value item))) ())
            (set i (+ i 1))))
        found))

    (fn path_segments
      (doc "Split a URL path into non-empty segments.")
      ((path String)) (returns (Std.Array String))
      (do
        (let parts (Std.String.split path (~on "/")))
        (let out (Std.Array.Buf.new))
        (let (mut i) 0)
        (let n (Std.Array.len parts))
        (while (< i n)
          (do
            (let part (Std.Array.at parts i))
            (if (Std.String.is_empty part) () (Std.Array.Buf.push out part))
            (set i (+ i 1))))
        (Std.Array.Buf.take out)))

    (fn post
      (doc "Register a POST route.")
      ((self t) (path String) (handler Handler)) (returns t)
      (add_route self Std.Http.Method.Post path handler))

    (fn redirect
      (doc "Redirect the browser to an internal path with 303 See Other.")
      ((path String)) (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed
        (Std.Http.Redirect.to_response (Std.Http.Redirect.see_other_path path) "/" false)))

    (fn router
      (doc "Turn an app into a Handler that ignores outer middleware params.")
      ((self t)) (returns Handler)
      (fn ((req (at (global) Std.Http.Request)) (_params Params)) (dispatch self req)))

    (fn safe_asset_path
      (doc "Join a public directory with a request path, rejecting parent traversal.")
      ((dir String) (path String)) (returns (Std.Option String))
      (if (|| (Std.String.contains path (~needle "..")) (Std.String.contains path (~needle "\\")))
        Std.Option.None
        (Std.Option.Some (interpolate (hole dir) (hole path)))))

    (fn serve
      (doc "Serve the app routes on HOST/PORT.")
      ((self t))
      (returns Unit)
      (effects
        Std.Env.Service
        Std.Console.Service
        Std.Files.Read.Service
        Std.Net.Tcp.Service
        Std.Reactor.Service
        Std.Crypto.Random.Service
        Std.Crypto.KeyExchange.Service
        Std.Time.Clock.Service)
      (errors (:invalid_utf8 String) (:net.bind String))
      (serve_handler (router self)))

    (fn serve_handler
      (doc "Listen with Http.Server using HOST/PORT and dispatch to handler.")
      (types (effects 'e))
      ((handler
          (at
            (global)
            (fn ((at (global) Std.Http.Request) Params)
              (at (local) Std.Http.Reply)
              (effects 'e)
              (errors)))))
      (returns Unit)
      (effects
        Std.Env.Service
        Std.Net.Tcp.Service
        Std.Reactor.Service
        Std.Crypto.Random.Service
        Std.Crypto.KeyExchange.Service
        Std.Time.Clock.Service
        'e)
      (errors (:invalid_utf8 String) (:net.bind String))
      (Std.Http.Server.serve
        (Std.Http.Server.Config.make (~bind (bind_addr)))
        (fn ((req (at (global) Std.Http.Request)))
          (if (Std.Browser.Runtime.is_asset_path (Std.Http.Request.path req))
            (Std.Http.Reply.fixed (Std.Browser.Runtime.serve_request req))
            (handler req [])))))

    (fn serve_public
      (doc "Serve the app and files from public/.")
      ((self t))
      (returns Unit)
      (effects
        Std.Env.Service
        Std.Console.Service
        Std.Files.Read.Service
        Std.Net.Tcp.Service
        Std.Reactor.Service
        Std.Crypto.Random.Service
        Std.Crypto.KeyExchange.Service
        Std.Time.Clock.Service)
      (errors (:invalid_utf8 String) (:net.bind String))
      (serve_handler (static (router self) (~dir "public"))))

    (fn static
      (doc "Serve files from ~dir, falling through to the next handler when a file is missing.")
      ((next Handler) (~dir String)) (returns Handler) (effects Std.Files.Read.Service)
      (fn ((req (at (global) Std.Http.Request)) (params Params))
        (if (!= (.method req) Std.Http.Method.Get)
          (next req params)
          (match (safe_asset_path dir (Std.Http.Request.path req))
            (Std.Option.None (next req params))
            ((Std.Option.Some file)
              (match (Std.Files.Path.parse file)
                (parsed
                  (if (Std.Bool.not (Std.Files.exists parsed))
                    (next req params)
                    (match (Std.Files.read_bytes parsed)
                      (bytes
                        (Std.Http.Reply.fixed
                          (Std.Http.Response.bytes 200 (content_type file) bytes)))
                      ((error _) (next req params)))))
                ((error _) (next req params))))))))

    (type t
      (doc "A Helm application: a mutable list of routes.")
      (record (.routes (mut (Std.Array.Buf Route)))))

    (fn text
      (doc "Return a 200 text/plain reply.")
      ((body String)) (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed (Std.Http.Response.text 200 body)))

    (fn text_status
      (doc "Return a text/plain reply with an explicit status.")
      ((status Int) (body String)) (returns (at (local) Std.Http.Reply))
      (Std.Http.Reply.fixed (Std.Http.Response.text status body)))

    (test "Ship runtime asset paths are recognized"
      (do
        (#expect (Std.Browser.Runtime.is_asset_path "/__ship/styles.css"))
        (#expect (Std.Bool.not (Std.Browser.Runtime.is_asset_path "/hello.txt")))))

    (test "compiled segments capture :id and reject a different path"
      (do
        (match (match_segments (compile_pattern "/notes/:id") (path_segments "/notes/42"))
          ((Std.Option.Some params)
            (do
              (#expect (== (param params "id") (Std.Option.Some "42")))
              (#expect (== (Std.Array.len params) 1))))
          (Std.Option.None (#expect false)))
        (#expect
          (Std.Option.is_none
            (match_segments (compile_pattern "/notes/:id") (path_segments "/notes"))))
        (#expect (Std.Option.is_some (match_segments (compile_pattern "/") (path_segments "/"))))))

    (test "match_pattern captures :id and rejects a different path"
      (do
        (match (match_pattern "/notes/:id" "/notes/3")
          ((Std.Option.Some params)
            (do
              (#expect (== (param params "id") (Std.Option.Some "3")))
              (#expect (== (Std.Array.len params) 1))))
          (Std.Option.None (#expect false)))
        (#expect (Std.Option.is_none (match_pattern "/notes/:id" "/notes")))
        (#expect (Std.Option.is_some (match_pattern "/" "/")))))))
