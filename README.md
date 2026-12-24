<div align="center">

<img src="assets/logo.png" width="340" alt="Tarot MCP: a tarot card with a red gem in the shape of a drop of blood">

# Tarot MCP in Blood

**A Model Context Protocol server that deals tarot cards: names, URIs, and the artwork to go with them.**

Seventy-eight Rider–Waite–Smith cards, upright and reversed, over stdio or HTTP.<br>
One 0.8 MB program. No runtime, no dependencies.

<br>

<img src="assets/images/major_arcana_fool.png" width="104" alt="The Fool">
<img src="assets/images/major_arcana_priestess.png" width="104" alt="The High Priestess">
<img src="assets/images/major_arcana_tower.png" width="104" alt="The Tower">
<img src="assets/images/major_arcana_star.png" width="104" alt="The Star">
<img src="assets/images/major_arcana_world.png" width="104" alt="The World">

</div>

---

## What it does

| Tool | What it gives you |
| --- | --- |
| **`draw_cards`** | Cards from a freshly shuffled deck. Each falls reversed at even odds. |
| **`get_full_deck`** | All 78 cards with names and URIs, for looking one up by name. |
| **`fetch_images`** | The PNG artwork for up to 10 card URIs. |

The server keeps no state and holds no opinions: it deals cards and hands over pictures. Every meaning belongs to whoever is reading.

```jsonc
// draw_cards({ "count": 3 })
[
  { "name": "The Tower (reversed)", "uri": "tarot://card/major/16/reversed", "reversed": true },
  { "name": "Three of Cups",        "uri": "tarot://card/minor/cups/3",      "reversed": false },
  { "name": "Ace of Wands",         "uri": "tarot://card/minor/wands/ace",   "reversed": false }
]
```

It is a drop-in replacement for [Tarot-Mcp-Typescript](https://github.com/Traves-Theberge/Tarot-Mcp-Typescript), rewritten in Blood: the same tools, texts, errors and HTTP behaviour, checked reply by reply.

| | Blood | Node |
| --- | --- | --- |
| Start, answer one message, exit | **5 ms** | 297 ms |
| Memory of the running container | **2 MB** | 92 MB |
| Peak memory, 200 requests for 10 pictures each | **5 MB** | 233 MB |
| Image, compressed | **28.7 MB**, 28 MB of it pictures | 90.3 MB |

<sub>Measured on one computer, in WSL and Docker.</sub>

---

## Quick start

You need **Blood 0.0.21** on Linux, or in WSL on Windows. On Windows, clone onto the Linux disk: Blood does not work on `/mnt/c`.

```bash
git clone https://github.com/Traves-Theberge/Tarot-Mcp-Blood.git
cd Tarot-Mcp-Blood
blood build tarot.main -o out/tarot
```

The program finds `assets/images` beside itself or in any folder above it, so `out/tarot` can be started from anywhere. To install it elsewhere, copy `assets/images` along with it.

---

## Connect it

**Over stdio**, the client starts the program itself:

```json
{ "mcpServers": { "tarot": { "command": "/path/to/Tarot-Mcp-Blood/out/tarot" } } }
```

<details>
<summary><b>Windows client, server in WSL</b></summary>

```json
{ "mcpServers": { "tarot": { "command": "wsl.exe", "args": ["-d", "Ubuntu", "-e", "/path/to/Tarot-Mcp-Blood/out/tarot"] } } }
```

Put the name of your own distribution in place of `Ubuntu`; `wsl -l` lists them.

</details>

<details>
<summary><b>Docker on demand</b>, no service left running</summary>

```json
{ "mcpServers": { "tarot": { "command": "docker", "args": ["run", "-i", "--rm", "tarot-mcp-blood"] } } }
```

`-i` is required: the messages travel over the container's standard input.

</details>

<details>
<summary><b>Over HTTP</b>, as a service</summary>

```bash
MCP_TRANSPORT=http out/tarot
```

```json
{ "mcpServers": { "tarot": { "type": "http", "url": "http://127.0.0.1:8787/mcp" } } }
```

</details>

---

## Docker

The image contains only the program and the pictures, so the program has to be linked statically. That needs musl's libc: install `musl-dev`, or set `BLOOD_MUSL_SYSROOT` to a folder that has it.

```bash
blood build tarot.main --target x86_64-linux-musl -o out/tarot
docker compose up -d --build
curl http://127.0.0.1:8787/health
# {"status":"ok","transport":"http","endpoint":"/mcp"}
```

Compose publishes to `127.0.0.1` only, so nothing on the network can reach it. To use another port, set `TAROT_PORT` and add `MCP_ALLOWED_HOSTS` in `docker-compose.yml` to match.

## Configuration

| Variable | Default | Meaning |
| --- | --- | --- |
| `MCP_TRANSPORT` | `stdio` | `stdio` or `http` |
| `MCP_HTTP_HOST` | `127.0.0.1` | Address to listen on. The image sets `0.0.0.0` |
| `MCP_HTTP_PORT` | `8787` | Port to listen on |
| `MCP_HTTP_PATH` | `/mcp` | Path of the MCP endpoint |
| `MCP_ALLOWED_HOSTS` | loopback names with the port | `Host` headers to accept, separated by commas, as protection against DNS rebinding. Empty accepts all: only safe behind a trusted proxy |

`tarot --health` asks a running server with the same settings whether it is well, and exits with 0 if so.

---

## Tools

### `draw_cards`

| Parameter | Type | Default | Notes |
| --- | --- | --- | --- |
| `count` | integer, 1–78 | `1` | Anything else is refused |
| `reversals` | boolean | `true` | Whether cards can fall reversed |

Draw a whole spread in **one call**. Every call shuffles the full deck, so three calls can deal the same card twice.

### `get_full_deck`

No parameters. Returns all 78 cards, upright.

### `fetch_images`

| Parameter | Type | Notes |
| --- | --- | --- |
| `uris` | string[], 1–10 | URIs exactly as another tool returned them |

If one URI fails, the other pictures still come back, with the problem as text beside them and `isError` set.

### Card URIs

```
tarot://card/major/{0-21}             tarot://card/major/0
tarot://card/minor/{suit}/{value}     tarot://card/minor/cups/ace
                      …/reversed      tarot://card/major/16/reversed
```

Suits are `wands`, `pentacles`, `swords` and `cups`. Values are `ace`, `2` to `10`, `page`, `knight`, `queen` and `king`.

<table>
<tr>
<td align="center"><img src="assets/images/major_arcana_tower.png" width="150" alt="The Tower, upright"><br><sub><b>The Tower</b></sub></td>
<td align="center"><img src="assets/images/major_arcana_tower_reversed.png" width="150" alt="The Tower, reversed"><br><sub><b>The Tower (reversed)</b></sub></td>
</tr>
</table>

A reversed card is a card of its own, with its own name, URI and upside-down picture, so what appears on screen matches what the reading says.

---

## Development

```
src/
├── cards/        The deck, names, URIs and fair draws
├── mcp/          JSON, message checks, the protocol and the three tools
├── transport/    stdio, HTTP and the health check
├── config.blood  Settings from the environment
└── main.blood    Entry point
parity/           Compares a server with recordings of the TypeScript one
├── golden/       The recordings: 1,749 cases
└── src/
assets/images/    156 pictures: 78 cards, both ways up
```

```bash
blood check && blood test && blood lint
```

The comparison tool is a package of its own:

```bash
(cd parity && blood build parity.main -o ../out/tarot-parity)
out/tarot-parity check parity/golden stdio out/tarot    # also: http, config
out/tarot-parity stress out/tarot                       # crowds of slow and vanishing clients
```

<details>
<summary><b>Comparing on randomly damaged input</b></summary>

With a built copy of the TypeScript server, both can be sent the same damaged messages. `7` is a seed: any number gives other cases.

```bash
out/tarot-parity record /tmp/spoiled spoiled-http-7 node /path/to/Tarot-Mcp-Typescript/dist/index.js
out/tarot-parity check  /tmp/spoiled spoiled-http-7 out/tarot    # also: spoiled-stdio-7
```

</details>

<details>
<summary><b>Differences from the TypeScript server</b></summary>

- Cards are drawn with the system's cryptographic random source.
- HTTP has limits: 10 MB for a body (413), 900 connections at once (more wait), 16 waiting requests on a connection, and 64 MB of input and unsent replies in all (new bodies then get 503, pictures wait). A client that takes nothing of a reply for 30 seconds is disconnected.
- `MCP_HTTP_HOST` takes IP addresses and names from `/etc/hosts`. Other names are not looked up.
- A failure to start is reported in one line, without a stack trace.
- `tarot --health` is new.
- An invalid `count` made of lists nested about 3,000 deep may get the "Maximum call stack size exceeded" error slightly earlier.

</details>

> Blood is pre-alpha, and this project is pinned to 0.0.21. Rerun the comparison before moving to another version.

## License

[MIT](LICENSE)

<div align="center">
<br>
<sub>Artwork: Rider–Waite–Smith, 1909, drawn by Pamela Colman Smith. Public domain.</sub>
</div>
