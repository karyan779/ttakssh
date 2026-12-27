# ttakssh Local Clone and Run Guide

`ttakssh` is a Linux VPS manager. Its installer can replace `/etc/ssh/sshd_config`, restart SSH, install services, and change networking/firewall settings. Test it on a disposable VPS or take a backup first; do not run it blindly on a production server.

## 1. Clone and safely check the repository

```bash
git clone https://github.com/karyan779/ttakssh.git ~/ttakssh-local
cd ~/ttakssh-local
bash -n install.sh
bash -n menu.sh
```

The syntax checks do not install anything or change the system.

## 2. Use the helper script

The repository includes `run-local.sh`. Its default mode only clones/updates the repository and runs syntax checks:

```bash
cd ~/ttakssh-local
chmod 755 run-local.sh
bash ./run-local.sh
```

To clone into a different directory:

```bash
TTAKSSH_WORKDIR=/tmp/ttakssh-test bash ./run-local.sh
```

## 3. Install on a test VPS

Back up SSH configuration first:

```bash
sudo cp -a /etc/ssh/sshd_config "/root/sshd_config.backup.$(date +%F-%H%M%S)"
```

Then run the explicit install mode:

```bash
cd ~/ttakssh-local
sudo bash ./run-local.sh --install
```

The helper asks you to type `INSTALL-TTAKSSH` before invoking `install.sh`. If you do not type that exact confirmation, no system changes are made.

## 4. Direct one-line clone/check

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/karyan779/ttakssh/main/run-local.sh)
```

This uses the safe check mode. It does not install the manager. For installation, clone the repository first and run the explicit `--install` mode so that the files and changes can be reviewed.

## 5. After installation

If installation completes successfully:

```bash
menu
```

Before connecting remotely, confirm that SSH is listening and that the service is healthy:

```bash
ss -lntp | grep ':22'
systemctl status ssh --no-pager 2>/dev/null || systemctl status sshd --no-pager
```

Keep an existing SSH session open while testing a new SSH configuration. If the installer reports an invalid SSH configuration, restore the backup and validate it with:

```bash
sudo cp /root/sshd_config.backup.YYYY-MM-DD-HHMMSS /etc/ssh/sshd_config
sudo sshd -t
```
