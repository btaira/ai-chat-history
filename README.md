# AI Chat History

Browse and export your ChatGPT and Claude conversations locally.

Based on the [original Chat History repository](https://github.com/mirableio/chat-history). See [LICENSE](LICENSE) for the original MIT notice.

![Screenshot](screenshot.png)

## Interactive demo

[`chat-history-demo`](https://btaira.github.io/ai-chat-history/chat-history-demo/) walks through the app using screenshots and fictional data. To preview it locally, open that file in a browser. For GitHub Pages, use the `main` branch and the `/docs` publishing folder. The demo is served at `/ai-chat-history/chat-history-demo/` once Pages is enabled.

## Getting Started

Requires Python 3.11+ and [uv](https://docs.astral.sh/uv/getting-started/installation/).

1. **Export your chats** from [ChatGPT](https://chatgpt.com/#settings/DataControls) or
   [Claude](https://claude.ai/settings/data-privacy-controls) (Settings → Export data).
   Both services send a ZIP file by email.

2. **Clone this repository**, then open a terminal in its root folder.

   ```bash
   git clone https://github.com/btaira/ai-chat-history.git
   cd ai-chat-history
   ```

3. **Save the ZIP** in the checkout folder or Downloads. Run the setup wizard from the checkout:

   ```bash
   uv run --locked chat-history
   ```

   The wizard finds your export files, configures everything, and opens the browser.

Next time, run `uv run --locked chat-history` from the same checkout to start browsing. Pull updates from this repository and run `uv sync --locked` to update its local environment.

To export all conversations as markdown (useful for feeding to other AI tools):

```bash
uv run --locked chat-history export
```

## Features

- Unified conversation browser for ChatGPT and Claude exports
- Provider-aware favorites and external links
- Full-text search with optional semantic search (OpenAI embeddings + FAISS)
- Activity and token statistics
- Export conversations to markdown for downstream AI workflows

## CLI Reference

Run commands from this checkout as `uv run --locked chat-history <command>`. An editable tool install also exposes the `chat-history` command directly.

| Command | Description |
|---------|-------------|
| *(none)* | Start server if configured, otherwise run setup wizard |
| `init` | Run the interactive setup wizard |
| `serve` | Start the web server |
| `export` | Export conversations to markdown |
| `inspect` | Print conversation and message counts |
| `install` | Sync the local checkout’s locked environment |

### serve

```bash
uv run --locked chat-history serve [--host 127.0.0.1] [--port 8080] [--no-browser]
```

### export

```bash
uv run --locked chat-history export [--provider chatgpt|claude|gemini|all] [--out DIR] [--clean]
                        [--exclude-system] [--exclude-tool]
                        [--exclude-thinking] [--exclude-attachments]
```

- `--clean` removes old export files before writing (scoped to `--provider` if set)
- Default output: `./data/export/{chatgpt|claude}/`

### init

```bash
uv run --locked chat-history init [--path DIR]
```

Scans the current folder and `~/Downloads` for export ZIPs, validates them,
extracts to `./data/`, writes `./data/.env`, and offers to start the server.
Supports adding a second provider to an existing setup.

## Configuration

All config lives in `./data/.env` (created by the wizard or manually):

| Variable | Default | Description |
|----------|---------|-------------|
| `CHAT_HISTORY_DATA_DIR` | `data` | Root directory for derived data |
| `CHAT_HISTORY_CHATGPT_PATH` | — | Path to ChatGPT export folder or `conversations.json` |
| `CHAT_HISTORY_CLAUDE_PATH` | — | Path to Claude export folder or `conversations.json` |
| `CHAT_HISTORY_OPENAI_ENABLED` | `false` | Enable semantic search |
| `OPENAI_API_KEY` | — | Required if semantic search is enabled |
| `OPENAI_ORGANIZATION` | — | Optional OpenAI org |
| `OPENAI_EMBEDDING_MODEL` | `text-embedding-3-small` | Embedding model for semantic search |
| `CHAT_HISTORY_SETTINGS_DB_PATH` | — | Override path for settings SQLite DB |

## Developer Setup

```bash
make install    # uv sync
make dev        # uvicorn with hot-reload on :8080
make test       # run tests
```

Install as a global command from the local repo (editable, changes reflected immediately):

```bash
make tool-install         # uv tool install -e .
chat-history              # works from any directory
make tool-uninstall       # uv tool uninstall ai-chat-history
```

## Notes

- Export is non-destructive by default. Existing files remain unless `--clean` is used.
- Token stats for Claude are approximate (fallback tokenizer), not exact Claude-native counts.
