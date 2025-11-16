# Phase 3: Automatisation CI/CD avec GitHub Actions

**Durée estimée**: 90 minutes

## 🎯 Objectifs

- Comprendre le fonctionnement des pipelines GitHub Actions
- Automatiser le build et le déploiement
- Gérer le workflow dev → staging → prod
- Observer les déploiements en temps réel

## 📚 Concepts CI/CD

- **Continuous Integration**: Build et test automatiques
- **Continuous Deployment**: Déploiement automatique
- **GitOps**: Git comme source de vérité
- **Environments**: dev, staging, production
- **Image Registry**: Stockage des images Docker
- **Deployment Automation**: kubectl via GitHub Actions

## 🔍 Comprendre les Workflows

Le repository contient 3 workflows:
- `.github/workflows/deploy-dev.yml` - Déploiement automatique sur dev
- `.github/workflows/deploy-staging.yml` - Déploiement sur staging
- `.github/workflows/deploy-prod.yml` - Déploiement production (avec approbation)

### Structure d'un Workflow

```yaml
name: Deploy to DEV
on:
  push:
    branches: [dev, feature/**]  # Trigger
jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - Build Docker images
      - Push to registry
      - Deploy to Kubernetes
```

## 🚀 Étapes

### Étape 1: Créer les Branches (5 min)

Pour suivre le workflow GitFlow:

```bash
# Branch dev pour développement
git checkout -b dev
git push origin dev

# Branch develop pour staging
git checkout -b develop  
git push origin develop

# main existe déjà (production)
```

### Étape 2: Première Modification (10 min)

Modifions le frontend pour ajouter une couleur personnalisée.

```bash
# Créer une feature branch
git checkout dev
git checkout -b feature/custom-color

# Ouvrir app/frontend/src/App.css
# Ligne 11 environ, modifier le gradient:
```

Changez:
```css
background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
```

En (choisissez votre couleur):
```css
background: linear-gradient(135deg, #FF6B6B 0%, #4ECDC4 100%);
```

```bash
# Sauvegarder et commit
git add app/frontend/src/App.css
git commit -m "feat: change gradient color to red-teal"

# Push vers GitHub
git push origin feature/custom-color
```

### Étape 3: Observer le Pipeline DEV (15 min)

Le push déclenche automatiquement le workflow!

1. **Allez sur GitHub** → Votre repository → **Actions**

2. Vous devriez voir un workflow en cours d'exécution:
   - `Deploy to DEV` avec votre commit message

3. **Cliquez sur le workflow** pour voir les détails

4. **Observer chaque étape**:
   ```
   ✓ Checkout code
   ✓ Set up Docker Buildx
   ✓ Log in to Container Registry
   ✓ Build and push Frontend image (2-3 min)
   ✓ Build and push Backend image (2-3 min)
   ✓ Install kubectl
   ✓ Configure kubectl
   ✓ Deploy to DEV namespace (30 sec)
   ✓ Wait for rollout
   ✓ Run smoke tests
   ```

💡 **Pendant que ça build**, vérifiez les images dans GitHub Packages:
- GitHub → Votre repository → **Packages**
- Vous devriez voir `todo-frontend` et `todo-backend`

### Étape 4: Vérifier le Déploiement (5 min)

Une fois le workflow terminé:

```bash
# Vérifier les nouveaux pods
kubectl get pods -n dev

# Vérifier la nouvelle image
kubectl describe pod <frontend-pod-name> -n dev | grep Image

# Accéder à l'application
```

Ouvrez: `http://dev.todo-app.<LB_IP>.nip.io`

🎨 **Vous devriez voir votre nouveau gradient!**

### Étape 5: Merge vers STAGING (15 min)

Maintenant, promouvons vers staging.

```bash
# Merger la feature dans develop
git checkout develop
git merge feature/custom-color
git push origin develop
```

🚀 **Un nouveau workflow démarre automatiquement!**

1. GitHub Actions → Voir le workflow `Deploy to STAGING`
2. Observer le build (réutilise le cache Docker = plus rapide!)
3. Déploiement sur le namespace staging

```bash
# Vérifier staging
kubectl get pods -n staging

# Accéder à staging
```

Ouvrez: `http://staging.todo-app.<LB_IP>.nip.io`

✅ Votre changement est maintenant en staging!

### Étape 6: Déploiement en PRODUCTION avec Approbation (20 min)

La production nécessite une approbation manuelle pour plus de sécurité.

#### Configurer l'Environment Protection

1. GitHub → Settings → Environments
2. Cliquez sur **production** (ou créez-le)
3. Cochez **Required reviewers**
4. Ajoutez-vous comme reviewer
5. Save

#### Merger vers main

```bash
# Créer un tag de version
git checkout main
git merge develop
git tag v1.0.0
git push origin main --tags
```

🚀 **Le workflow PROD démarre** mais s'arrête pour approbation!

1. GitHub Actions → Workflow `Deploy to PRODUCTION`
2. Vous verrez: **Waiting for approval**
3. Cliquez sur **Review deployments**
4. Sélectionnez **production** → **Approve and deploy**

⏳ Le déploiement continue après approbation!

```bash
# Vérifier production
kubectl get pods -n prod

# Noter: 3 réplicas au lieu de 2!
kubectl get deployment frontend-prod -n prod
```

Ouvrez: `http://prod.todo-app.<LB_IP>.nip.io`

🎉 **Votre feature est en production!**

## 🔧 Exercices Avancés

### Exercice 1: Ajouter une Fonctionnalité

Ajoutez un compteur de tâches complétées dans l'en-tête.

```bash
# Créer une nouvelle feature
git checkout dev
git checkout -b feature/task-counter
```

Modifiez `app/frontend/src/App.jsx` (autour ligne 60):

```jsx
<div className="health-info">
  <span className="health-badge">
    <FaServer /> {healthInfo.environment || 'unknown'}
  </span>
  <span className="health-badge">
    <FaDatabase /> {healthInfo.database || 'disconnected'}
  </span>
  <span className="health-badge">
    ✓ {tasks.filter(t => t.completed).length} / {tasks.length} tâches
  </span>
</div>
```

```bash
git add .
git commit -m "feat: add completed tasks counter"
git push origin feature/task-counter

# Observer le pipeline DEV
# Tester sur dev
# Merger vers develop → staging
# Merger vers main → prod avec approbation
```

### Exercice 2: Rollback en Production

Simulez un déploiement défectueux et faites un rollback.

```bash
# Introduire un bug (mauvais backend URL)
git checkout dev
git checkout -b feature/buggy

# Dans app/frontend/vite.config.js, changer le proxy:
# target: 'http://wrong-backend:5000',

git add .
git commit -m "feat: test buggy deployment"
git push origin feature/buggy

# Merger jusqu'en production
# Observer que l'application ne fonctionne plus!
```

Faire un rollback:

```bash
# Via kubectl
kubectl rollout undo deployment/frontend-prod -n prod
kubectl rollout status deployment/frontend-prod -n prod

# OU via git
git revert HEAD
git push origin main
# Le pipeline redéploie automatiquement
```

### Exercice 3: Modifier le Backend

Ajoutez un endpoint de statistiques.

Dans `app/backend/src/server.js`, le endpoint `/api/stats` existe déjà!

Modifiez le frontend pour l'utiliser:

```jsx
// Dans App.jsx, ajouter un state
const [stats, setStats] = useState(null)

// Ajouter une fonction
const fetchStats = async () => {
  const response = await axios.get(`${API_URL}/stats`)
  setStats(response.data)
}

// Appeler dans useEffect
useEffect(() => {
  fetchTasks()
  fetchHealth()
  fetchStats()
}, [])

// Afficher dans le JSX
{stats && (
  <div className="stats">
    <p>Total: {stats.total} | Terminées: {stats.completed} | En cours: {stats.pending}</p>
  </div>
)}
```

Commit et déployer!

## 📊 Comprendre le Pipeline

### Étapes du Build

```mermaid
graph LR
    A[Git Push] --> B[Checkout Code]
    B --> C[Build Docker Image]
    C --> D[Run Tests]
    D --> E[Push to Registry]
    E --> F[Update K8s Manifests]
    F --> G[Apply to Cluster]
    G --> H[Wait for Rollout]
    H --> I[Smoke Tests]
```

### Cache Docker

Les workflows utilisent le cache pour accélérer:

```yaml
cache-from: type=registry,ref=ghcr.io/.../buildcache
cache-to: type=registry,ref=ghcr.io/.../buildcache,mode=max
```

💡 **Résultat**: First build = 3-4min, Rebuilds = 1-2min

### Kustomize pour les Environnements

```bash
# Le workflow modifie dynamiquement les images
cd kubernetes/overlays/dev
kustomize edit set image \
  frontend=ghcr.io/username/todo-frontend:dev-abc123

# Puis applique
kubectl apply -k kubernetes/overlays/dev
```

## 🐛 Troubleshooting

### Le workflow échoue sur "Build Frontend"

```yaml
# Vérifier les logs dans GitHub Actions
# Problème courant: erreur de syntaxe dans le code

# Tester localement:
cd app/frontend
npm install
npm run build
```

### Le workflow échoue sur "Deploy to K8s"

```yaml
# Vérifier que les secrets sont corrects
# GitHub → Settings → Secrets → KUBE_CONFIG_DEV

# Tester le kubeconfig localement
kubectl get nodes

# Vérifier les permissions RBAC
kubectl auth can-i create deployments -n dev
```

### L'image ne se télécharge pas

```bash
# Vérifier que l'image existe
# GitHub → Packages

# Vérifier la visibilité du package (doit être public ou avec imagePullSecret)

# Vérifier le tag dans le deployment
kubectl describe deployment frontend-dev -n dev
```

### Le pod ne démarre pas après déploiement

```bash
# Vérifier les events
kubectl get events -n dev --sort-by='.lastTimestamp'

# Vérifier les logs
kubectl logs <pod-name> -n dev

# Vérifier l'image pull
kubectl describe pod <pod-name> -n dev | grep -A 10 Events
```

## 📈 Métriques et Insights

### Voir l'historique des déploiements

```bash
# Historique des rollouts
kubectl rollout history deployment/frontend-dev -n dev

# Détails d'une révision
kubectl rollout history deployment/frontend-dev -n dev --revision=2
```

### Comparer les versions

```bash
# Dev
kubectl get deployment frontend-dev -n dev -o yaml | grep image:

# Staging
kubectl get deployment frontend-staging -n staging -o yaml | grep image:

# Prod
kubectl get deployment frontend-prod -n prod -o yaml | grep image:
```

## ✅ Validation de la Phase 3

Vérifiez que:
- [ ] Vous avez déployé une feature via le pipeline DEV
- [ ] Vous l'avez promu vers STAGING
- [ ] Vous l'avez déployé en PROD avec approbation
- [ ] Vous comprenez le flux GitOps
- [ ] Vous savez rollback un déploiement
- [ ] Vous pouvez identifier les images déployées

## 🎓 Concepts Clés à Retenir

1. **GitOps**: Git comme source de vérité
2. **Immutability**: Chaque commit = une image unique
3. **Progressive Deployment**: dev → staging → prod
4. **Approvals**: Protection de la production
5. **Rollback**: Retour rapide en cas de problème
6. **Automation**: Moins d'erreurs humaines

## ➡️ Prochaine Étape

Maintenant que le CI/CD fonctionne, observons nos applications!

➡️ [Phase 4: Monitoring & Observabilité](04-monitoring.md)
