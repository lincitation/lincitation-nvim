package-lock.json: package.json
	npm install --package-lock-only

node_modules: package-lock.json
	npm ci
	touch node_modules

.luarocks: lincitation-nvim-scm-1.rockspec
	luarocks test --tree .luarocks --prepare lincitation-nvim-scm-1.rockspec
	touch .luarocks

.PHONY: fmt
fmt: node_modules
	npm exec stylua -- .

.PHONY: lint
lint: node_modules .luarocks
	.luarocks/bin/luacheck .
	npm exec stylua -- --check .

.PHONY: test
test: .luarocks
	.luarocks/bin/busted < /dev/null

.PHONY: clean
clean:
	rm -rf node_modules .luarocks

.PHONY: check
check: fmt lint test
