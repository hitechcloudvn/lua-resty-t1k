<p align="center"><img src="docs/presentation/images/banner-vi.png" alt="lua-resty-t1k: Thư viện OpenResty hỏi bộ phát hiện HiTechCloud vCWAF cho từng yêu cầu"></p>

# lua-resty-t1k

[English](README.md) · **Tiếng Việt**

`lua-resty-t1k` hiện thực giao thức T1K bằng Lua. Máy chủ OpenResty gửi header và body của yêu cầu tới dịch vụ phát hiện của [HiTechCloud vCWAF](https://github.com/hitechcloudvn/HiTechCloud_vCWAF) rồi chặn những gì bị kết luận là tấn công. Plugin Kong của vCWAF cũng dùng thư viện này.

**Showcase**: [tính năng, luồng xử lý, thành phần](docs/presentation/SHOWCASE.vi.md) · **Bài giới thiệu**: [PowerPoint](docs/presentation/lua-resty-t1k-vi.pptx), [PDF](docs/presentation/lua-resty-t1k-vi.pdf)

<p align="center"><img src="docs/presentation/images/features-vi.png" alt="Thư viện có gì: Chỉ vài hàm gọi; block, monitor, off; Socket, IP hoặc tên miền; Dùng lại kết nối; Báo phản hồi; Bỏ qua tệp media"></p>

## Cách hoạt động

<p align="center"><img src="docs/presentation/images/flow-vi.png" alt="access → header_filter → body_filter → log"></p>

## Tên

Triển khai bằng Lua của giao thức T1K cho [HiTechCloud_vCWAF](https://github.com/hitechcloudvn/HiTechCloud_vCWAF) Web Application Firewall.

## Trạng thái

[![Test](https://img.shields.io/github/actions/workflow/status/hitechcloudvn/lua-resty-t1k/test.yml?logo=github&style=flat-square)](https://github.com/hitechcloudvn/lua-resty-t1k/actions)

## Cài đặt

```bash
luarocks install lua-resty-t1k
```

Nếu bạn ở Trung Quốc đại lục

```bash
luarocks install lua-resty-t1k --server https://luarocks.cn
```

## Ví dụ sử dụng

```lua
location / {
    access_by_lua_block {
        local t1k = require "resty.t1k"

        local t = {
            mode = "block",                            -- block hoặc monitor hoặc off, mặc định off
            host = "unix:/workdir/snserver.sock",      -- bắt buộc, host dịch vụ phát hiện của HiTechCloud vCWAF, hỗ trợ unix domain socket, IP hoặc tên miền, chuỗi
            port = 8000,                               -- bắt buộc khi host là IP hoặc tên miền, cổng dịch vụ phát hiện của HiTechCloud vCWAF, số nguyên
            connect_timeout = 1000,                    -- thời gian chờ kết nối, tính bằng mili giây, số nguyên, mặc định 1s (1000ms)
            send_timeout = 1000,                       -- thời gian chờ gửi, tính bằng mili giây, số nguyên, mặc định 1s (1000ms)
            read_timeout = 1000,                       -- thời gian chờ đọc, tính bằng mili giây, số nguyên, mặc định 1s (1000ms)
            req_body_size = 1024,                      -- kích thước body request, tính bằng KB, số nguyên, mặc định 1MB (1024KB)
            keepalive_size = 256,                      -- số kết nối idle đồng thời tối đa tới dịch vụ phát hiện của HiTechCloud vCWAF, số nguyên, mặc định 256
            keepalive_timeout = 60000,                 -- thời gian chờ của kết nối idle, tính bằng mili giây, số nguyên, mặc định 60s (60000ms)
            remote_addr = "http_x_forwarded_for: 1",   -- địa chỉ remote lấy từ ngx.var.VARIABLE, chuỗi, mặc định lấy từ ngx.var.remote_addr
            log_resp = false,                          -- báo cáo phản hồi về dịch vụ phát hiện của HiTechCloud vCWAF, boolean, mặc định false
            resp_body_size = 4,                        -- kích thước body phản hồi cần báo cáo, tính bằng KB, số nguyên, mặc định 4KB, chỉ dùng khi log_resp là true
            extra_ignored_content_types = "text/csv",  -- thêm loại content-type của phản hồi cần bỏ qua, phân tách bằng dấu phẩy, chuỗi, chỉ dùng khi log_resp là true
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

    -- hai khối sau chỉ bắt buộc khi log_resp là true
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

### Ghi log phản hồi

Khi bật `log_resp`, dòng trạng thái, header và tối đa `resp_body_size` KB body của phản hồi sẽ được báo cáo về dịch vụ phát hiện của HiTechCloud vCWAF sau khi request hoàn tất. Báo cáo được gửi từ `ngx.timer`, vì vậy không làm tăng độ trễ cho chính phản hồi.

Phản hồi bị bỏ qua khi request đã bị chặn, hoặc khi `Content-Type` của phản hồi khớp với một loại bị bỏ qua có sẵn (audio, video, font, image và các loại media nhị phân khác). Dùng `extra_ignored_content_types` để bỏ qua thêm các loại content-type khác.

## Lua Resty T1K so với C T1K

[C T1K](https://t1k.hitechcloud.vn/), thuộc bản doanh nghiệp của HiTechCloud vCWAF, là chế độ triển khai viết bằng ngôn ngữ C nhằm đạt hiệu năng cao hơn.
Nó tương thích với mọi phiên bản Nginx và không bắt buộc triển khai qua OpenResty (lua_nginx_module).

|                       | Lua Resty T1K | C T1K |
|-----------------------|---------------|-------|
| Phát hiện request     | Có             | Có     |
| Phát hiện phản hồi    | Không             | Có     |
| Kiểm tra sức khỏe*    | Không             | Có     |
| Bảo vệ cookie         | Không             | Có     |
| Bảo vệ bot            | Không             | Có     |
| Thống kê phía proxy   | Không             | Có     |

&ast; APISIX triển khai chức năng kiểm tra sức khỏe cho plugin `hitechcloud-vcwaf`. Để biết thêm thông tin, xem [tài liệu HiTechCloud_vCWAF](https://github.com/hitechcloudvn/HiTechCloud_vCWAF).

## Giấy phép

Apache License 2.0, xem [LICENSE](LICENSE).

## Tài liệu dự án

[Giấy phép](LICENSE) · [Chính sách bảo mật](SECURITY.md) · [Đóng góp](CONTRIBUTING.md) · [Quy tắc ứng xử](CODE_OF_CONDUCT.md) · [Hỗ trợ](SUPPORT.md)
