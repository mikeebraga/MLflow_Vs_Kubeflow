.PHONY: cluster-up mlflow-install mlflow-ui mlflow-run kubeflow-install compare-resources clean

# --- Kind cluster ---
cluster-up:
	kind create cluster --config kind/cluster.yaml

# --- MLflow ---
mlflow-install:
	helm repo add community-charts https://community-charts.github.io/helm-charts
	helm repo update
	kubectl create namespace mlflow --dry-run=client -o yaml | kubectl apply -f -
	helm install mlflow community-charts/mlflow \
	  --namespace mlflow \
	  --values mlflow/install/values.yaml
	kubectl wait --for=condition=available deployment/mlflow -n mlflow --timeout=120s

mlflow-ui:
	kubectl port-forward svc/mlflow -n mlflow 5000:5000

mlflow-run:
	pip install -r sample-model/src/requirements.txt
	MLFLOW_TRACKING_URI=http://localhost:5000 python sample-model/src/train.py

# --- Kubeflow ---
kubeflow-install:
	kubectl apply -k kubeflow/install/

# --- Resource comparison ---
compare-resources:
	bash scripts/resource-compare.sh

# --- Cleanup ---
clean:
	helm uninstall mlflow -n mlflow || true
	kubectl delete namespace mlflow kubeflow || true
	kind delete cluster --name mlops-demo || true
