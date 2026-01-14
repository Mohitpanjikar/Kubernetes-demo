set -e

NAME="kubernetes-demo-api"
USERNAME="mohitpanjikar"
IMAGE="${USERNAME}/${NAME}:latest"

echo "Building Docker Image..."
docker build -t "${IMAGE}" .

echo "Pushing Docker Image to Docker Hub..."
docker push "${IMAGE}"

echo "Applying Kubernetes Manifests..."
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

echo "Getting pods status..."
kubectl get pods

echo "Getting services status..."
kubectl get services

echo "Fetching the main service details..."
kubectl get service "${NAME}"