# homebrew-tap

Homebrew tap for [bloody-redis](https://github.com/CodeSankarX/bloody-redis), a Redis 7.0.0 server rewritten in [Blood](https://blood-lang.org). All 240 top-level commands, same RDB/AOF files as Redis, faster single-threaded, less memory.

## Install

```bash
brew install CodeSankarX/tap/bloody-redis
bloody-redis --port 6400
```

The binary is also linked as `bredis`.

Supported: macOS arm64, Linux x86_64 and arm64. Intel Macs are not supported because the Blood compiler has no Intel-macOS build.

The formula builds from source with a pinned Blood compiler (downloaded as a resource, since Blood is not in Homebrew) and links OpenSSL 3 for TLS. The first build clones bloody-redis's pinned lua dependency from GitHub, so it needs network access.

## Licence

MIT, same as bloody-redis.
