# RIL Sport

Application de gestion sportive — RIL Sport.

---

## 📌 Suivi des Tâches et Projet

Le suivi des développements, bugs et évolutions est centralisé sur GitHub :
- 📋 **[Tableau GitHub Project](https://github.com/users/blazn-net/projects/2)** *(Vues Table & Kanban interactif)*
- 🏷️ **[GitHub Issues](https://github.com/blazn-net/rilsport/issues)** *(Liste des tickets et sous-tâches)*

---

## 🚀 Commandes Utiles & Mémo

### Synchronisation Git (Push)

- **Push simultané (GitHub + Bitbucket)** :
  ```bash
  git push
  ```
  *(Une seule commande synchronise automatiquement les deux dépôts à la fois).*

### Base de données

- **Installer sur une base vierge** (production par exemple) : exécuter `database/install.sql`, seul, sur une base PostgreSQL vide en UTF-8. Il contient tous les modules, sans les données de test. Il refuse de s'exécuter si l'application est déjà installée.
  ```bash
  psql -v ON_ERROR_STOP=1 -d ma_base -f database/install.sql
  ```
  Changer ensuite les mots de passe des comptes par défaut avant d'ouvrir le site.
- **Mettre à jour une base existante** : relancer les scripts des modules, dans l'ordre `lang`, `system`, `user`, `zone`, `main`, `sport`.
- **Régénérer `install.sql`** après toute modification d'un script de module :
  ```bash
  php database/build_install.php
  ```

### Assistant IA (Antigravity)

- **Mémorisation de règles** : tapez `/learn` dans le chat de l'assistant après une correction ou une nouvelle décision de conception pour l'ancrer durablement dans les règles d'agents (`.agents/AGENTS.md`).

---

## 📚 Documentation

- [Règles d'architecture](doc/architecture_rules.md)
- [Règles de base de données](doc/database_rules.md)
- [Conventions de nommage](doc/naming_conventions.md)

