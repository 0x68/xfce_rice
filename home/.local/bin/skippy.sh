#!/bin/bash
# expose: start the skippy-xd daemon if needed, then toggle the overview
SK="$HOME/.local/bin/skippy-xd"
FIFO="/tmp/skippy-xd-fifo${DISPLAY:-:0}"; [[ $FIFO == *.* ]] || FIFO="$FIFO.0"
if ! pgrep -u "$USER" -f "skippy-xd --start-daemon" >/dev/null; then
  setsid "$SK" --start-daemon >/dev/null 2>&1 &
  for _ in $(seq 50); do [ -p "$FIFO" ] && break; sleep 0.1; done
fi
exec "$SK" --toggle --expose
