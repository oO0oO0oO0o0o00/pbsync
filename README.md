# PasteBoard Sync

Commandline utility synchronizing paste board across Macs within intranet. Built with `Vapor` and async http client.

## Usage

 - Server: `pbsync daemon`
   - full: `pbsync daemon --port 8080`
 - Client: `pbsync sync`
   - full: `pbsync sync --server http://127.0.0.1:8080`
  
## How it Works

 - Server: broadcast changes to other clients long connections
 - Client: Poll local pasteboard, maintain long connections to listen to external changes
