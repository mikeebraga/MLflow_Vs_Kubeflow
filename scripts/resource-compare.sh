#!/bin/bash
echo "============================================================"
echo "  MLOps Tooling Resource Comparison"
echo "============================================================"

echo ""
echo "--- MLflow pods ---"
kubectl get pods -n mlflow --no-headers 2>/dev/null | awk '{print $1, $3}' || echo "namespace not found"
MLFLOW_COUNT=$(kubectl get pods -n mlflow --no-headers 2>/dev/null | wc -l | tr -d ' ')
echo "Total pods: $MLFLOW_COUNT"

echo ""
echo "--- Kubeflow pods ---"
kubectl get pods -n kubeflow --no-headers 2>/dev/null | awk '{print $1, $3}' || echo "namespace not found"
KUBEFLOW_COUNT=$(kubectl get pods -n kubeflow --no-headers 2>/dev/null | wc -l | tr -d ' ')
echo "Total pods: $KUBEFLOW_COUNT"

echo ""
echo "--- Resource usage (kubectl top) ---"
echo ""
echo "[MLflow - namespace: mlflow]"
kubectl top pods -n mlflow --sort-by=memory 2>/dev/null || echo "metrics-server not available"

echo ""
echo "[Kubeflow - namespace: kubeflow]"
kubectl top pods -n kubeflow --sort-by=memory 2>/dev/null || echo "metrics-server not available"

echo ""
echo "============================================================"
echo "  Summary"
echo "============================================================"
echo "MLflow pods   : $MLFLOW_COUNT"
echo "Kubeflow pods : $KUBEFLOW_COUNT"
echo ""
echo "Note: MLflow is a single-server tracking tool."
echo "      Kubeflow is a full ML platform (pipelines, notebooks,"
echo "      model serving) — many more components, much heavier."
echo "============================================================"
