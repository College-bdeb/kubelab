# 🚀 Laboratoire Kubernetes - DevOps & CI/CD

## 📚 Vue d'ensemble

Ce laboratoire pratique vous permettra de maîtriser les concepts essentiels de Kubernetes, Docker, et CI/CD avec GitHub Actions en déployant une application web complète sur un cluster Kubernetes de production.

### 🎯 Objectifs pédagogiques

À la fin de ce laboratoire, vous serez capable de :

- ✅ Déployer une application multi-services sur Kubernetes
- ✅ Gérer les Deployments, ReplicaSets et Services
- ✅ Utiliser ConfigMaps et Secrets pour la configuration
- ✅ Implémenter des volumes persistants (PersistentVolumes/PVC)
- ✅ Configurer un Ingress Controller pour le routing HTTP
- ✅ Mettre en place un pipeline CI/CD complet avec GitHub Actions
- ✅ Observer et monitorer vos applications avec Prometheus, Grafana et Loki
- ✅ Gérer plusieurs environnements (dev, staging, production)

### 🏗️ Architecture

**Application : Todo App Multi-Services**
- **Frontend** : React (Nginx)
- **Backend** : Node.js (Express API)
- **Base de données** : PostgreSQL
- **Cache** : Redis
- **Monitoring** : Prometheus + Grafana + Loki

**Infrastructure Kubernetes**
- 2 Master Nodes (Control Plane HA)
- 2 Worker Nodes
- 3 Namespaces partagés : dev, staging, prod
- Nginx Ingress Controller
- Stack de monitoring centralisée

### ⏱️ Durée estimée
**3-4 heures** réparties en 6 phases

---

## 📋 Prérequis

### Outils nécessaires
- Git installé localement
- Compte GitHub
- Docker Desktop (pour tests locaux)
- kubectl (installé via Docker Desktop ou standalone)
- Un éditeur de code (VS Code recommandé)

### Connaissances
- Bases de Git (commit, push, merge)
- Compréhension basique de Docker
- Notions de ligne de commande

---

## 🗂️ Structure du repository

```
kubernetes-lab/
├── README.md                          # Ce fichier
├── docs/
│   ├── 00-instructor-guide.md        # Guide pour l'instructeur
│   ├── 01-setup.md                   # Phase 1: Configuration initiale
│   ├── 02-manual-deployment.md       # Phase 2: Déploiement manuel K8s
│   ├── 03-cicd-automation.md         # Phase 3: Automatisation CI/CD
│   ├── 04-monitoring.md              # Phase 4: Monitoring & observabilité
│   ├── 05-resilience.md              # Phase 5: Tests de résilience
│   └── 06-cleanup.md                 # Phase 6: Nettoyage
├── infrastructure/
│   ├── terraform/                    # Provisioning DigitalOcean
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   ├── scripts/
│   │   ├── setup-cluster.sh          # Installation K8s (kubeadm)
│   │   ├── create-namespaces.sh      # Création namespaces étudiants
│   │   ├── setup-monitoring.sh       # Installation Prometheus/Grafana
│   │   └── cleanup.sh                # Nettoyage complet
│   └── rbac/
│       ├── student-role.yaml         # Permissions étudiants
│       └── create-kubeconfigs.sh     # Génération kubeconfigs
├── app/
│   ├── frontend/                     # Application React
│   │   ├── src/
│   │   ├── public/
│   │   ├── package.json
│   │   ├── Dockerfile
│   │   └── nginx.conf
│   ├── backend/                      # API Node.js/Express
│   │   ├── src/
│   │   ├── package.json
│   │   ├── Dockerfile
│   │   └── .env.example
│   └── docker-compose.yml            # Test local complet
├── kubernetes/
│   ├── base/                         # Manifests Kubernetes de base
│   │   ├── namespace.yaml
│   │   ├── configmap.yaml
│   │   ├── secrets.yaml
│   │   ├── frontend-deployment.yaml
│   │   ├── backend-deployment.yaml
│   │   ├── postgres-statefulset.yaml
│   │   ├── redis-deployment.yaml
│   │   ├── services.yaml
│   │   ├── pv-pvc.yaml
│   │   ├── ingress.yaml
│   │   └── kustomization.yaml
│   ├── overlays/                     # Configuration par environnement
│   │   ├── dev/
│   │   │   ├── kustomization.yaml
│   │   │   └── replica-patch.yaml
│   │   ├── staging/
│   │   │   ├── kustomization.yaml
│   │   │   └── replica-patch.yaml
│   │   └── prod/
│   │       ├── kustomization.yaml
│   │       ├── replica-patch.yaml
│   │       └── hpa.yaml
│   └── monitoring/                   # Stack monitoring
│       ├── prometheus/
│       │   ├── deployment.yaml
│       │   ├── configmap.yaml
│       │   └── service.yaml
│       ├── grafana/
│       │   ├── deployment.yaml
│       │   ├── configmap.yaml
│       │   ├── dashboards/
│       │   └── service.yaml
│       └── loki/
│           ├── deployment.yaml
│           └── service.yaml
├── .github/
│   └── workflows/
│       ├── deploy-dev.yml            # Pipeline DEV
│       ├── deploy-staging.yml        # Pipeline STAGING
│       └── deploy-prod.yml           # Pipeline PROD
└── scripts/
    ├── test-local.sh                 # Tests locaux
    └── health-check.sh               # Vérification déploiements
```

---

## 🚦 Phases du laboratoire

### Phase 1 : Configuration initiale (30 min)
📖 Voir [docs/01-setup.md](docs/01-setup.md)
- Fork du repository
- Configuration des secrets GitHub
- Test local avec Docker Compose
- Connexion au cluster Kubernetes

### Phase 2 : Déploiement manuel Kubernetes (60 min)
📖 Voir [docs/02-manual-deployment.md](docs/02-manual-deployment.md)
- Création des namespaces
- Déploiement manuel de chaque composant avec kubectl
- Compréhension des Deployments, Services, ConfigMaps, Secrets
- Configuration des volumes persistants
- Mise en place de l'Ingress

### Phase 3 : Automatisation CI/CD (90 min)
📖 Voir [docs/03-cicd-automation.md](docs/03-cicd-automation.md)
- Analyse des workflows GitHub Actions
- Modification du code et push
- Observation du pipeline automatique
- Promotion dev → staging → prod
- Gestion des approbations

### Phase 4 : Monitoring & Observabilité (45 min)
📖 Voir [docs/04-monitoring.md](docs/04-monitoring.md)
- Accès à Grafana et exploration des dashboards
- Requêtes Prometheus (PromQL)
- Consultation des logs avec Loki
- Création d'alertes simples

### Phase 5 : Tests de résilience (30 min)
📖 Voir [docs/05-resilience.md](docs/05-resilience.md)
- Auto-healing des pods
- Scaling horizontal
- Rolling updates et rollbacks
- Tests de charge

### Phase 6 : Nettoyage (15 min)
📖 Voir [docs/06-cleanup.md](docs/06-cleanup.md)

---

## 🌍 Accès aux environnements

Chaque étudiant aura accès aux 3 environnements via des URLs dédiées :

- **DEV** : `https://dev.todo-app.studentX.nip.io`
- **STAGING** : `https://staging.todo-app.studentX.nip.io`
- **PROD** : `https://prod.todo-app.studentX.nip.io`
- **Monitoring** : `https://monitoring.lab.nip.io` (partagé)

---

## 🔑 Secrets et Configuration

Les secrets nécessaires pour GitHub Actions seront fournis par l'instructeur :
- `KUBE_CONFIG_DEV` : Configuration kubectl pour namespace dev
- `KUBE_CONFIG_STAGING` : Configuration kubectl pour namespace staging
- `KUBE_CONFIG_PROD` : Configuration kubectl pour namespace prod
- `DOCKER_USERNAME` : Nom d'utilisateur Docker Hub
- `DOCKER_PASSWORD` : Token d'accès Docker Hub

---

## 📚 Ressources supplémentaires

- [Documentation Kubernetes officielle](https://kubernetes.io/docs/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Kustomize](https://kustomize.io/)
- [Prometheus](https://prometheus.io/docs/)
- [Grafana](https://grafana.com/docs/)

---

## 🆘 Support

Pour toute question :
1. Consultez d'abord la documentation dans `docs/`
2. Vérifiez les logs de vos pods : `kubectl logs <pod-name> -n <namespace>`
3. Demandez de l'aide à votre instructeur

---

## 📝 Licence

Ce laboratoire est fourni à des fins éducatives uniquement.

---

**Bon apprentissage ! 🎓**
