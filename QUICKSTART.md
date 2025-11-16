# Quickstart - Laboratoire Kubernetes

Guide de démarrage rapide pour les instructeurs.

## 🚀 Déploiement Rapide (30 min)

### 1. Préparer l'infrastructure

```bash
# Clone
git clone <repo-url>
cd kubernetes-lab

# Provisionner DigitalOcean
cd infrastructure/terraform
export DIGITALOCEAN_TOKEN="your_token"
terraform init
terraform apply -auto-approve

# Noter l'IP du Load Balancer
LB_IP=$(terraform output -raw load_balancer_ip)
echo $LB_IP
```

### 2. Configurer le cluster

```bash
cd ../scripts
chmod +x *.sh
./setup-cluster.sh

# Attendre ~10 minutes
```

### 3. Créer les accès étudiants

```bash
./create-namespaces.sh 10
# Les kubeconfigs sont dans: ./student-kubeconfigs/
```

### 4. Mettre à jour les Ingress

```bash
cd ../..
find kubernetes -name "*.yaml" -exec sed -i "s/LOAD_BALANCER_IP/$LB_IP/g" {} \;
git add .
git commit -m "Update LB IP: $LB_IP"
git push
```

### 5. URLs

```
DEV: http://dev.todo-app.<LB_IP>.nip.io
STAGING: http://staging.todo-app.<LB_IP>.nip.io
PROD: http://prod.todo-app.<LB_IP>.nip.io
Monitoring: http://monitoring.lab.<LB_IP>.nip.io
```

## 🎓 Pour les Étudiants

### Setup (10 min)

1. Fork le repository
2. Clone: `git clone https://github.com/username/kubernetes-lab`
3. Ajouter secrets GitHub (fournis par l'instructeur):
   - KUBE_CONFIG_DEV
   - KUBE_CONFIG_STAGING
   - KUBE_CONFIG_PROD

### Test Local (5 min)

```bash
cd app
docker-compose up
# Accéder: http://localhost
```

### Connexion Cluster (5 min)

```bash
# Sauvegarder le kubeconfig fourni
export KUBECONFIG=~/.kube/config-lab
kubectl get nodes
```

## 📚 Déroulement du Lab

| Phase | Durée | Description |
|-------|-------|-------------|
| 1 | 30min | Setup + configuration |
| 2 | 60min | Déploiement manuel K8s |
| 3 | 90min | CI/CD avec GitHub Actions |
| 4 | 45min | Monitoring (Grafana/Prometheus) |
| 5 | 30min | Tests de résilience |
| 6 | 15min | Débriefing + cleanup |

## 🧹 Nettoyage

```bash
cd infrastructure/scripts
./cleanup.sh
```

## 🆘 Support Rapide

### Pod ne démarre pas
```bash
kubectl get pods -n dev
kubectl describe pod <pod-name> -n dev
kubectl logs <pod-name> -n dev
```

### Ingress ne fonctionne pas
```bash
kubectl get ingress -n dev
kubectl get svc -n ingress-nginx
```

### Pipeline GitHub échoue
- Vérifier les secrets GitHub
- Vérifier les logs dans Actions
- Tester le build local: `cd app/frontend && npm run build`

## 📊 Ressources

- **Guide complet**: `docs/00-instructor-guide.md`
- **Phase 1**: `docs/01-setup.md`
- **Phase 2**: `docs/02-manual-deployment.md`
- **Phase 3**: `docs/03-cicd-automation.md`
- **Phase 4**: `docs/04-monitoring.md`

## ✅ Checklist Pré-Lab

- [ ] Infrastructure provisionnée
- [ ] Cluster configuré (2 masters, 2 workers)
- [ ] Monitoring installé (Prometheus/Grafana)
- [ ] 10 kubeconfigs générés
- [ ] Repository principal prêt
- [ ] Ingress avec IP du LB
- [ ] URLs testées

## 💰 Coûts

- **4 droplets** (2 masters + 2 workers): ~$96/mois
- **1 Load Balancer**: ~$12/mois
- **Total pour 4h de lab**: ~$4-5

⚠️ **Important**: Détruire l'infra après le lab!

---

**Questions?** Consultez le guide instructeur complet dans `docs/00-instructor-guide.md`
