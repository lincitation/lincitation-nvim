# lincitation-nvim

Neovim client for the [lincitation](https://github.com/lincitation/lincitation) LSP server. It registers the server through `vim.lsp.config` and adds the `:PromptLSP` command to every buffer the server attaches to.

## Requirements

- [Neovim](https://neovim.io/) >= 0.11
- [lincitation](https://github.com/lincitation/lincitation) installed and in `PATH`
- If using authentication in lincitation inference server, `OPENAI_API_KEY` must be set in the environment Neovim runs in

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    'lincitation/lincitation-nvim',
    main = 'lincitation',
    opts = {
        cmd = {
            'lincitation',
            '--inference-server-address',
            '127.0.0.1:8080',
            '--model',
            'qwen3-8b',
            '--temperature',
            '0.8',
        },
        filetypes = { 'markdown', 'text' },
        root_markers = { '.git' },
    },
}
```

`opts` is passed to `vim.lsp.config('lincitation', opts)`, so it accepts any field of `vim.lsp.Config`.

> [!NOTE]
> Neovim sends text changes to the server every 150 ms by default, every change on the current buffer will fire a new request to the inference server. To send fewer changes while typing to save tokens and CPU, increase the debounce time (in milliseconds):
>
> ```lua
> vim.lsp.config('lincitation', {
>   flags = {
>     debounce_text_changes = 500,
>   },
> })
> ```

## Usage

```vim
:PromptLSP Flag every typo with warning severity.
```

`:PromptLSP` sends the prompt through `experimental/didChangePrompt` and pulls diagnostics for the current buffer. A new prompt cancels the pending diagnostics request of that buffer.

## Development

| Command | Description |
|---|---|
| `make fmt` | Formats the code with `stylua`. |
| `make lint` | Lints the code with `luacheck` and checks formatting with `stylua`. |
| `make test` | Runs the tests with `busted` inside Neovim through `nlua`. |
| `make check` | Runs `fmt`, `lint` and `test`. |
| `make clean` | Removes `node_modules` and `.luarocks`. |

Running these commands requires:

- [LuaJIT](https://luajit.org/) or [Lua](https://www.lua.org/) 5.1
- [LuaRocks](https://luarocks.org/)
- [Node.js](https://nodejs.org/) and npm
- [Neovim](https://neovim.io/) >= 0.11
- [make](https://www.gnu.org/software/make/)
- A C compiler
