# Contributing to Kubernetes Lab

Merci de votre intérêt pour améliorer ce laboratoire pédagogique!

## 🎯 Objectif du Projet

Ce projet est un laboratoire éducatif pour enseigner:
- Kubernetes (Deployments, Services, Ingress, etc.)
- CI/CD avec GitHub Actions
- Monitoring avec Prometheus/Grafana
- Bonnes pratiques DevOps

## 🤝 Comment Contribuer

### Signaler un Bug

1. Vérifiez que le bug n'a pas déjà été signalé
2. Créez une issue avec le label `bug`
3. Incluez:
   - Description du problème
   - Étapes pour reproduire
   - Logs/Screenshots si applicable
   - Environnement (OS, versions, etc.)

### Proposer une Amélioration

1. Créez une issue avec le label `enhancement`
2. Décrivez la fonctionnalité souhaitée
3. Expliquez la valeur pédagogique ajoutée

### Soumettre des Modifications

1. Fork le repository
2. Créez une branch: `git checkout -b feature/ma-fonctionnalite`
3. Committez: `git commit -m "feat: ajout de..."`
4. Pushez: `git push origin feature/ma-fonctionnalite`
5. Ouvrez une Pull Request

## 📝 Guidelines

### Code

- **Application**: Suivre les conventions JavaScript/React
- **Kubernetes**: Utiliser les best practices K8s
- **Scripts**: Bash avec `set -e` et gestion d'erreurs
- **Terraform**: Suivre le style HashiCorp

### Documentation

- Écrire en français (cible: étudiants francophones)
- Inclure des exemples concrets
- Expliquer les concepts (pas seulement les commandes)
- Ajouter des emojis pour la lisibilité 🎓

### Commits

Format: `type: description`

Types:
- `feat`: Nouvelle fonctionnalité
- `fix`: Correction de bug
- `docs`: Documentation uniquement
- `refactor`: Refactoring sans changement de fonctionnalité
- `test`: Ajout/modification de tests
- `chore`: Maintenance (dépendances, etc.)

Exemples:
```
feat: add HPA configuration for production
fix: correct PostgreSQL connection string
docs: improve Phase 2 deployment guide
```

## 🧪 Tests

Avant de soumettre:

```bash
# Test local de l'application
cd app
docker-compose up
# Vérifier http://localhost

# Valider les manifests K8s
kubectl apply --dry-run=client -f kubernetes/base/

# Linter Terraform
terraform fmt -check infrastructure/terraform/
```

## 📚 Structure du Projet

```
kubernetes-lab/
├── app/              # Code application (Touch si nécessaire)
├── kubernetes/       # Manifests K8s (Touch fréquemment)
├── .github/          # CI/CD (Améliorer les workflows)
├── infrastructure/   # Terraform (Optimiser si possible)
├── docs/             # Documentation (Améliorer toujours!)
└── scripts/          # Utilitaires (Ajouter si utile)
```

## 🎓 Amélioration Pédagogique

Priorités:
1. Clarté de la documentation
2. Progression logique des exercices
3. Gestion d'erreurs et troubleshooting
4. Exemples concrets et variés

## ⚖️ Licence

En contribuant, vous acceptez que vos contributions soient sous la même licence que le projet (MIT).

## 🙏 Remerciements

Les contributions sont grandement appréciées! Chaque amélioration aide des étudiants à mieux comprendre Kubernetes et DevOps.

---

**Des questions?** Ouvrez une issue de type `question`.
