#!/data/data/com.termux/files/usr/bin/sh
# Sets up the Wi-Fi OBD bridge in Termux (run once, with internet):
#   curl -sL https://hk-cpu.github.io/charger-cluster/setup/termux-bridge.sh | sh
# Optional: pass a different adapter address, e.g.  ... | sh -s 192.168.0.10:35000
set -e
ADDR="${1:-192.168.0.10:35000}"
echo "== Installing Python (a few minutes)..."
yes | pkg update -y >/dev/null 2>&1 || true
pkg install -y python >/dev/null
echo "== Installing websockify (the bridge)..."
pip install --quiet --disable-pip-version-check websockify
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/start-bridge" <<EOS
#!/data/data/com.termux/files/usr/bin/sh
# Bridge: dashboard (ws://127.0.0.1:35001) <-> Wi-Fi OBD adapter ($ADDR). Restarts itself if it stops.
termux-wake-lock
pgrep -f "websockify 35001" >/dev/null && exit 0
while true; do websockify 35001 $ADDR >/dev/null 2>&1; sleep 3; done
EOS
chmod +x "$HOME/.termux/boot/start-bridge"
nohup "$HOME/.termux/boot/start-bridge" >/dev/null 2>&1 &
sleep 2
if pgrep -f "websockify 35001" >/dev/null; then
  echo "== DONE: bridge is running and will start by itself when the phone starts."
else
  echo "== PROBLEM: the bridge did not start. Take a screenshot of this screen."
fi
