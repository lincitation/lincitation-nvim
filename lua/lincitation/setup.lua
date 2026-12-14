local create_prompt_lsp_command = require('lincitation.create_prompt_lsp_command')

local function setup(lincitation_server_config)
    vim.lsp.config('lincitation', vim.tbl_extend('force', lincitation_server_config, { on_attach = create_prompt_lsp_command }))
    vim.lsp.enable('lincitation')
end

if describe then
    describe('setup', function()
        local lincitation_server_config = {
            cmd = { 'lincitation', '--inference-server-address', '127.0.0.1:8080', '--model', 'qwen3-8b', '--temperature', '0' },
            filetypes = { 'markdown' },
        }

        it('registers the server command', function()
            local expected_cmd = lincitation_server_config.cmd

            setup(lincitation_server_config)

            local cmd = vim.lsp.config.lincitation.cmd

            assert.same(expected_cmd, cmd)
        end)

        it('creates the PromptLSP command when the server attaches', function()
            setup(lincitation_server_config)

            local on_attach = vim.lsp.config.lincitation.on_attach

            assert.equal(create_prompt_lsp_command, on_attach)
        end)

        it('enables the server', function()
            setup(lincitation_server_config)

            local is_enabled = vim.lsp.is_enabled('lincitation')

            assert.is_true(is_enabled)
        end)
    end)
end

return setup
