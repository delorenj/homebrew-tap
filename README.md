# DeLorenzo Homebrew Tap

Homebrew formulas and casks for DeLorenzo software.

```sh
brew tap delorenj/tap
```

| Formula | Install |
| --- | --- |
| Vinyl macOS thin client (formula) | `brew install delorenj/tap/vinyl-client` |
| Vinyl macOS server, a Mac that runs its own dictation server (formula) | `brew install delorenj/tap/vinyl-server` |
| HeyMa menu-bar app (cask) | `brew install --cask delorenj/tap/heyma` |
| Earshot listener: plays an assistant's voice notes on this Mac (formula) | `brew install delorenj/tap/earshot-listener` |
| Voxxy CLI: speak with a Voxxy text-to-speech server (formula) | `brew install delorenj/tap/voxxy` |

Vinyl is a local microphone and text-injection client for a paired Vinyl
recognition server. Configure its server and pairing token before starting it:

```sh
mkdir -p ~/.config/vinyl
scp vinyl-server:~/.config/vinyl/server.token ~/.config/vinyl/token
vinyl setup --server vinyl-server:7733
brew services start vinyl-client
```

### Mac as its own server

`vinyl-server` lets a Mac decode its own dictation, so audio never leaves it. It
installs only a `vinyl-server` command and a `sh.delo.vinyl.server` service that
binds `127.0.0.1:7733`. Run setup once (it downloads and verifies both models,
mints `~/.config/vinyl/server.token` and pairs this Mac's client to the local
server), then start the service. Setup already pairs the client formula:

```sh
brew install delorenj/tap/vinyl-server
vinyl-server setup
brew services start vinyl-server

brew install delorenj/tap/vinyl-client
brew services start vinyl-client
```

`vinyl-server setup` already pairs the client. `vinyl setup --server 127.0.0.1:7733`
(client formula) is only needed to re-pair a client that was pointed at another
server, and is harmless to rerun. The service uses the default model directory
`~/audio/models`; to keep models elsewhere, symlink that path.

Upgrades keep the token and the models. `vinyl-server doctor` checks the install;
the service logs to `$(brew --prefix)/var/log/vinyl-server.log`.

HeyMa is the native menu-bar and settings app for that client. The cask installs
`HeyMa.app` into `/Applications`; it needs a configured client (Brew or the
direct installer) and does not install one itself:

```sh
brew install --cask delorenj/tap/heyma
```

Use the full `delorenj/tap/...` names: current Homebrew only loads a
non-official tap's packages once trusted, and installing by full name trusts
them (or run `brew trust --tap delorenj/tap` once).

The app is signed with a Developer ID (team YJ7W7Z36FP), hardened runtime,
notarized and stapled, so Gatekeeper accepts it with the download quarantine
left in place. Its releases are the `heyma-v<ver>` tags of
`delorenj/vinyl-client-releases`.

### Earshot listener

`earshot-listener` plays an assistant's voice notes out loud on this Mac. Join with the single-use link the
assistant's operator sent you, then start the service (label `io.automaticai.earshot.listener`):

```sh
brew install delorenj/tap/earshot-listener
earshot-listener join 'https://HOST/device#CODE'
brew services start earshot-listener
```

The read-only channel key lives in the login Keychain, never in a file. Notes older than 30 minutes are skipped.
Leave with `brew services stop earshot-listener && earshot-listener disconnect --local-only`.

### Voxxy CLI

`voxxy` speaks text in a Voxxy server's voices. Join with the single-use link the server's operator sent you:

```sh
brew install delorenj/tap/voxxy
voxxy join 'https://HOST/join#CODE'
voxxy speak "hello"
```

The key lives in the login Keychain (item `voxxy`); `~/.config/voxxy/config.toml` holds only a reference to it.
Release archives: `delorenj/voxxy-cli-releases`.
