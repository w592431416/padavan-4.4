#!/bin/sh
# gecoac (jike soft AC) control script

GECOOS_BIN="/etc_ro/gecoac_mipsle_V2.2"
GECOOS_DB="/etc/storage/bbn"

func_start(){
	[ -x "$GECOOS_BIN" ] || return 1
	if [ "$(nvram get gecoac_enable)" = "0" ]; then
		return 0
	fi
	# secondary IP for AC discovery
	if ! ifconfig br0:0 2>/dev/null | grep -q "6.7.8.9"; then
		ifconfig br0:0 6.7.8.9 netmask 255.255.255.0 up
	fi
	[ -d "$GECOOS_DB" ] || mkdir -p "$GECOOS_DB"
	pkill -f gecoac_mipsle 2>/dev/null
	"$GECOOS_BIN" -p 60650 -f /tmp/ -dbpath "$GECOOS_DB" -token 1 -lang zh \
		>/tmp/ac_linux_arm.log 2>&1 &
}

func_stop(){
	pkill -f gecoac_mipsle 2>/dev/null
}

case "$1" in
start)
	func_start
	;;
stop)
	func_stop
	;;
restart)
	func_stop
	sleep 1
	func_start
	;;
*)
	echo "Usage: $0 { start | stop | restart }"
	exit 1
	;;
esac
