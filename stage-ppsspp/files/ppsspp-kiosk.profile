if [ -f "$HOME/.profile" ]; then
	. "$HOME/.profile"
fi

if [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
	exec /usr/local/bin/ppsspp-display-session
fi
