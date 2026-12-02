# Ethernet Interface Design Description (IDD)

This registry records the network endpoints used by libMusicForge and identifies the process that owns each listener.

## Port registry

| Port | Default endpoint | Owner | Transport | Role | Verification |
| ---: | --- | --- | --- | --- | --- |
| 6600 | `127.0.0.1:6600` | Music Player Daemon (MPD) | TCP, MPD text protocol | libMusicForge connects as a client to read playback status and the current track. | [MPD adapter tests](../tests/test_mpd.py) |

The caller can override the host, port, timeout, and optional password on
[MpdPlaybackSource](../src/musicforge/providers/mpd.py). It reads the MPD
greeting, optionally sends `password`, and queries `status` and `currentsong`.
The protocol connection is plain TCP, so use loopback or a trusted transport
when credentials are involved.

MusicBrainz and Last.fm adapters initiate outbound HTTPS requests. Their
service endpoints are owned by the providers. libMusicForge's Python library
does not bind a listening port. A standalone HTTP server remains planned,
with no port assigned. See the [architecture guide](architecture.md).
