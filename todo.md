# ai-chat-history — TODO

## Portfolio review

**Recommendation:** Maintain

Local conversation import, browse and export tool with parser and API fixtures. Server and browser UI have existing edits.

**Evidence inspected:** README.md; pyproject.toml; chat_history/server.py; tests/test_parsers.py; tests/test_api.py.

### Next three steps

1. [ ] Preserve the current server/UI edits and verify what remains local during imports and exports.
2. [ ] Test a duplicate import and round-trip export using the bundled synthetic fixtures for each supported provider.
3. [ ] Document backup and restore for the local data folder and publish one reproducible Windows setup path.

*Scope: local static review. Runtime, paid calls, and deployment were not re-verified in this pass.*
