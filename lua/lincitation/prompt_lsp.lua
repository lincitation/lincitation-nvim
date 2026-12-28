local function prompt_lsp(lincitation_client, user_prompt)
    lincitation_client:notify('experimental/didChangePrompt', { prompt = user_prompt.args })
end

if describe then
    describe('prompt_lsp', function()
        it('sends the user prompt through the didChangePrompt notification', function()
            local lincitation_client = { calls = {} }
            local user_prompt = { args = 'Flag every typo.' }
            local expected_notification = { 'notify', 'experimental/didChangePrompt', { prompt = user_prompt.args } }

            function lincitation_client:notify(method, params)
                table.insert(self.calls, { 'notify', method, params })
            end

            prompt_lsp(lincitation_client, user_prompt)

            local notification = lincitation_client.calls[1]

            assert.same(expected_notification, notification)
        end)
    end)
end

return prompt_lsp
