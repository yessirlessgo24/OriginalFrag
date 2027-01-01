# If tty1 is the login terminal, start X; keep exec out of the way so
# startx failures return cleanly to the root shell.
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
  startx
fi
