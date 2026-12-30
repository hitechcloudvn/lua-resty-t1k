<p align="center"><img src="images/banner-en.png" alt="lua-resty-t1k"></p>

# lua-resty-t1k: showcase

**English** · [Tiếng Việt](SHOWCASE.vi.md) · [Back to README](../../README.md)

OpenResty library that asks the HiTechCloud vCWAF detector about each request.

Download: [PowerPoint](lua-resty-t1k-en.pptx) · [PDF](lua-resty-t1k-en.pdf)

## Detection from inside Nginx

| Before | With this project |
| --- | --- |
| Nginx rules match text patterns you maintain | A detection service decides, Nginx only asks |
| Each check opens a new connection | Idle connections are pooled and reused |
| Responses are invisible to the firewall | Optional reporting of status, headers and the start of the body |

## What the library offers

<img src="images/features-en.png" alt="A few calls; block, monitor, off; Socket, IP or domain; Connection reuse; Response reporting; Media skipped">

## Phases in OpenResty

<img src="images/flow-en.png" alt="access → header_filter → body_filter → log">

## Modules in lib/resty/t1k

| Part | What it does |
| --- | --- |
| handler.lua | Turns a verdict into an answer or lets the request pass |
| request.lua, response.lua | Build the T1K messages |
| socket.lua, buffer.lua | Connection handling and data buffers |
| t/ | Test files for the library |

## Wire it into a location

1. Install the rock
2. Add the access and header_filter blocks
3. Set log_resp = true and add two more blocks if you want response reports
4. Reload OpenResty and send a test request

```bash
luarocks install lua-resty-t1k

access_by_lua_block {
  local t1k = require "resty.t1k"
  local ok, err = t1k.do_access({
    mode = "block",
    host = "unix:/workdir/snserver.sock",
  }, true)
  if not ok then ngx.log(ngx.ERR, err) end
}
```

## Scope of the Lua version

- **Needs OpenResty.** Plain Nginx without lua_nginx_module cannot load it
- **No health checks.** The library does not probe the detector, handle errors from do_access in your code
- **Responses are reported, not blocked.** log_resp sends data after the request has finished

## Deck preview

[<img src="images/deck-en.png" alt="Deck preview">](lua-resty-t1k-en.pdf)
