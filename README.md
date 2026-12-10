# AI Chat History

Browse, search, and export conversations from ChatGPT, Claude, and Gemini in Google AI Studio with a local browser app.

Based on the [original Chat History repository](https://github.com/mirableio/chat-history). See [LICENSE](LICENSE) for the original MIT notice.

## Interactive demo

[Open the live demo](https://btaira.github.io/ai-chat-history/chat-history-demo/) for an interactive walkthrough with screenshots and fictional data. You can also open the [standalone HTML](docs/chat-history-demo/index.html) locally. GitHub Pages publishes the demo from `main` → `/docs`.

## Run locally with uv

Requires Python 3.11+ and [uv](https://docs.astral.sh/uv/getting-started/installation/).

1. Download an export from [ChatGPT](https://chatgpt.com/#settings/DataControls) or [Claude](https://claude.ai/settings/data-privacy-controls). For Gemini, download your saved Google AI Studio chats folder from Google Drive as a ZIP.

2. **Clone this repository**, then open a terminal in its root folder.

   ```bash
   git clone https://github.com/btaira/ai-chat-history.git
   cd ai-chat-history
   ```

3. **Save the ZIP** in the checkout folder or Downloads. Run the setup wizard from the checkout:

   ```bash
   uv run --locked chat-history init
   ```

   Choose the exports you want to import. The wizard can look in the checkout and Downloads, or you can enter a path directly. It saves configuration in `data/.env` and starts the app at `http://127.0.0.1:8080`.

To reopen the archive, run `uv run --locked chat-history` from the checkout. Run `init` again to add another provider or change an export path. Back up `data/gemini/` before re-importing a Google AI Studio ZIP because the wizard replaces that folder.

To export all conversations as markdown (useful for feeding to other AI tools):

```bash
uv run --locked chat-history export
```

## Run with Docker Compose

Run these commands from the checkout. Compose mounts `./data` into the container and binds the app to `127.0.0.1:8080`.

1. Put your export ZIPs in `data/` and run the setup wizard:

   ```bash
   docker compose run --rm --build chat-history chat-history init
   ```

   When prompted for an export path, enter its container path, such as `/app/data/claude-export.zip`. After the wizard saves the configuration and starts its temporary server, press Ctrl+C.

2. Start the app, then open `http://127.0.0.1:8080`:

   ```bash
   docker compose up -d
   ```

The app's **Import chats** page has provider-specific instructions. If you replace a configured export file, run `docker compose restart chat-history` to reload it. Use the same runtime for setup and launch because the wizard records absolute paths.

On Windows, set `$env:CHAT_HISTORY_HOST_DATA_DIR = (Resolve-Path .\data).Path` in PowerShell before running Compose to show Windows folder paths in the import guide. To add the optional **Restart Chat History** link for your Windows user, run `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\windows\install-launcher.ps1`, then run `docker compose up -d --force-recreate` in the same PowerShell session.

## Features

- Unified conversation browser for ChatGPT, Claude, and Google AI Studio exports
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
- Default output is `./data/export/<provider>/`, with a folder for each exported provider.

### init

```bash
uv run --locked chat-history init [--path DIR]
```

Looks for provider exports in the current folder and Downloads, accepts a manual path, and validates selected exports. The wizard saves configuration in `data/.env` and starts the local server.

## Configuration

The app reads `data/.env` from its working directory. Values already set in the environment take precedence.

| Variable | Default | Description |
|----------|---------|-------------|
| `CHAT_HISTORY_DATA_DIR` | `data` | Root directory for derived data |
| `CHAT_HISTORY_CHATGPT_PATH` | — | Path to ChatGPT export folder or `conversations.json` |
| `CHAT_HISTORY_CLAUDE_PATH` | — | Path to Claude export folder or `conversations.json` |
| `CHAT_HISTORY_GEMINI_PATH` | — | Path to the normalized Gemini JSON or its containing folder |
| `CHAT_HISTORY_OPENAI_ENABLED` | `false` | Enable semantic search |
| `OPENAI_API_KEY` | — | Required if semantic search is enabled |
| `OPENAI_ORGANIZATION` | — | Optional OpenAI org |
| `OPENAI_EMBEDDING_MODEL` | `text-embedding-3-small` | Embedding model for semantic search |
| `CHAT_HISTORY_SETTINGS_DB_PATH` | — | Override path for settings SQLite DB |

## Developer Setup

```bash
uv sync --locked
uv run --locked uvicorn chat_history.app:app --reload --port 8080
uv run --locked python -m unittest discover -s tests -v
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
- Conversation data stays local for ordinary browsing and text search. Optional semantic search sends text to OpenAI for embeddings. The local web UI loads some frontend assets from external CDNs.
- Back up `data/` and any provider export files you keep outside it. The hosted demo uses sample data and cannot read your local archive.
