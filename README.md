# libsqlite3-mod-lembed

Debian packaging fork of
[asg017/sqlite-lembed](https://github.com/asg017/sqlite-lembed) — a SQLite
loadable extension that runs llama.cpp/GGUF embedding models directly
from SQL.

This fork pins the upstream code at the `v0.0.1-alpha.8` release tag and
adds a `debian/` directory plus a `build.sh` wrapper to produce a
`.deb`. The C source under `sqlite-lembed.c` and the bundled `vendor/`
tree are unchanged from upstream — see [`README.upstream.md`](README.upstream.md)
for the original project documentation.

Naming follows the Debian convention used by `libsqlite3-mod-spatialite`,
`libsqlite3-mod-virtualpg` and `libsqlite3-mod-rasterlite2`.

The package installs the extension at:

```
/usr/lib/<DEB_HOST_MULTIARCH>/lembed0.so
```

On Pop!_OS / Ubuntu 22.04 amd64 this is `/usr/lib/x86_64-linux-gnu/lembed0.so`.

## Pinned upstream version

`v0.0.1-alpha.8` (MIT). The `debian` branch of this fork is based on
that tag. Note: upstream is in alpha; expect API churn.

## Build from source

```bash
git clone --recurse-submodules https://github.com/avdmerwe/libsqlite3-mod-lembed.git
cd libsqlite3-mod-lembed
./build.sh
```

The build script:

1. Initialises the bundled `vendor/llama.cpp` git submodule (~90 MB
   checkout plus the `kompute` sub-submodule), if you didn't pass
   `--recurse-submodules` to `git clone`.
2. Runs `scripts/vendor.sh` to download the SQLite amalgamation into
   `vendor/sqlite/` (~3 MB from sqlite.org).
3. Runs `dpkg-buildpackage -us -uc -b`.

The first build takes a few minutes (compiling llama.cpp's ggml + llama
static libraries via cmake). The resulting `.deb` lands one level up:

```
../libsqlite3-mod-lembed_0.0.1~alpha.8.2_amd64.deb
```

llama.cpp is statically linked into `lembed0.so`; nothing besides
`libsqlite3-0`, `libstdc++6` and `libgomp1` (already present on Pop!_OS
22.04 / Ubuntu jammy) is needed at runtime.

## Install

Pre-built `.deb` files for `amd64` are attached to each
[GitHub release](https://github.com/avdmerwe/libsqlite3-mod-lembed/releases):

```bash
sudo dpkg -i libsqlite3-mod-lembed_0.0.1~alpha.8.2_amd64.deb
```

If you previously installed the older `sqlite3-lembed` package, this one
will cleanly upgrade it (`Conflicts/Replaces/Provides: sqlite3-lembed`).

## Smoke test

```bash
sqlite3 :memory: <<'EOF'
.load /usr/lib/x86_64-linux-gnu/lembed0
SELECT lembed_version();
EOF
```

Expected output: a version string such as `v0.0.1-alpha.8`.

A more interesting probe (requires you to have a GGUF embedding model
on disk, e.g. `all-MiniLM-L6-v2.e4ce9877.q8_0.gguf`):

```sql
.load /usr/lib/x86_64-linux-gnu/lembed0
INSERT INTO temp.lembed_models(name, model)
  SELECT 'minilm', lembed_model_from_file('/path/to/all-MiniLM-L6-v2.gguf');
SELECT vec_length(lembed('minilm', 'Hello, world')) AS dim;
```

## Uninstall

```bash
sudo dpkg -r libsqlite3-mod-lembed
```

## License

Upstream `sqlite-lembed` and `vendor/llama.cpp` are MIT-licensed. The
Debian packaging in `debian/` is also MIT — see
[`debian/copyright`](debian/copyright) for the full licence text and
attribution.
