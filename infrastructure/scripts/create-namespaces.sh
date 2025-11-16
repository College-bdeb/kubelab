#!/bin/bash

# Script pour créer les namespaces et RBAC pour chaque étudiant
# À exécuter après la configuration du cluster

set -e

KUBECONFIG=${KUBECONFIG:-~/.kube/config}
NUM_STUDENTS=${1:-10}

echo "=== Creating student namespaces and RBAC ===" 
echo "Number of students: $NUM_STUDENTS"
echo ""

for i in $(seq 1 $NUM_STUDENTS); do
    STUDENT_ID=$(printf "student-%02d" $i)
    echo "Creating resources for $STUDENT_ID..."
    
    # Note: Les namespaces dev/staging/prod sont partagés
    # On crée juste un ServiceAccount et RBAC pour chaque étudiant
    
    # ServiceAccount dans chaque namespace
    for ENV in dev staging prod; do
        kubectl create serviceaccount $STUDENT_ID -n $ENV --dry-run=client -o yaml | kubectl apply -f -
        
        # RoleBinding pour accès au namespace
        cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind:RoleBinding
metadata:
  name: $STUDENT_ID-binding
  namespace: $ENV
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: $([ "$ENV" == "dev" ] && echo "edit" || echo "view")
subjects:
- kind: ServiceAccount
  name: $STUDENT_ID
  namespace: $ENV
EOF
    done
    
    # Créer un kubeconfig pour l'étudiant
    ./create-student-kubeconfig.sh $STUDENT_ID
    
    echo "✅ $STUDENT_ID configured"
done

echo ""
echo "✅ All student resources created!"
echo "Kubeconfig files saved in: ./student-kubeconfigs/"
