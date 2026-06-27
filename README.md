# MLflow vs Kubeflow — An MLOps Comparison

> **Note:** This is an experimental hands-on study, not a complete article. Work in progress built on a local Kubernetes cluster.

---

## Context

Both MLflow and Kubeflow address the MLOps problem space, but from very different angles. MLflow is a lightweight experiment tracking server — you can have it running in minutes. Kubeflow is a full Kubernetes-native ML platform covering pipelines, notebooks, model serving, and more.

This study focuses on two concrete angles:

1. **Developer experience** — how quickly can you track a training run and inspect results?
2. **Resource footprint** — what does each tool actually cost your cluster at rest?

---

## Environment

| | |
|---|---|
| Machine | MacBook Air M4 — 16GB RAM |
| Cluster | Kind (Kubernetes in Docker) via Docker Desktop |
| Nodes | 1 control-plane + 2 workers |
| Kubernetes | v1.34.3 |
| MLflow | Installed via Helm (`community-charts/mlflow`) |
| Kubeflow | Installed via kustomize manifests |

---

## Repository Structure

```
.
├── kind/cluster.yaml              # 3-node Kind cluster config
├── mlflow/
│   ├── install/values.yaml        # Helm values for MLflow
│   └── experiment/                # experiment tracking examples
├── kubeflow/
│   ├── install/                   # kustomize manifests
│   └── pipeline/                  # pipeline definition examples
├── sample-model/
│   └── src/
│       ├── train.py               # iris classifier training script
│       └── requirements.txt
├── scripts/
│   └── resource-compare.sh        # kubectl top side-by-side
└── Makefile                       # one-liners for every step
```

---

## Setup

### 1. Helm

```bash
brew install helm    # macOS
helm version
```

### 2. Cluster

```bash
kind create cluster --config kind/cluster.yaml
kubectl get nodes
```

---

## MLflow

MLflow is a single tracking server. It stores experiment runs, parameters, metrics, and model artifacts. You point your training script at it with one environment variable and it handles the rest.

### Install

```bash
helm repo add community-charts https://community-charts.github.io/helm-charts
helm repo update

kubectl create namespace mlflow

helm install mlflow community-charts/mlflow \
  --namespace mlflow \
  --values mlflow/install/values.yaml

kubectl get pods -n mlflow --watch
```

### Access the UI

```bash
kubectl port-forward svc/mlflow -n mlflow 5000:5000
# open http://localhost:5000
```

### Run the sample training job

```bash
pip install -r sample-model/src/requirements.txt

MLFLOW_TRACKING_URI=http://localhost:5000 python sample-model/src/train.py
```

The script trains a Random Forest classifier on the Iris dataset and logs parameters, metrics, and the model artifact to MLflow. Refresh the UI and the run appears immediately.

---

## Kubeflow

> Work in progress — install steps and pipeline demo coming next.

Kubeflow is a full ML platform on Kubernetes. It requires cert-manager, Istio, and Dex before the platform itself can be installed. The install footprint alone is the first data point worth capturing.

---

## Resource Comparison

```bash
make compare-resources
# or: bash scripts/resource-compare.sh
```

> Results will be added here once both tools are running side by side.

---

## Cleanup

```bash
make clean
```
