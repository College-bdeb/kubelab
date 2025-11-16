# Phase 2: Déploiement Manuel Kubernetes

**Durée estimée**: 60 minutes

## 🎯 Objectifs

Dans cette phase, vous allez:
- Déployer manuellement chaque composant de l'application sur Kubernetes
- Comprendre les Deployments, Services, ConfigMaps, Secrets
- Configurer les volumes persistants pour la base de données
- Mettre en place l'Ingress pour accéder à l'application
- Pratiquer le scaling des ReplicaSets

## 📚 Concepts Kubernetes Abordés

- **Namespace**: Isolation logique des ressources
- **Deployment**: Gestion des déploiements d'applications
- **ReplicaSet**: Maintien du nombre de réplicas
- **Service**: Exposition et découverte de services
- **ConfigMap**: Configuration externalisée
- **Secret**: Données sensibles
- **PersistentVolume**: Stockage persistant
- **StatefulSet**: Applications stateful (base de données)
- **Ingress**: Routage HTTP

## 🚀 Étapes

### Étape 1: Vérifier le Namespace (2 min)

```bash
# Vérifier que le namespace dev existe
kubectl get namespace dev

# Passer au contexte dev
kubectl config set-context --current --namespace=dev

# Vérifier le contexte actuel
kubectl config get-contexts
```

### Étape 2: Créer les ConfigMaps et Secrets (5 min)

Les ConfigMaps stockent la configuration, les Secrets les données sensibles.

```bash
# Naviguer vers les manifests
cd kubernetes/base

# Créer le ConfigMap
kubectl apply -f configmap.yaml -n dev

# Vérifier
kubectl get configmap -n dev
kubectl describe configmap app-config -n dev
```

Examinez le fichier `configmap.yaml`:
```yaml
data:
  NODE_ENV: "production"
  DB_HOST: "postgres"
  DB_PORT: "5432"
  # ...
```

💡 **Question**: Pourquoi utiliser un ConfigMap plutôt que des variables en dur?

```bash
# Créer les Secrets
kubectl apply -f secrets.yaml -n dev

# Vérifier (les valeurs sont masquées)
kubectl get secret app-secrets -n dev
kubectl describe secret app-secrets -n dev
```

⚠️ **Sécurité**: Les secrets ne sont pas chiffrés par défaut dans etcd. En production, utilisez des solutions comme Sealed Secrets ou External Secrets Operator.

### Étape 3: Déployer PostgreSQL avec StatefulSet (10 min)

PostgreSQL nécessite un stockage persistant.

```bash
# Créer le PersistentVolumeClaim
kubectl apply -f pv-pvc.yaml -n dev

# Vérifier
kubectl get pvc -n dev

# Déployer PostgreSQL
kubectl apply -f postgres-statefulset.yaml -n dev

# Observer la création du pod
kubectl get pods -n dev -w
# Appuyez sur Ctrl+C pour arrêter le watch
```

📊 **Observer**: Le StatefulSet crée les pods de manière ordonnée (postgres-0, postgres-1, etc.)

```bash
# Vérifier le StatefulSet
kubectl get statefulset -n dev
kubectl describe statefulset postgres -n dev

# Vérifier le volume
kubectl get pv

# Logs de PostgreSQL
POD_NAME=$(kubectl get pods -n dev -l app=postgres -o jsonpath='{.items[0].metadata.name}')
kubectl logs $POD_NAME -n dev

# Tester la connexion à PostgreSQL
kubectl exec -it $POD_NAME -n dev -- psql -U postgres -c "\l"
```

✅ **Validation**: PostgreSQL est en cours d'exécution et accessible.

### Étape 4: Déployer Redis (5 min)

Redis est notre cache en mémoire.

```bash
# Déployer Redis
kubectl apply -f redis-deployment.yaml -n dev

# Observer
kubectl get deployment redis -n dev
kubectl get pods -n dev -l app=redis

# Vérifier les logs
kubectl logs -l app=redis -n dev

# Tester Redis
REDIS_POD=$(kubectl get pods -n dev -l app=redis -o jsonpath='{.items[0].metadata.name}')
kubectl exec -it $REDIS_POD -n dev -- redis-cli ping
# Devrait retourner: PONG
```

### Étape 5: Créer les Services (5 min)

Les Services permettent la communication entre pods.

```bash
# Créer tous les services
kubectl apply -f services.yaml -n dev

# Vérifier
kubectl get svc -n dev

# Détails d'un service
kubectl describe svc postgres -n dev
```

📝 **Observer**: 
- **ClusterIP**: Accessible seulement dans le cluster
- **Port**: Port du service
- **TargetPort**: Port du container
- **Endpoints**: IPs des pods backend

```bash
# Tester la résolution DNS interne
kubectl run test-dns --image=busybox:1.28 --rm -it --restart=Never -n dev -- nslookup postgres
```

### Étape 6: Déployer le Backend (10 min)

⚠️ **Important**: Avant de déployer, vous devez mettre à jour l'image dans le manifest!

```bash
# Ouvrir backend-deployment.yaml dans votre éditeur
# Remplacer: image: yourusername/todo-backend:latest
# Par: image: ghcr.io/VOTRE-USERNAME/todo-backend:latest
```

Ou utiliser sed:
```bash
# Windows PowerShell
(Get-Content backend-deployment.yaml) -replace 'yourusername', 'VOTRE-USERNAME' | Set-Content backend-deployment.yaml

# Mac/Linux
sed -i 's/yourusername/VOTRE-USERNAME/g' backend-deployment.yaml
```

```bash
# Déployer le backend
kubectl apply -f backend-deployment.yaml -n dev

# Observer le déploiement
kubectl rollout status deployment/backend -n dev

# Vérifier les pods
kubectl get pods -n dev -l app=backend

# Vérifier les logs
kubectl logs -l app=backend -n dev --tail=50

# Tester l'API depuis un pod
kubectl run curl-test --image=curlimages/curl --rm -it --restart=Never -n dev -- curl http://backend:5000/api/health
```

Vous devriez voir:
```json
{
  "status": "ok",
  "environment": "production",
  "database": "connected",
  "cache": "connected"
}
```

### Étape 7: Déployer le Frontend (10 min)

```bash
# Mettre à jour l'image (comme pour le backend)
# Remplacer yourusername par VOTRE-USERNAME

# Déployer
kubectl apply -f frontend-deployment.yaml -n dev

# Observer
kubectl rollout status deployment/frontend -n dev
kubectl get pods -n dev -l app=frontend

# Vérifier les logs
kubectl logs -l app=frontend -n dev
```

### Étape 8: Configurer l'Ingress (10 min)

L'Ingress permet d'accéder à l'application via HTTP.

```bash
# Vérifier que l'Ingress Controller est installé
kubectl get pods -n ingress-nginx

# Mettre à jour ingress.yaml avec votre URL
# Remplacer STUDENT-ID par votre identifiant (ex: student-01)
# Remplacer LOAD_BALANCER_IP par l'IP fournie par l'instructeur

# Appliquer l'Ingress
kubectl apply -f ingress.yaml -n dev

# Vérifier
kubectl get ingress -n dev
kubectl describe ingress todo-app-ingress -n dev
```

📊 **Observer** l'adresse assignée à l'Ingress.

### Étape 9: Accéder à l'Application (3 min)

```bash
# Obtenir l'URL
kubectl get ingress -n dev
```

Ouvrez votre navigateur et accédez à:
```
http://dev.todo-app.<LOAD_BALANCER_IP>.nip.io
```

🎉 **Félicitations!** Votre application est déployée et accessible!

- Ajoutez quelques tâches
- Vérifiez qu'elles sont sauvegardées (rechargez la page)
- Regardez les informations en haut: environnement, pod hostname

## 🔍 Exercices Pratiques

### Exercice 1: Scaling Manuel

Augmentez le nombre de réplicas du backend:

```bash
# Scaler à 5 réplicas
kubectl scale deployment backend --replicas=5 -n dev

# Observer la création
kubectl get pods -n dev -l app=backend -w

# Vérifier le ReplicaSet
kubectl get rs -n dev
```

💡 **Question**: Que se passe-t-il si vous supprimez un pod?

```bash
# Supprimer un pod
kubectl delete pod <nom-du-pod> -n dev

# Observer la recréation automatique
kubectl get pods -n dev -l app=backend -w
```

### Exercice 2: Explorer les Ressources

```bash
# Voir toutes les ressources dans dev
kubectl get all -n dev

# CPU et mémoire des pods
kubectl top pods -n dev

# Événements récents
kubectl get events -n dev --sort-by='.lastTimestamp' | tail -20

# Description détaillée d'un pod
kubectl describe pod <pod-name> -n dev
```

### Exercice 3: Accéder aux Logs

```bash
# Logs d'un pod spécifique
kubectl logs <pod-name> -n dev

# Logs en temps réel
kubectl logs -f <pod-name> -n dev

# Logs de tous les pods backend
kubectl logs -l app=backend -n dev --tail=100

# Logs d'un container spécifique (si plusieurs containers)
kubectl logs <pod-name> -n dev -c backend
```

### Exercice 4: Exécuter des Commandes dans un Pod

```bash
# Shell interactif dans le pod backend
kubectl exec -it <backend-pod-name> -n dev -- /bin/sh

# Dans le shell du pod:
whoami
env | grep DB
wget -O- http://postgres:5432  # Test connexion
exit

# Commande unique
kubectl exec <backend-pod-name> -n dev -- node --version
```

### Exercice 5: Modifier la Configuration

```bash
# Éditer le ConfigMap
kubectl edit configmap app-config -n dev

# Modifier par exemple NODE_ENV en "development"
# Sauvegarder et quitter

# Redémarrer les pods pour qu'ils prennent la config
kubectl rollout restart deployment/backend -n dev

# Observer le rolling update
kubectl rollout status deployment/backend -n dev
```

## 📊 Comprendre ce qui a été Créé

```bash
# Résumé de toutes les ressources
kubectl get all -n dev

# Diagramme de l'application:
Ingress (HTTP)
    ↓
Frontend Service (ClusterIP:80)
    ↓
Frontend Pods (2 replicas)
    ↓
Backend Service (ClusterIP:5000)
    ↓
Backend Pods (2 replicas)
    ↓ ↓
PostgreSQL (StatefulSet) ← PersistentVolume
Redis (Deployment)
```

## 🐛 Troubleshooting

### Pod en CrashLoopBackOff

```bash
# Voir les logs
kubectl logs <pod-name> -n dev

# Voir les logs du container précédent
kubectl logs <pod-name> -n dev --previous

# Description détaillée
kubectl describe pod <pod-name> -n dev
```

### Impossible d'accéder à l'application

```bash
# Vérifier l'Ingress
kubectl get ingress -n dev

# Vérifier l'Ingress Controller
kubectl get pods -n ingress-nginx

# Tester depuis l'intérieur du cluster
kubectl run test --image=curlimages/curl --rm -it --restart=Never -n dev -- curl http://frontend
```

### Base de données non accessible

```bash
# Vérifier PostgreSQL
kubectl get pods -n dev -l app=postgres
kubectl logs <postgres-pod> -n dev

# Tester la connexion
kubectl exec -it <postgres-pod> -n dev -- psql -U postgres -c "SELECT version();"
```

## ✅ Validation de la Phase 2

Vérifiez que:
- [ ] Tous les pods sont en status "Running"
- [ ] L'application est accessible via l'Ingress
- [ ] Vous pouvez ajouter/supprimer des tâches
- [ ] Les données persistent après un rechargement
- [ ] Vous comprenez le rôle de chaque ressource Kubernetes

```bash
# Commande de validation complète
kubectl get pods,svc,deployment,ingress -n dev
```

## 🧹 Nettoyage (Optionnel)

Si vous voulez recommencer:

```bash
# Supprimer toutes les ressources de dev
kubectl delete all --all -n dev
kubectl delete pvc --all -n dev
kubectl delete configmap,secret --all -n dev
kubectl delete ingress --all -n dev
```

## ➡️ Prochaine Étape

Maintenant que vous comprenez le déploiement manuel, passons à l'automatisation avec CI/CD!

➡️ [Phase 3: Automatisation CI/CD](03-cicd-automation.md)

## 📚 Pour Aller Plus Loin

- [Documentation Kubernetes - Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)
