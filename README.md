# noctalia-service-toggles

A [Noctalia](https://github.com/noctalia-dev/noctalia) plugin: a bar button that
opens a compact panel to start and stop the systemd units you pick (self-hosted
GitHub Actions runners, Docker, libvirt, sshd…). See
[`service-toggles/README.md`](service-toggles/README.md) for usage and settings.

## Install

Add this repository as a plugin source, then enable the plugin:

```sh
noctalia msg plugins source add xhelliom git https://github.com/Xhelliom/noctalia-service-toggles
noctalia msg plugins enable xhelliom/service-toggles
```

Then add the **Service Toggles** widget to a bar.

## License

MIT
