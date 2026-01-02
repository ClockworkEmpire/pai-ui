# PAI UI

A web interface for browsing and viewing [Personal AI Infrastructure (PAI)](https://github.com/danielmiessler/Personal_AI_Infrastructure) artifacts including conversation history, skills, knowledge bases, and more.

PAI UI is designed to work with Daniel Miessler's Personal AI Infrastructure project, providing a visual explorer for the artifacts generated and managed by PAI.

## Prerequisites

- Ruby 4.0.0
- Bundler

## Setup

1. Install dependencies:

```bash
bundle install
```

2. Set up the PAI directory (optional):

By default, PAI UI looks for artifacts in `~/.claude`. To use a different directory, set the `PAI_DIR` environment variable:

```bash
export PAI_DIR=/path/to/your/pai/directory
```

## Running the Server

Start the development server:

```bash
bin/rails server
```

Or bind to all interfaces (useful for accessing from other devices):

```bash
bin/rails server -b 0.0.0.0
```

Then open http://localhost:3000 in your browser.

## Directory Structure

PAI UI looks for artifacts in your PAI directory (defaults to `~/.claude`):

```
~/.claude/              # or your PAI_DIR
├── history/            # Conversation history (.jsonl, .md files)
└── skills/             # Skill definitions (.md files)
```

Additional roots (knowledge, prompts, agents) are defined in routes but not yet configured in the backend.

## Features

- **File Explorer**: Browse PAI directories with a tree view and file listing
- **Markdown Rendering**: View `.md` files with syntax-highlighted code blocks
- **JSONL Viewer**: Paginated viewing of conversation history files
- **Dashboard**: Overview of all PAI roots with recent activity

## Configuration

Configuration is handled via environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `PAI_DIR` | `~/.claude` | Root directory for PAI artifacts |

## Deployment

PAI UI can be deployed using [Kamal](https://kamal-deploy.org/):

```bash
bin/kamal setup
bin/kamal deploy
```

See `config/deploy.yml` for deployment configuration.

## Tech Stack

- Rails 8.1
- Tailwind CSS
- Hotwire (Turbo + Stimulus)
- Propshaft (asset pipeline)
