# Kubernetes Demo (Node.js + Docker + Kubernetes)

A minimal Express API that’s containerized with Docker and deployable to Kubernetes.

The app exposes a few endpoints (including health checks) and the Kubernetes manifests deploy **2 replicas** behind a **NodePort** service.

## What’s in this repo

- Node.js Express app: [index.js](index.js)
- Docker image build: [Dockerfile](Dockerfile)
- Local container dev: [docker-compose.yaml](docker-compose.yaml)
- Kubernetes manifests + deploy script: [k8s/deploy.sh](k8s/deploy.sh), [k8s/deployment.yaml](k8s/deployment.yaml), [k8s/service.yaml](k8s/service.yaml)

## Endpoints

- `GET /` → JSON response with message, service name, pod hostname, and timestamp
- `GET /healthz` → `200 ok`
- `GET /readyz` → `200 ready`

Default port is `3000` (or set `PORT`).

## Prerequisites

- Node.js 18+ (for `node --watch` used by `npm run dev`)
- Docker (for container builds)
- Kubernetes cluster + `kubectl` configured (for K8s deploy)
- Docker Hub account (only needed for the provided push-based deploy flow)

## Run locally (no Docker)

```sh
npm install
npm run dev
# or
npm start
```

Then visit:

- `http://localhost:3000/`
- `http://localhost:3000/healthz`
- `http://localhost:3000/readyz`

## Run with Docker

Build and run:

```sh
docker build -t kubernetes-demo-api:local .
docker run --rm -p 3000:3000 -e NODE_ENV=production kubernetes-demo-api:local
```

## Run with Docker Compose (dev)

This uses a bind mount + `npm run dev` inside the container.

```sh
docker compose up --build
```

App will be available at `http://localhost:3000/`.

## Deploy to Kubernetes

### Option A: Use the provided deploy script (build → push → apply)

The script in [k8s/deploy.sh](k8s/deploy.sh) builds and pushes a Docker Hub image, then applies the manifests.

1) Ensure you’re logged into Docker Hub:

```sh
docker login
```

2) Update the Docker Hub username if needed:

- In [k8s/deploy.sh](k8s/deploy.sh), set `USERNAME` to your Docker Hub username.
- In [k8s/deployment.yaml](k8s/deployment.yaml), ensure `spec.template.spec.containers[0].image` matches the image you push.

3) Deploy:

```sh
npm run deploy
# or
sh k8s/deploy.sh
```

### Option B: Apply manifests manually

```sh
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

### Accessing the service

This repo uses a **NodePort** service named `kubernetes-demo-api`.

```sh
kubectl get pods
kubectl get svc kubernetes-demo-api
```

Common ways to reach it:

- If you’re using Minikube:

```sh
minikube service kubernetes-demo-api
```

- Or port-forward from your machine:

```sh
kubectl port-forward svc/kubernetes-demo-api 3000:3000
```

Then open `http://localhost:3000/`.

## Notes

- The deployment runs **2 replicas** and exposes container port **3000**.
- Health endpoints are available at `/healthz` and `/readyz`.
