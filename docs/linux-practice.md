# Diagnose a local Nginx outage

Nginx answers HTTP on the loopback address 127.0.0.1, TCP port 18080. This numerical address lets us test the service independently of DNS. DNS translates names into addresses. A private IP addresses a host within a private network, a public IP can be routed on the internet, and loopback refers to the current host.

## First-time setup in Ubuntu

Run from the repository root in Bash. Ubuntu 26.04.1 LTS supplied Nginx 1.28.3-2ubuntu1.14. The user service requires a running systemd user manager.

~~~bash
repo=$PWD
labdir="$HOME/.local/share/portfolio-nginx"
mkdir -p "$labdir" ~/.config/systemd/user
cd "$labdir"
apt-get download nginx
dpkg-deb -x ./nginx_*.deb .
install -m644 "$repo/lab/nginx/nginx.conf" nginx.conf
install -m644 "$repo/lab/nginx/portfolio-nginx.service" ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user start portfolio-nginx
~~~

The variables remember two directories. mkdir creates them and cd enters the workspace for the binary. apt-get downloads the Ubuntu package and dpkg-deb extracts it locally. The two install commands copy configuration files with owner-write and public-read permissions. The first file selects the listener, response and local temporary paths. The second tells systemd how to check the configuration and keep track of the foreground process. daemon-reload reads the unit and start launches the service. It can be started again after a WSL shutdown.

## Exercise

~~~bash
systemctl --user start portfolio-nginx
curl -i http://127.0.0.1:18080/
systemctl --user stop portfolio-nginx
systemctl --user is-active portfolio-nginx
ss -ltn 'sport = :18080'
curl --max-time 2 http://127.0.0.1:18080/
echo $?
systemctl --user start portfolio-nginx
curl -i http://127.0.0.1:18080/
journalctl --user -u portfolio-nginx -n 10 --no-pager
~~~

curl -i prints the response headers and body. stop closes the listener. is-active checks the service manager's state. ss lists listening TCP sockets by port. The bounded curl request attempts the connection for at most two seconds. echo prints the previous exit code, so run it immediately after curl. Start the service and check HTTP again. journalctl shows the latest ten log entries for this unit.

## Other Linux checks practiced

| Command | What to look for |
|---|---|
| ls -la | Hidden files, owners and access permissions |
| chmod 600 FILE | Give only the owner read and write permission on a practice file |
| chown "$(id -u):$(id -g)" FILE | Set that practice file's owner and group to your current IDs |
| ps aux and top -b -n1 | Inspect running processes and take one snapshot of CPU and memory use |
| df -h / and free -m | Inspect filesystem capacity and available memory |
| ip -brief addr | Identify network interfaces and their addresses |
| dig +short example.org A | Ask DNS for IPv4 addresses |
| ssh -V | Verify the secure remote login client. Connecting to EC2 belongs to the AWS lab |
