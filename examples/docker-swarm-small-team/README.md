# Docker Swarm for Small Teams

Docker Swarm is still a clear way to teach container clustering: managers,
workers, services, replicas, published ports, overlay networks, and stack
deployment.

This guide assumes a small Debian/Ubuntu-style lab.

## Install Docker

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg

curl -fsSL https://download.docker.com/linux/debian/gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker.gpg] https://download.docker.com/linux/debian trixie stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

## Initialize the manager

```bash
docker swarm init --advertise-addr 192.0.2.51
docker swarm join-token worker
docker swarm join-token manager
```

## Join a worker

Run the worker token command on each worker:

```bash
docker swarm join --token SWMTKN-... 192.0.2.51:2377
```

Validate from a manager:

```bash
docker node ls
```

## Deploy a small service

```bash
docker service create \
  --name hello \
  --replicas 3 \
  --publish 8080:80 \
  nginx:alpine
```

```bash
docker service ls
docker service ps hello
curl -I http://192.0.2.51:8080/
```

## Stack example

See [stack.yml](stack.yml).

```bash
docker stack deploy -c stack.yml demo
docker stack services demo
docker stack ps demo
```

## Operational notes

- Managers need stable addresses.
- Swarm control ports must be reachable between nodes.
- Persistent volumes need a plan before real workloads.
- Secrets belong in Docker secrets, environment files outside Git, or a secret
  manager.
- Published ports should be intentional and documented.
