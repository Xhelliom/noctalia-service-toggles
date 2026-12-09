# Service Toggles

A bar button that opens a small panel listing the systemd units you care about
(GitHub Actions runners, Docker, libvirt, sshd…), each with its state and a
one-click **Start** / **Stop** button. Handy for services you only want running
some of the time.

## Plugin

| Field | Value |
| --- | --- |
| ID | `xhelliom/service-toggles` |
| Entries | Bar widget: `button`; panel: `list`; service: `actions` |

## Requirements

`systemctl` must be on `PATH`, which is the case on any systemd-based system.
Starting or stopping system units goes through polkit, so a polkit
authentication agent must be running (Noctalia ships one: `shell.polkit_agent`),
unless a wrapper command is set in the settings.

## Usage

Add the **Service Toggles** widget (`button`) to a bar and click it. The panel
lists every configured unit with a state dot (filled = running, cross = failed
or not found) and a **Start** or **Stop** button depending on its state.

The panel can also be toggled directly:

```sh
noctalia msg panel-toggle xhelliom/service-toggles:list
```

## Settings

| Setting | Type | Default | Description |
| --- | --- | --- | --- |
| `units` | `string_list` | `system:actions.runner.*`, `system:docker.service`, `system:libvirtd.service`, `system:sshd.service`, `system:tailscaled.service` | Units to list, one per entry, as `[system:\|user:]name`. No prefix means a system unit. Glob patterns (`*`, `?`, `[...]`) are expanded against installed service unit files, so `system:actions.runner.*` picks up every self-hosted GitHub Actions runner. Units that are not installed are hidden, so the defaults are safe on any system (a glob matching nothing, or a unit that does not exist, simply does not show up). |
| `system_wrapper` | `string` | `""` | Command prepended to `systemctl` for start/stop on system units, for example `sudo -n`. Leave empty to rely on polkit. State queries never use it. |

## Notes

The plugin only spawns `systemctl`: `list-unit-files` to expand globs, `show`
to read each unit's state when the panel opens, and `start` / `stop` when you
click a button (prefixed by `system_wrapper` for system units). Nothing is
written to disk and no network access is made. States are refreshed when the
panel opens and after each action, not continuously.

Stopping a socket-activated service such as `docker.service` leaves its socket
listening, so the next client restarts it. List `system:docker.socket` too and
stop both if you want it to stay down.
