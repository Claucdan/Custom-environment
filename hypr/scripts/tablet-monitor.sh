#!/usr/bin/env bash
set -euo pipefail

# Run inside Hyprland. ADB's -d selects a USB device, excluding Wi-Fi devices.
for tool in adb hyprctl wayvnc flock rg timeout; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Не найдена команда %s. Примените конфигурацию NixOS.\n' "$tool" >&2
        exit 1
    fi
done
: "${HYPRLAND_INSTANCE_SIGNATURE:?Запустите скрипт из терминала внутри Hyprland}"
: "${XDG_RUNTIME_DIR:?Не задан XDG_RUNTIME_DIR}"

exec 9>"$XDG_RUNTIME_DIR/tablet-monitor.lock"
if ! flock -n 9; then
    printf 'Экран планшета уже запущен.\n' >&2
    exit 1
fi

# Use IPv4 explicitly: localhost's IPv6 address may hang before ADB starts.
# Never let ADB inherit our lock descriptor, including during server startup.
adb_usb() {
    timeout 10 adb -H 127.0.0.1 -d "$@" 9>&-
}

monitor_created=false
reverse_created=false
server_pid=''
adb_server_pid=''
cleanup() {
    trap - EXIT INT TERM
    if [[ -n "$server_pid" ]]; then
        kill "$server_pid" 2>/dev/null || true
        wait "$server_pid" 2>/dev/null || true
    fi
    if $reverse_created; then
        adb_usb reverse --remove tcp:5901 >/dev/null 2>&1 || true
    fi
    if $monitor_created; then
        hyprctl output remove TAB-S10 >/dev/null 2>&1 || true
    fi
    if [[ -n "$adb_server_pid" ]]; then
        kill "$adb_server_pid" 2>/dev/null || true
        wait "$adb_server_pid" 2>/dev/null || true
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf 'Проверяю сервер ADB…\n'
if ! adb_usb start-server >/dev/null 2>&1; then
    printf 'Запускаю локальный сервер ADB…\n'
    # -H treats the server as remote and cannot auto-start it. Start directly;
    # the listener requires tcp:PORT, not tcp:HOST:PORT, in android-tools 35.
    adb -L tcp:5037 server nodaemon 9>&- \
        >"$XDG_RUNTIME_DIR/tablet-adb.log" 2>&1 &
    adb_server_pid=$!
    adb_ready=false
    for attempt in 1 2 3 4 5; do
        if adb_usb start-server >/dev/null 2>&1; then
            adb_ready=true
            break
        fi
        if ! kill -0 "$adb_server_pid" 2>/dev/null; then
            break
        fi
        sleep 0.2
    done
    if ! $adb_ready; then
        printf 'Не удалось запустить ADB. Журнал: %s/tablet-adb.log\n' "$XDG_RUNTIME_DIR" >&2
        exit 1
    fi
fi

printf 'Проверяю планшет по USB…\n'
if ! adb_usb get-state; then
    printf 'Планшет недоступен или ADB не ответил за 10 секунд. Проверьте USB-кабель и разрешение отладки на планшете.\n' >&2
    exit 1
fi
if hyprctl monitors all -j | rg -q '"name"\s*:\s*"TAB-S10"'; then
    printf 'Монитор TAB-S10 уже существует. Удалите его перед запуском скрипта.\n' >&2
    exit 1
fi

# Do not replace another application's existing USB port mapping.
printf 'Настраиваю передачу по USB и создаю экран TAB-S10…\n'
adb_usb reverse --no-rebind tcp:5901 tcp:5901
reverse_created=true
hyprctl output create headless TAB-S10
monitor_created=true

printf 'На планшете откройте VNC-клиент: адрес 127.0.0.1, порт 5901.\n'
printf 'Чтобы отключить экран планшета, нажмите Ctrl+C в этом терминале.\n'
# Ignore unrelated WayVNC configuration; listen only on the PC loopback.
# Keep the tablet resolution fixed and use a separate control socket.
wayvnc -C /dev/null -R -r -f 60 -o TAB-S10 \
    -S "$XDG_RUNTIME_DIR/wayvnc-tablet.sock" 127.0.0.1:5901 9>&- &
server_pid=$!
wait "$server_pid"
