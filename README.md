<p align="center"><img src="docs/presentation/images/banner-en.png" alt="lua-resty-t1k: OpenResty library that asks the HiTechCloud vCWAF detector about each request"></p>

# lua-resty-t1k

**English** · [Tiếng Việt](README.vi.md)

`lua-resty-t1k` implements the T1K protocol in Lua. An OpenResty server can send request headers and body to the [HiTechCloud vCWAF](https://github.com/hitechcloudvn/HiTechCloud_vCWAF) detection service and block what it marks as an attack. The Kong plugin for vCWAF is built on the same library.

**Showcase**: [features, flow, components](docs/presentation/SHOWCASE.md) · **Overview deck**: [PowerPoint](docs/presentation/lua-resty-t1k-en.pptx), [PDF](docs/presentation/lua-resty-t1k-en.pdf)

<p align="center"><img src="docs/presentation/images/features-en.png" alt="What the library offers: A few calls; block, monitor, off; Socket, IP or domain; Connection reuse; Response reporting; Media skipped"></p>

## How it works

<p align="center"><img src="docs/presentation/images/flow-en.png" alt="access → header_filter → body_filter → log"></p>

## Name

Lua implementation of the T1K protocol for [HiTechCloud_vCWAF](https://github.com/hitechcloudvn/HiTechCloud_vCWAF) Web Application Firewall.

## Status

[![Test](https://img.shields.io/github/actions/workflow/status/hitechcloudvn/lua-resty-t1k/test.yml?logo=github&style=flat-square)](https://github.com/hitechcloudvn/lua-resty-t1k/actions)

## Installation

```bash
luarocks install lua-resty-t1k
```

If you are in Mainland China

```bash
luarocks install lua-resty-t1k --server https://luarocks.cn
```

## Synopsis

```lua
location / {
    access_by_lua_block {
        local t1k = require "resty.t1k"

        local t = {
            mode = "block",                            -- block or monitor or off, default off
            host = "unix:/workdir/snserver.sock",      -- required, HiTechCloud vCWAF WAF detection service host, unix domain socket, IP, or domain is supported, string
            port = 8000,                               -- required when the host is an IP or domain, HiTechCloud vCWAF WAF detection service port, integer
            connect_timeout = 1000,                    -- connect timeout, in milliseconds, integer, default 1s (1000ms)
            send_timeout = 1000,                       -- send timeout, in milliseconds, integer, default 1s (1000ms)
            read_timeout = 1000,                       -- read timeout, in milliseconds, integer, default 1s (1000ms)
            req_body_size = 1024,                      -- request body size, in KB, integer, default 1MB (1024KB)
            keepalive_size = 256,                      -- maximum concurrent idle connections to the HiTechCloud vCWAF WAF detection service, integer, default 256
            keepalive_timeout = 60000,                 -- idle connection timeout, in milliseconds, integer, default 60s (60000ms)
            remote_addr = "http_x_forwarded_for: 1",   -- remote address from ngx.var.VARIABLE, string, default from ngx.var.remote_addr
            log_resp = false,                          -- report the response to the HiTechCloud vCWAF WAF detection service, boolean, default false
            resp_body_size = 4,                        -- response body size to report, in KB, integer, default 4KB, only used when log_resp is true
            extra_ignored_content_types = "text/csv",  -- extra response content types to skip, comma separated, string, only used when log_resp is true
        }

        local ok, err, _ = t1k.do_access(t, true)
        if not ok then 
            ngx.log(ngx.ERR, err)
        end
    }

    header_filter_by_lua_block {
        local t1k = require "resty.t1k"
        t1k.do_header_filter()
    }

    -- the following two blocks are only required when log_resp is true
    body_filter_by_lua_block {
        local t1k = require "resty.t1k"
        t1k.do_body_filter()
    }

    log_by_lua_block {
        local t1k = require "resty.t1k"
        t1k.do_log()
    }
}
```

### Response Logging

When `log_resp` is enabled, the response status line, headers, and up to `resp_body_size` KB of the response body are
reported to the HiTechCloud vCWAF WAF detection service after the request completes. The report is sent from a `ngx.timer`, so it
does not add latency to the response itself.

Responses are skipped when the request was already blocked, or when the response `Content-Type` matches a built-in
ignored type (audio, video, font, image, and other binary media types). Use `extra_ignored_content_types` to skip
additional content types.

## Lua Resty T1K vs. C T1K

[C T1K](https://t1k.hitechcloud.vn/), as part of HiTechCloud vCWAF's enterprise edition, is a deployment mode crafted in C language for enhanced performance.
It is compatible with all versions of Nginx and does not require deployment via OpenResty (lua_nginx_module).

|                       | Lua Resty T1K | C T1K |
|-----------------------|---------------|-------|
| Request Detection     | Yes             | Yes     |
| Response Detection    | Report only             | Yes     |
| Health Checks*        | No             | Yes     |
| Cookie Protection     | No             | Yes     |
| Bot Protection        | No             | Yes     |
| Proxy-side Statistics | No             | Yes     |

&ast; APISIX implements health check functionality for the `hitechcloud-vcwaf` plugin. For more information, please see the [HiTechCloud_vCWAF documentation](https://github.com/hitechcloudvn/HiTechCloud_vCWAF).

## License

Apache License 2.0, see [LICENSE](LICENSE).

## Project documents

[License](LICENSE) · [Security policy](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Support](SUPPORT.md)
