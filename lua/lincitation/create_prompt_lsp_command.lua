local prompt_lsp = require('lincitation.prompt_lsp')

local function create_prompt_lsp_command(lincitation_client, buffer)
    vim.api.nvim_buf_create_user_command(buffer, 'PromptLSP', function(user_prompt)
        prompt_lsp(lincitation_client, buffer, user_prompt)
    end, { nargs = 1 })
end

if describe then
    describe('create_prompt_lsp_command', function()
        it('creates the PromptLSP command in the attached buffer', function()
            local buffer = vim.api.nvim_create_buf(false, true)

            create_prompt_lsp_command({}, buffer)

            local buffer_commands = vim.api.nvim_buf_get_commands(buffer, {})

            assert.is_not_nil(buffer_commands.PromptLSP)
        end)

        it('requires exactly one argument', function()
            local buffer = vim.api.nvim_create_buf(false, true)
            local expected_nargs = '1'

            create_prompt_lsp_command({}, buffer)

            local prompt_lsp_command_nargs = vim.api.nvim_buf_get_commands(buffer, {}).PromptLSP.nargs

            assert.equal(expected_nargs, prompt_lsp_command_nargs)
        end)
    end)
end

return create_prompt_lsp_command
