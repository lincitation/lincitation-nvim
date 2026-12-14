rockspec_format = '3.0'

package = 'lincitation-nvim'
version = 'scm-1'

source = {
    url = 'git+https://github.com/lincitation/lincitation-nvim',
}

description = {
    summary = 'Neovim client hooks for the lincitation LSP server',
    license = 'Apache-2.0',
}

dependencies = {
    'lua >= 5.1',
}

test_dependencies = {
    'busted',
    'luacheck',
    'nlua',
}

build = {
    type = 'builtin',
}
