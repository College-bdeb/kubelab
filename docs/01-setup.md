# Phase 1: Configuration Initiale

**Durée estimée**: 30 minutes

## 🎯 Objectifs

- Forker le repository du lab
- Configurer les secrets GitHub
- Tester l'application localement
- Se connecter au cluster Kubernetes

## 📋 Prérequis

- Compte GitHub
- Git installé
- Docker Desktop installé et fonctionnel
- kubectl installé
- Un éditeur de code (VS Code recommandé)

## 🚀 Étapes

### 1. Fork du Repository (5 min)

1. Accédez au repository principal: `https://github.com/instructor/kubernetes-lab`
2. Cliquez sur le bouton **Fork** en haut à droite
3. Le repository sera copié dans votre compte GitHub

4. Clonez votre fork localement:
```bash
git clone https://github.com/VOTRE-USERNAME/kubernetes-lab.git
cd kubernetes-lab
```

### 2. Configuration des Secrets GitHub (10 min)

Les secrets sont nécessaires pour que GitHub Actions puisse déployer sur Kubernetes.

1. Dans votre repository GitHub, allez dans **Settings** > **Secrets and variables** > **Actions**

2. Cliquez sur **New repository secret**

3. Créez les secrets suivants (les valeurs vous seront fournies par l'instructeur):

#### Secret 1: KUBE_CONFIG_DEV
- **Name**: `KUBE_CONFIG_DEV`
- **Value**: `<valeur fournie par l'instructeur>`

#### Secret 2: KUBE_CONFIG_STAGING
- **Name**: `KUBE_CONFIG_STAGING`
- **Value**: `<même valeur que KUBE_CONFIG_DEV>`

#### Secret 3: KUBE_CONFIG_PROD
- **Name**: `KUBE_CONFIG_PROD`
- **Value**: `<même valeur que KUBE_CONFIG_DEV>`

💡 **Note**: Les trois secrets ont la même valeur car nous utilisons le même cluster avec différents contextes.

### 3. Test Local avec Docker Compose (10 min)

Avant de déployer sur Kubernetes, testons l'application localement.

1. Démarrez Docker Desktop

2. Lancez l'application complète:
```bash
cd app
docker-compose up --build
```

3. Attendez que tous les services démarrent (environ 2-3 minutes)

4. Vérifiez que l'application fonctionne:
   - Ouvrez votre navigateur: `http://localhost`
   - Vous devriez voir l'interface Todo App
   - Ajoutez une tâche pour tester

5. Vérifiez les logs:
```bash
# Dans un autre terminal
docker-compose logs backend
docker-compose logs frontend
```

6. Arrêtez les services:
```bash
docker-compose down
```

✅ **Validation**: L'application fonctionne localement avec Docker Compose.

### 4. Connexion au Cluster Kubernetes (5 min)

1. L'instructeur vous fournit un fichier `kubeconfig.yaml` spécifique à votre compte

2. Sauvegardez-le dans `~/.kube/`:
```bash
# Windows PowerShell
mkdir $HOME\.kube -Force
# Copiez le fichier fourni dans ~/.kube/config-lab

# Mac/Linux
mkdir -p ~/.kube
# Copiez le fichier fourni dans ~/.kube/config-lab
```

3. Configurez kubectl:
```bash
# Windows PowerShell
$env:KUBECONFIG="$HOME\.kube\config-lab"

# Mac/Linux  
export KUBECONFIG=~/.kube/config-lab
```

4. Testez la connexion:
```bash
kubectl get nodes
```

Vous devriez voir quelque chose comme:
```
NAME       STATUS   ROLES           AGE   VERSION
master-1   Ready    control-plane   1h    v1.28.0
master-2   Ready    control-plane   1h    v1.28.0
worker-1   Ready    <none>          1h    v1.28.0
worker-2   Ready    <none>          1h    v1.28.0
```

5. Vérifiez vos namespaces:
```bash
kubectl get namespaces
```

Vous devriez voir: `dev`, `staging`, `prod`, `monitoring`

6. Listez les ressources dans le namespace dev:
```bash
kubectl get all -n dev
```

✅ **Validation**: Vous êtes connecté au cluster et pouvez lister les ressources.

## 🔍 Exploration du Repository

Prenez quelques minutes pour explorer la structure:

```bash
kubernetes-lab/
├── app/                    # Code de l'application
│   ├── frontend/          # React app
│   ├── backend/           # Node.js API
│   └── docker-compose.yml
├── kubernetes/            # Manifests K8s
│   ├── base/             # Ressources de base
│   └── overlays/         # Par environnement
├── .github/workflows/    # Pipelines CI/CD
└── docs/                 # Documentation
```

### Fichiers Importants

1. **app/frontend/src/App.jsx** - Interface utilisateur React
2. **app/backend/src/server.js** - API Express
3. **kubernetes/base/*.yaml** - Manifests Kubernetes
4. **.github/workflows/deploy-dev.yml** - Pipeline de déploiement

## 📝 URLs à Noter

L'instructeur vous donnera l'IP du Load Balancer. Notez vos URLs:

- **DEV**: `http://dev.todo-app.<LB_IP>.nip.io`
- **STAGING**: `http://staging.todo-app.<LB_IP>.nip.io`
- **PROD**: `http://prod.todo-app.<LB_IP>.nip.io`
- **Monitoring**: `http://monitoring.lab.<LB_IP>.nip.io`

## ✅ Checklist de Validation

Avant de passer à la phase 2, vérifiez:

- [ ] Repository forké et cloné localement
- [ ] Les 3 secrets GitHub créés
- [ ] Application testée avec docker-compose
- [ ] kubectl configuré et connecté au cluster
- [ ] Vous pouvez lister les nodes et namespaces
- [ ] URLs notées

## 🆘 Problèmes Courants

### Docker Compose ne démarre pas
- Vérifiez que Docker Desktop est lancé
- Vérifiez qu'aucun autre service n'utilise le port 80
- Essayez: `docker-compose down -v` puis `docker-compose up`

### kubectl ne se connecte pas
- Vérifiez le chemin du kubeconfig
- Vérifiez la variable KUBECONFIG: `echo $env:KUBECONFIG` (Windows) ou `echo $KUBECONFIG` (Mac/Linux)
- Contactez l'instructeur si problème persistant

### Secrets GitHub non visibles
- Assurez-vous d'être dans VOTRE fork, pas le repository original
- Les secrets ne sont visibles qu'au propriétaire du repository

## ➡️ Prochaine Étape

Une fois cette phase terminée, passez à [Phase 2: Déploiement Manuel](02-manual-deployment.md).
