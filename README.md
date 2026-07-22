# codex-resume-any

一个很小的 Codex CLI 辅助工具：直接读取本地 Codex 会话索引，用 `fzf` 展示所有历史会话，然后执行 `codex resume <session_id>`。

它主要解决一个实际问题：当你用 cc-switch 或其他方式切换不同 provider 时，Codex 自带的 `codex resume --all` 可能仍然只显示当前 provider 相关的历史。`codex-resume-any` 不依赖 Codex 自带的 resume picker，而是直接查询 `~/.codex/state_5.sqlite` 里的 `threads` 表，所以可以跨 provider 找回历史会话。

## 功能

- 跨 provider 浏览 Codex 本地历史会话。
- 支持按 provider 过滤。
- 支持按工作目录 `cwd` 精确过滤。
- 默认只显示未归档会话，也可以用 `--all` 显示归档会话。
- 选中后自动运行 `codex resume <session_id>`。
- 可用 `--print` 只输出 session id，方便和其他脚本组合。
- 兼容旧 provider 历史：若历史 provider 已不在当前配置中，会自动改用当前 provider 继续会话，并在同目录保留原 JSONL 的备份。

## 依赖

需要本机已经安装：

- `codex`
- `sqlite3`
- `fzf`
- `bash`

恢复历史 provider 已失效的会话时，额外需要 `jq`（用于更新会话元数据）。

Ubuntu / Debian / WSL 中可安装常见依赖：

```bash
sudo apt-get update
sudo apt-get install -y sqlite3 fzf
```

Codex CLI 请按 OpenAI / Codex 官方方式安装。

## 安装

克隆仓库后执行：

```bash
./install.sh
```

默认会安装到：

```bash
~/.local/bin/codex-resume-any
```

请确保 `~/.local/bin` 在你的 `PATH` 中：

```bash
export PATH="$HOME/.local/bin:$PATH"
```

如果使用 zsh，可以加入一个短别名：

```bash
alias cra="codex-resume-any"
```

## 使用

列出最近 300 条未归档会话，选中后 resume：

```bash
codex-resume-any
```

显示所有会话，包括已归档：

```bash
codex-resume-any --all
```

按 provider 过滤：

```bash
codex-resume-any --provider your_provider_name
```

按工作目录过滤：

```bash
codex-resume-any --cwd /path/to/project
```

提高显示数量：

```bash
codex-resume-any --limit 1000
```

只输出选中的 session id，不启动 Codex：

```bash
codex-resume-any --print
```

## 配置

默认读取：

```bash
~/.codex/state_5.sqlite
```

如果你的 Codex home 不在默认位置，可以设置：

```bash
export CODEX_HOME=/path/to/.codex
```

默认显示 300 条，可以设置：

```bash
export CODEX_RESUME_ANY_LIMIT=1000
```

## 它为什么有效

Codex 本地会话索引通常存放在 `CODEX_HOME/state_5.sqlite`。其中 `threads` 表记录了会话 id、provider、更新时间、cwd、标题、rollout 文件路径等信息。

`codex-resume-any` 做的事情很直接：

1. 查询 `threads` 表。
2. 用 `fzf` 让用户选择会话。
3. 提取选中的 `session_id`。
4. 执行 `codex resume <session_id>`。

因此它绕过了 Codex 自带 resume picker 可能存在的 provider 过滤限制。

## 隐私说明

这个工具只读取本机 Codex 的 SQLite 索引，不上传任何数据。它不会读取 API key，也不会读取完整会话内容。`fzf` 界面里会显示会话标题、provider、更新时间和 cwd，这些信息都来自你本机的 Codex 索引。

开源仓库中不应该包含你的 `.codex` 目录、SQLite 数据库、API key、真实会话文件或个人路径。

## 限制

- 依赖 Codex 当前使用的本地数据库结构。如果未来 Codex 改变 `state_5.sqlite` schema，脚本可能需要更新。
- 它只能恢复本地已经存在且被 Codex 索引过的会话。
- 如果某个会话的 JSONL 文件已经被删除，即使索引里还有记录，Codex resume 也可能失败。
- 当旧会话的 provider 已不在当前配置中，工具会将该会话的 provider 元数据永久切换为当前 provider；原 JSONL 会以 `.provider-<旧provider>-backup.jsonl` 保留在同目录。后续新消息会正常写入原会话文件。

## 许可证

MIT License。
