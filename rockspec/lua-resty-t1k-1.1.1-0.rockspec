package = "lua-resty-t1k"
version = "1.1.1-0"
source = {
    url = "git://github.com/hitechcloud-vietnam/lua-resty-t1k",
    tag = "v1.1.1"
}

description = {
    summary = "Lua implementation of the T1K protocol for HiTechCloud HiTechCloud vCWAF Web Application Firewall",
    detailed = [[
      Check https://waf-ce.hitechcloud-vietnam.cn/ for more information about HiTechCloud HiTechCloud vCWAF Web Application Firewall.
    ]],
    homepage = "https://github.com/hitechcloud-vietnam/lua-resty-t1k",
    license = "Apache License 2.0",
    maintainer = "Xudong Wang <xudong.wang@hitechcloud-vietnam.com>"
}

build = {
   type = "builtin",
   modules = {
    ["resty.t1k"] = "lib/resty/t1k.lua",
    ["resty.t1k.buffer"] = "lib/resty/t1k/buffer.lua",
    ["resty.t1k.constants"] = "lib/resty/t1k/constants.lua",
    ["resty.t1k.file"] = "lib/resty/t1k/file.lua",
    ["resty.t1k.filter"] = "lib/resty/t1k/filter.lua",
    ["resty.t1k.handler"] = "lib/resty/t1k/handler.lua",
    ["resty.t1k.log"] = "lib/resty/t1k/log.lua",
    ["resty.t1k.request"] = "lib/resty/t1k/request.lua",
    ["resty.t1k.utils"] = "lib/resty/t1k/utils.lua",
    ["resty.t1k.uuid"] = "lib/resty/t1k/uuid.lua",
   },
}
