# Guide Instructeur - Laboratoire Kubernetes

## 📋 Vue d'ensemble

Ce guide contient toutes les informations nécessaires pour préparer et animer le laboratoire Kubernetes pour vos 10 étudiants.

## ⏱️ Timeline

- **Préparation**: 2-3 heures avant le lab
- **Laboratoire**: 3-4 heures avec les étudiants
- **Nettoyage**: 30 minutes après le lab

## 🚀 Préparation (Instructeur)

### 1. Provisioning de l'infrastructure (1h avant)

```bash
# 1. Cloner le repository
git clone <your-repo-url>
cd kubernetes-lab

# 2. Configurer DigitalOcean
export DIGITALOCEAN_TOKEN="your_token_here"

# 3. Provisionner avec Terraform
cd infrastructure/terraform
terraform init
terraform apply

# Sauvegarder les outputs
terraform output > ../cluster-info.txt
```

### 2. Configuration du cluster (30min)

```bash
# Configurer le cluster complet
cd ../scripts
chmod +x *.sh
./setup-cluster.sh

# Attendre que tous les pods soient ready
kubectl get nodes
kubectl get pods --all-namespaces
```

### 3. Installation du monitoring (15min)

```bash
# Déjà fait par setup-cluster.sh, mais vérifier:
kubectl get pods -n monitoring

# Accéder à Grafana
LB_IP=$(terraform -chdir=../terraform output -raw load_balancer_ip)
echo "Grafana URL: http://monitoring.lab.$LB_IP.nip.io"
# Login: admin / admin123
```

### 4. Création des accès étudiants (30min)

```bash
# Créer les namespaces et RBAC pour 10 étudiants
./create-namespaces.sh 10

# Les kubeconfigs sont dans: ./student-kubeconfigs/
ls -la ./student-kubeconfigs/
```

### 5. Préparer les repositories GitHub (30min)

Pour chaque étudiant:

1. **Créer un repository GitHub** (ou demander aux étudiants de fork le repo principal)
2. **Configurer les secrets GitHub** pour chaque étudiant:
   - `KUBE_CONFIG_DEV`: contenu de `student-XX-kubeconfig-base64.txt`
   - `KUBE_CONFIG_STAGING`: même fichier (même cluster, contexte différent)
   - `KUBE_CONFIG_PROD`: même fichier (même cluster, contexte différent)

```bash
# Pour chaque étudiant, créer les secrets avec ces valeurs:
cat student-kubeconfigs/student-01-kubeconfig-base64.txt
```

### 6. Mettre à jour les manifests avec l'IP du Load Balancer

```bash
LB_IP=$(terraform -chdir=../terraform output -raw load_balancer_ip)

# Mettre à jour tous les fichiers Ingress
find ../../kubernetes -name "ingress*.yaml" -exec sed -i "s/LOAD_BALANCER_IP/$LB_IP/g" {} \;

# Commit et push les changements
cd ../..
git add .
git commit -m "Update ingress with LB IP: $LB_IP"
git push
```

## 📚 Déroulement du Lab

### Phase 1: Setup Initial (30min)

**Objectif**: Les étudiants configurent leur environnement

1. **Présentation** (10min)
   - Explication de l'architecture
   - Objectifs du lab
   - Démonstration rapide

2. **Fork et configuration** (20min)
   - Les étudiants forkent le repository
   - Ajoutent les secrets GitHub (vous leur fournissez)
   - Testent localement avec `docker-compose up`

**Aide aux étudiants**:
- Vérifier que Docker Desktop fonctionne
- Aider à la configuration des secrets GitHub
- Montrer comment accéder aux Actions GitHub

### Phase 2: Déploiement Manuel (60min)

**Objectif**: Comprendre les concepts Kubernetes

**Démonstration en direct** (15min):
```bash
# Montrer comment se connecter
export KUBECONFIG=student-kubeconfigs/student-01-kubeconfig.yaml

# Lister les ressources
kubectl get nodes
kubectl get namespaces
kubectl get all -n dev

# Déployer un composant
kubectl apply -f kubernetes/base/redis-deployment.yaml -n dev
kubectl get pods -n dev -w
```

**Exercices guidés** (45min):
- Les étudiants suivent `docs/02-manual-deployment.md`
- Déploient chaque service un par un
- Vérifient le fonctionnement
- Testent le scaling

**Points de vigilance**:
- Les étudiants partagent les namespaces dev/staging/prod
- Utiliser des labels pour identifier les ressources de chaque étudiant
- Attention aux conflits de noms

### Phase 3: CI/CD Automatisé (90min)

**Objectif**: Automatiser avec GitHub Actions

**Démonstration** (20min):
- Montrer le workflow GitHub Actions
- Expliquer chaque étape
- Faire une modification et pusher

**Exercices** (70min):
1. Modifier le frontend (ajouter une couleur)
2. Push vers `dev` branch
3. Observer le pipeline
4. Merger vers `develop` (staging)
5. Merger vers `main` (prod avec approbation)

### Phase 4: Monitoring (45min)

**Accès Grafana** (10min):
```
URL: http://monitoring.lab.<LB_IP>.nip.io
Login: admin / admin123
```

**Exercices**:
- Explorer les dashboards Kubernetes
- Créer des requêtes PromQL
- Visualiser les logs avec Loki
- Observer l'impact du scaling

### Phase 5: Résilience (30min)

**Démonstrations**:
```bash
# Auto-healing
kubectl delete pod <pod-name> -n dev

# Scaling
kubectl scale deployment backend --replicas=5 -n dev

# Rolling update
kubectl set image deployment/frontend frontend=<new-image> -n dev

# Rollback
kubectl rollout undo deployment/frontend -n dev
```

### Phase 6: Débriefing (15min)

- Q&A
- Retour d'expérience
- Concepts clés à retenir
- Ressources pour aller plus loin

## 🎯 Points d'Attention

### Problèmes Courants

1. **Pods en CrashLoopBackOff**
   - Vérifier les secrets (DB_PASSWORD)
   - Vérifier que PostgreSQL est ready
   - Consulter les logs: `kubectl logs <pod>`

2. **Ingress ne fonctionne pas**
   - Vérifier le Ingress Controller: `kubectl get pods -n ingress-nginx`
   - Vérifier le Load Balancer est configuré
   - Tester avec `curl` depuis un pod

3. **Images Docker ne se téléchargent pas**
   - Vérifier les secrets GitHub
   - Vérifier les permissions du registry
   - Utiliser `imagePullSecrets` si nécessaire

4. **Conflits entre étudiants**
   - Rappeler d'utiliser des labels uniques
   - Ne pas supprimer les ressources des autres
   - Utiliser `kubectl get all -l student=student-01`

### Ressources Système

Surveillance pendant le lab:
```bash
# CPU/Mémoire des nodes
kubectl top nodes

# CPU/Mémoire des pods
kubectl top pods --all-namespaces

# Events problématiques
kubectl get events --all-namespaces --sort-by='.lastTimestamp' | tail -20
```

## 💰 Gestion des Coûts

- **Démarrer** 1h avant le lab
- **Arrêter** immédiatement après
- **Coût total estimé**: $4-5 pour 4h

```bash
# À la fin du lab
cd infrastructure/scripts
./cleanup.sh
```

## 📊 Métriques de Succès

À la fin, les étudiants doivent:
- [ ] Avoir déployé l'application dans les 3 environnements
- [ ] Comprendre les Deployments, Services, Ingress
- [ ] Avoir utilisé ConfigMaps et Secrets
- [ ] Avoir mis en place un pipeline CI/CD fonctionnel
- [ ] Savoir consulter les logs et métriques

## 🆘 Support Pendant le Lab

### Slack/Discord

Créer un channel dédié pour:
- Questions rapides
- Partage d'erreurs
- Entraide entre étudiants

### Screen Sharing

Préparer pour:
- Démonstrations en direct
- Debug de problèmes complexes
- Revue de code

## 📝 Évaluation (Optionnel)

### Exercice Final

Les étudiants doivent:
1. Ajouter une nouvelle fonctionnalité (ex: filtres de tâches)
2. La déployer via CI/CD
3. Monitorer le déploiement
4. Présenter les résultats

### Critères
- Fonctionnalité implémentée: 30%
- Pipeline CI/CD: 30%
- Qualité du code: 20%
- Monitoring: 20%

## 📚 Ressources Supplémentaires

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [PromQL Guide](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [Troubleshooting Kubernetes](https://kubernetes.io/docs/tasks/debug/)

## ✅ Checklist Avant le Lab

- [ ] Infrastructure provisionnée et testée
- [ ] Monitoring fonctionnel
- [ ] Kubeconfigs générés pour tous les étudiants
- [ ] Repository principal prêt à être forké
- [ ] Secrets GitHub documentés
- [ ] URLs accessibles et testées
- [ ] Documentation imprimée/partagée
- [ ] Backup plan en cas de problème réseau

---

**Bon lab ! 🚀**
