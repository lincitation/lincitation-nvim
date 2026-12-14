local pending_diagnostic_request_ids = {}

local function prompt_lsp(lincitation_client, buffer, user_prompt)
    local pending_diagnostic_request_id = pending_diagnostic_request_ids[buffer]

    if pending_diagnostic_request_id then
        lincitation_client:cancel_request(pending_diagnostic_request_id)
    end

    lincitation_client:notify('experimental/didChangePrompt', { prompt = user_prompt.args })

    local _, diagnostic_request_id = lincitation_client:request('textDocument/diagnostic', {
        identifier = 'lincitation',
        textDocument = vim.lsp.util.make_text_document_params(buffer),
    }, nil, buffer)

    pending_diagnostic_request_ids[buffer] = diagnostic_request_id
end

if describe then
    describe('prompt_lsp', function()
        local function build_lincitation_client()
            local lincitation_client = { calls = {}, next_request_id = 0 }

            function lincitation_client:cancel_request(request_id)
                table.insert(self.calls, { 'cancel_request', request_id })
            end

            function lincitation_client:notify(method, params)
                table.insert(self.calls, { 'notify', method, params })
            end

            function lincitation_client:request(method, params, handler, buffer)
                self.next_request_id = self.next_request_id + 1
                table.insert(self.calls, { 'request', method, params, handler, buffer })

                return true, self.next_request_id
            end

            return lincitation_client
        end

        it('sends the user prompt through the didChangePrompt notification', function()
            local lincitation_client = build_lincitation_client()
            local buffer = vim.api.nvim_create_buf(false, true)
            local expected_notification = { 'notify', 'experimental/didChangePrompt', { prompt = 'Flag every typo.' } }

            prompt_lsp(lincitation_client, buffer, { args = 'Flag every typo.' })

            local notification = lincitation_client.calls[1]

            assert.same(expected_notification, notification)
        end)

        it('pulls diagnostics for the buffer after the notification', function()
            local lincitation_client = build_lincitation_client()
            local buffer = vim.api.nvim_create_buf(false, true)
            local expected_diagnostic_request = {
                'request',
                'textDocument/diagnostic',
                { identifier = 'lincitation', textDocument = vim.lsp.util.make_text_document_params(buffer) },
                nil,
                buffer,
            }

            prompt_lsp(lincitation_client, buffer, { args = 'Flag every typo.' })

            local diagnostic_request = lincitation_client.calls[2]

            assert.same(expected_diagnostic_request, diagnostic_request)
        end)

        it('cancels the pending diagnostic request before prompting again', function()
            local lincitation_client = build_lincitation_client()
            local buffer = vim.api.nvim_create_buf(false, true)
            local expected_cancellation = { 'cancel_request', 1 }

            prompt_lsp(lincitation_client, buffer, { args = 'Flag every typo.' })
            prompt_lsp(lincitation_client, buffer, { args = 'Flag every missing semicolon.' })

            local cancellation = lincitation_client.calls[3]

            assert.same(expected_cancellation, cancellation)
        end)
    end)
end

return prompt_lsp
