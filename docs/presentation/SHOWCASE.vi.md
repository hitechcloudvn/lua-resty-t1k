<p align="center"><img src="images/banner-vi.png" alt="lua-resty-t1k"></p>

# Showcase: lua-resty-t1k

[English](SHOWCASE.md) · **Tiếng Việt** · [Về README](../../README.vi.md)

Thư viện OpenResty hỏi bộ phát hiện HiTechCloud vCWAF cho từng yêu cầu.

Tải về: [PowerPoint](lua-resty-t1k-vi.pptx) · [PDF](lua-resty-t1k-vi.pdf)

## Phát hiện ngay trong Nginx

| Trước đây | Với dự án này |
| --- | --- |
| Luật Nginx so chuỗi ký tự do bạn tự duy trì | Dịch vụ phát hiện quyết định, Nginx chỉ hỏi |
| Mỗi lần kiểm lại mở một kết nối mới | Kết nối rảnh được giữ và dùng lại |
| Tường lửa không thấy phản hồi | Tuỳ chọn báo mã trạng thái, header và phần đầu body |

## Thư viện có gì

<img src="images/features-vi.png" alt="Chỉ vài hàm gọi; block, monitor, off; Socket, IP hoặc tên miền; Dùng lại kết nối; Báo phản hồi; Bỏ qua tệp media">

## Các pha trong OpenResty

<img src="images/flow-vi.png" alt="access → header_filter → body_filter → log">

## Module trong lib/resty/t1k

| Thành phần | Nhiệm vụ |
| --- | --- |
| handler.lua | Biến kết luận thành câu trả lời hoặc cho đi tiếp |
| request.lua, response.lua | Tạo bản tin T1K |
| socket.lua, buffer.lua | Quản lý kết nối và bộ đệm dữ liệu |
| t/ | Các tệp kiểm thử |

## Gắn vào một location

1. Cài rock
2. Thêm khối access và header_filter
3. Muốn báo phản hồi thì đặt log_resp = true và thêm hai khối nữa
4. Nạp lại OpenResty rồi gửi thử một yêu cầu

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

## Phạm vi của bản Lua

- **Cần OpenResty.** Nginx thường không có lua_nginx_module thì không nạp được
- **Không tự thăm dò.** Thư viện không kiểm tra tình trạng bộ phát hiện, hãy xử lý lỗi do_access trong mã của bạn
- **Phản hồi chỉ được báo, không chặn.** log_resp gửi dữ liệu sau khi yêu cầu đã xong

## Xem trước bài giới thiệu

[<img src="images/deck-vi.png" alt="Xem trước bài giới thiệu">](lua-resty-t1k-vi.pdf)
