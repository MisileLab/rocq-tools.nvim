local lsp = require('rocq-tools.lsp')
local install = require('rocq-tools.install')

describe('lsp.enable capabilities', function()
  local orig_star
  local orig_vsrocq
  local orig_offer
  local orig_activate
  local orig_executable
  local orig_blink

  before_each(function()
    orig_star = vim.lsp.config['*']
    orig_vsrocq = vim.lsp.config[lsp.NAME]
    orig_offer = install.offer
    orig_activate = install.activate
    orig_executable = vim.fn.executable
    orig_blink = package.loaded['blink.cmp']

    install.offer = function() end
    install.activate = function() end
    vim.fn.executable = function()
      return 0
    end
    lsp.enabled = false
  end)

  after_each(function()
    vim.lsp.config['*'] = orig_star or {}
    vim.lsp.config[lsp.NAME] = orig_vsrocq or {}
    install.offer = orig_offer
    install.activate = orig_activate
    vim.fn.executable = orig_executable
    package.loaded['blink.cmp'] = orig_blink
    lsp.enabled = false
  end)

  it('merges blink.cmp, global *, and existing vsrocq capabilities', function()
    package.loaded['blink.cmp'] = {
      get_lsp_capabilities = function(_, _)
        return { textDocument = { completion = { completionItem = { snippetSupport = true } } } }
      end,
    }
    vim.lsp.config('*', {
      capabilities = { textDocument = { semanticTokens = { multilineTokenSupport = true } } },
    })
    vim.lsp.config(lsp.NAME, {
      capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
    })

    lsp.enable()

    local caps = vim.lsp.config[lsp.NAME].capabilities
    assert.is_true(caps.textDocument.completion.completionItem.snippetSupport)
    assert.is_true(caps.textDocument.semanticTokens.multilineTokenSupport)
    assert.is_true(caps.workspace.didChangeWatchedFiles.dynamicRegistration)
    assert.is_true(vim.lsp.config[lsp.NAME].settings.vsrocq == nil)
  end)
end)
