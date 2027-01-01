#!/usr/bin/env sh

# Priority 1: FragsOS UI (labwc with the existing FragsOS configuration).
if [ -x /usr/local/bin/fragsos-ui ]; then
  /usr/local/bin/fragsos-ui
  frags_status=$?
else
  labwc
  frags_status=$?
fi

# Priority 2: only after the FragsOS UI returns an error, use a basic X session.
if [ "$frags_status" -ne 0 ]; then
  if command -v twm >/dev/null 2>&1; then
    exec twm
  elif command -v xterm >/dev/null 2>&1; then
    exec xterm
  fi
fi

# Return to tty1 if no graphical session remains.
