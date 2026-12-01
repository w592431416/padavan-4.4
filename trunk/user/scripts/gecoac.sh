#!/bin/sh
# gecoac (jike soft AC) control script

GECOOS_BIN="/etc_ro/gecoac_mipsle_V2.2"
GECOOS_DB="/etc/storage/bbn"
GECOOS_NAME="gecoac_mipsle_V2.2"

# NOTE: this firmware's busybox has CONFIG_PKILL disabled, so pkill does not
# exist. Use killall/pidof (both enabled) instead.

func_running(){
	[ -n "$(pidof $GECOOS_NAME 2>/dev/null)" ]
}

func_stop(){
	killall -q "$GECOOS_NAME" 2>/dev/null
	i=0
	while func_running && [ $i -lt 5 ]; do
		sleep 1
		i=$((i + 1))
	done
	if func_running; then
		killall -q -9 "$GECOOS_NAME" 2>/dev/null
	fi
}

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
	func_stop
	"$GECOOS_BIN" -p 60650 -f /tmp/ -dbpath "$GECOOS_DB" -token 1 -lang zh \
		>/tmp/ac_linux_arm.log 2>&1 &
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
status)
	if func_running; then
		echo "gecoac: running"
	else
		echo "gecoac: stopped"
	fi
	;;
*)
	echo "Usage: $0 { start | stop | restart | status }"
	exit 1
	;;
esac
