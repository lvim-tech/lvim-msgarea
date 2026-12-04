-- `:help` completion ranks every help tag on the runtimepath, not only what `getcompletion` offers.

local native = require("lvim-msgarea.integrations.native")

describe("lvim-msgarea: help tags for completion")

it("reads each tag of every doc/tags on the runtimepath once", function()
    local one, two = vim.fn.tempname(), vim.fn.tempname()
    for dir, lines in pairs({
        [one] = { "qqx-alpha\ta.txt\t/*qqx-alpha*", "qqx-shared\ta.txt\t/*qqx-shared*" },
        [two] = { "qqx-shared\tb.txt\t/*qqx-shared*", "qqx/path\tb.txt\t/*qqx\\/path*" },
    }) do
        vim.fn.mkdir(dir .. "/doc", "p")
        vim.fn.writefile(lines, dir .. "/doc/tags")
        vim.opt.runtimepath:append(dir)
    end
    local mine = vim.tbl_filter(function(tag)
        return vim.startswith(tag, "qqx")
    end, native.help_tags())
    eq({ "qqx-alpha", "qqx-shared", "qqx/path" }, mine)
end)

it("puts the tag typed in full first, then the manuals, then the rest, each in ranked order", function()
    local function items(...)
        return vim.tbl_map(function(text)
            return { text = text }
        end, { ... })
    end
    eq(
        items("lvim", "lvim-ui.txt", "lvim.txt", "lvim-ui-usage", "loose-vim.txt", ":LvimGit"),
        native.order_help(items("lvim-ui-usage", "lvim-ui.txt", "loose-vim.txt", "lvim", "lvim.txt", ":LvimGit"), "lvim")
    )
end)
