# RediGo

A small, Redis-compatible, asynchronous in-memory key-value store written in
Go. It speaks RESP2 on the wire, runs an epoll-based event loop on Linux, and
supports a practical subset of Redis commands including transactions, TTLs,
AOF persistence, and a few eviction policies.

RediGo is a learning project rather than a drop-in Redis replacement. It is
intentionally compact so the whole code path (accept, parse RESP, evaluate,
respond) can be read end to end.

## Features

- RESP2 protocol: array decode and integer/string/error/nil encode
- Asynchronous server built on Linux `epoll` via `syscall` (no third-party
  networking library)
- Command pipelining: many commands per connection read are evaluated in order
  and flushed as a single response
- Transactions: `MULTI`, `EXEC`, `DISCARD` with a per-client command queue
- Expiration: per-key TTLs plus a periodic active expiration sweep
- Eviction policies: `simple-first`, `allkeys-random`, and `allkeys-lru`
  (with an LFU-style eviction pool)
- AOF persistence and `BGREWRITEAOF`
- Graceful shutdown on SIGINT/SIGTERM that flushes state to the AOF file

## Supported commands

`PING`, `SET` (with `EX`), `GET`, `TTL`, `DEL`, `EXPIRE`, `INCR`,
`BGREWRITEAOF`, `INFO`, `CLIENT`, `LATENCY`, `LRU`, `SLEEP`, `MULTI`, `EXEC`,
`DISCARD`.

Unknown commands currently fall through to a `PING` response; this is a known
rough edge rather than a feature.

## Getting started

### Prerequisites

- Go 1.25 or newer (module declares `go 1.25.5`)
- Linux (the async server uses `epoll` via `syscall`)

### Run from source

```
go run .
```

The server listens on `0.0.0.0:7379` by default. Override with flags:

```
go run . -host 127.0.0.1 -port 6380
```

### Run inside Docker

The provided `Makefile` mounts the repo into a `golang:1.25` container and runs
the server:

```
make run
```

### Talk to it with `redis-cli` or `nc`

```
$ redis-cli -p 7379 PING
PONG

$ redis-cli -p 7379 SET foo bar
1

$ redis-cli -p 7379 GET foo
"bar"
```

Or drive it directly with raw RESP over `nc`:

```
$ (printf '*1\r\n$4\r\nPING\r\n*3\r\n$3\r\nSET\r\n$1\r\nk\r\n$1\r\nv\r\n*2\r\n$3\r\nGET\r\n$1\r\nk\r\n';) | nc localhost 7379
```

## Configuration

Configuration lives in `config/config.go` as plain package variables:

| Variable           | Default               | Purpose                                          |
| ------------------ | --------------------- | ------------------------------------------------ |
| `Host`             | `0.0.0.0`             | Listen address                                   |
| `Port`             | `7379`                | Listen port                                      |
| `KeysLimit`        | `100`                 | Max keys before eviction kicks in                |
| `EvictionRatio`    | `0.40`                | Fraction of keys considered for eviction         |
| `EvictionStrategy` | `allkeys-lru`         | One of simple-first, allkeys-random, allkeys-lru |
| `AOFFile`          | `./redigo-master.aof` | Append-only-file path                            |

`-host` and `-port` can be overridden on the command line; the rest are edited
in source.

## Benchmarking

The `storm/` directory contains small load generators. The included one fires
a burst of `SET` commands at a running RediGo instance:

```
go run storm/set/main.go
```

## Monitoring with Prometheus

RediGo is compatible enough with Redis that the Prometheus `redis_exporter`
will scrape it:

```
$ ./redis_exporter -redis.addr redis://localhost:7379
$ ./prometheus --web.enable-admin-api
```

## Project layout

```
.
|-- config/        package-level configuration variables
|-- core/          RESP codec, command evaluator, store, eviction, AOF
|-- server/        sync and async (epoll) TCP servers, signal handling
|-- storm/         load generators
|-- main.go        flag parsing and process bootstrap
|-- Makefile       docker-based run/bash targets
```

## License

RediGo is distributed under the MIT License. See `LICENSE`.
