#!/bin/bash

# Script pour créer un kubeconfig pour un étudiant spécifique

set -e

STUDENT_ID=$1
CLUSTER_NAME="k8s-lab"
OUTPUT_DIR="./student-kubeconfigs"

if [ -z "$STUDENT_ID" ]; then
    echo "Usage: $0 <student-id>"
    exit 1
fi

mkdir -p $OUTPUT_DIR

# Récupérer les informations du cluster
CLUSTER_SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
CLUSTER_CA=$(kubectl config view --raw --minify --flatten -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')

# Créer un token pour l'étudiant (dev namespace)
TOKEN=$(kubectl create token $STUDENT_ID -n dev --duration=720h)

# Créer le kubeconfig
cat > $OUTPUT_DIR/$STUDENT_ID-kubeconfig.yaml <<EOF
apiVersion: v1
kind: Config
clusters:
- cluster:
    certificate-authority-data: $CLUSTER_CA
    server: $CLUSTER_SERVER
  name: $CLUSTER_NAME
contexts:
- context:
    cluster: $CLUSTER_NAME
    namespace: dev
    user: $STUDENT_ID
  name: ${STUDENT_ID}-dev
- context:
    cluster: $CLUSTER_NAME
    namespace: staging
    user: $STUDENT_ID
  name: ${STUDENT_ID}-staging
- context:
    cluster: $CLUSTER_NAME
    namespace: prod
    user: $STUDENT_ID
  name: ${STUDENT_ID}-prod
current-context: ${STUDENT_ID}-dev
users:
- name: $STUDENT_ID
  user:
    token: $TOKEN
EOF

# Encoder en base64 pour les secrets GitHub
cat $OUTPUT_DIR/$STUDENT_ID-kubeconfig.yaml | base64 -w 0 > $OUTPUT_DIR/$STUDENT_ID-kubeconfig-base64.txt

echo "✅ Kubeconfig created for $STUDENT_ID"
echo "   File: $OUTPUT_DIR/$STUDENT_ID-kubeconfig.yaml"
echo "   Base64: $OUTPUT_DIR/$STUDENT_ID-kubeconfig-base64.txt"
echo ""
echo "GitHub Secrets to create:"
echo "  KUBE_CONFIG_DEV=$(head -c 50 $OUTPUT_DIR/$STUDENT_ID-kubeconfig-base64.txt)..."
