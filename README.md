# Supabase Self-Hosted on Clever Cloud

Infrastructure-as-Code pour déployer Supabase self-hosted sur Clever Cloud avec OpenTofu.

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CLEVER CLOUD INFRASTRUCTURE                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌──────────────┐                                                    │
│  │    KONG      │ ─────────────────────────────────────────────┐    │
│  │ API Gateway  │    Routes:                                    │    │
│  │   (Docker)   │    /rest/v1/*  → PostgREST (key-auth)        │    │
│  │              │    /auth/v1/*  → GoTrue (key-auth)           │    │
│  │  Port: 8080  │    /realtime/* → Realtime (key-auth)         │    │
│  │              │    /storage/*  → Storage (no auth)            │    │
│  │              │    /pg/*       → pg-meta (key-auth admin)     │    │
│  │              │    /*          → Studio (basic-auth)          │    │
│  └──────────────┘                                                    │
│         │                                                            │
│         ▼                                                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐               │
│  │   GOTRUE     │  │  POSTGREST   │  │   REALTIME   │               │
│  │    Auth      │  │   REST API   │  │  WebSocket   │               │
│  │   (Docker)   │  │   (Docker)   │  │   (Docker)   │               │
│  └──────────────┘  └──────────────┘  └──────────────┘               │
│         │                 │                  │                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐               │
│  │   STORAGE    │  │   PG-META    │  │   STUDIO     │               │
│  │  File API    │  │  DB Admin    │  │  Dashboard   │               │
│  │   (Docker)   │  │   (Docker)   │  │   (Docker)   │               │
│  └──────────────┘  └──────────────┘  └──────────────┘               │
│         │                 │                  │                       │
│         └─────────────────┴──────────────────┘                       │
│                           │                                          │
│                           ▼                                          │
│               ┌──────────────────────┐                              │
│               │     POSTGRESQL       │                              │
│               │   Clever Cloud       │                              │
│               │   Addon Managed      │                              │
│               │   (Port: 7303)       │                              │
│               └──────────────────────┘                              │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                      CELLAR (S3)                              │   │
│  │                    Object Storage                             │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

## Accès au Studio

Le dashboard Supabase Studio est protégé par Basic Auth via Kong :

- **URL** : `https://<kong-url>/`
- **Username** : Défini par `studio_username` (default: `admin`)
- **Password** : Défini par `studio_password`

Les routes API (`/rest/v1/`, `/auth/v1/`, etc.) utilisent l'authentification par clé API (header `apikey`).

## Prérequis

- [OpenTofu](https://opentofu.org/) >= 1.6.0
- [Clever Cloud CLI](https://www.clever-cloud.com/doc/clever-tools/getting_started/)
- Compte Clever Cloud avec credentials OAuth1
- Git repository pour héberger les Dockerfiles
- Addon PostgreSQL Clever Cloud (voir section ci-dessous)

## Prérequis PostgreSQL (Addon Clever Cloud)

Supabase nécessite un addon PostgreSQL Clever Cloud avec une configuration spécifique. **Ces modifications doivent être demandées au support Clever Cloud.**

### Extensions requises

| Extension | Criticité | Usage |
|-----------|-----------|-------|
| `uuid-ossp` | CRITIQUE | Génération UUID (disponible par défaut) |
| `pgcrypto` | CRITIQUE | Cryptographie (disponible par défaut) |
| `pgjwt` | CRITIQUE | Génération/validation JWT pour l'authentification |
| `pgsodium` | CRITIQUE | Chiffrement Vault et secrets |
| `pg_graphql` | CRITIQUE | API GraphQL native |
| `wal2json` | CRITIQUE | Realtime replication (changements en temps réel) |
| `pg_net` | IMPORTANT | Webhooks HTTP depuis PostgreSQL |
| `vector` (pgvector) | OPTIONNEL | Recherche vectorielle / embeddings IA |
| `pg_stat_statements` | OPTIONNEL | Monitoring des requêtes |

### Droits utilisateur requis

L'utilisateur PostgreSQL fourni par Clever Cloud doit avoir les attributs suivants :

```sql
-- Droits requis sur l'utilisateur addon
SUPERUSER          -- Requis pour créer les rôles et extensions
CREATEROLE         -- Création des rôles Supabase (anon, authenticated, service_role)
CREATEDB           -- Création de bases de données (optionnel)
REPLICATION        -- Pour les slots de réplication (Realtime)
```

### Configuration WAL

```sql
-- Requis pour Realtime (réplication logique)
ALTER SYSTEM SET wal_level = 'logical';
-- Redémarrage addon requis après cette modification
```

### Configuration pgsodium

```sql
-- Dans postgresql.auto.conf (via ALTER SYSTEM)
ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements, wal2json, pg_net, pgsodium';
ALTER SYSTEM SET pgsodium.enable_event_trigger = 'on';
-- Redémarrage addon requis
```

### Rôles Supabase à créer

Une fois les droits obtenus, les rôles suivants sont créés par les scripts d'initialisation :

```sql
-- Rôles Supabase
CREATE ROLE anon NOLOGIN NOINHERIT;
CREATE ROLE authenticated NOLOGIN NOINHERIT;
CREATE ROLE service_role NOLOGIN NOINHERIT BYPASSRLS;
CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD 'your-password';
CREATE ROLE supabase_admin NOINHERIT BYPASSRLS;

-- Grants
GRANT anon, authenticated, service_role TO authenticator;
GRANT ALL ON DATABASE <dbname> TO supabase_admin;
```

### Demande au support Clever Cloud

Lors de la création de l'addon PostgreSQL, contacter le support avec :

```
Objet: Configuration PostgreSQL pour Supabase self-hosted

Demandes:
1. Attribuer SUPERUSER et CREATEROLE à l'utilisateur addon
2. Installer les extensions: pgjwt, pgsodium, pg_graphql, wal2json, pg_net
3. Configurer wal_level = 'logical'
4. Ajouter à shared_preload_libraries: wal2json, pg_net, pgsodium
5. Configurer pgsodium.enable_event_trigger = 'on'
6. Redémarrer l'addon après configuration

Addon ID: <votre-addon-id>
```

### Port non standard

**ATTENTION** : L'addon PostgreSQL Clever Cloud utilise un port non standard (ex: 7303).
Tous les services doivent être configurés avec ce port dans leur connection string.

## Quick Start

### 1. Configurer les credentials Clever Cloud

```bash
# Via variables d'environnement
export CLEVERCLOUD_TOKEN="votre-token"
export CLEVERCLOUD_SECRET="votre-secret"

# Ou via clever-tools
clever login
```

### 2. Générer les secrets

```bash
./scripts/generate-secrets.sh > secrets.txt
```

### 3. Créer le fichier de configuration

```bash
cp terraform.tfvars.example terraform.tfvars
# Éditer terraform.tfvars avec vos valeurs
```

### 4. Déployer l'infrastructure

```bash
tofu init
tofu plan
tofu apply
```

### 5. Initialiser la base de données

Après le déploiement de l'infrastructure, exécuter les scripts SQL d'initialisation dans l'ordre :

```bash
# Récupérer les infos de connexion
DB_HOST=$(tofu output -raw postgres_host)
DB_PORT=$(tofu output -raw postgres_port)
DB_NAME=$(tofu output -raw postgres_database)
DB_USER=$(tofu output -raw postgres_user)
DB_PASS=$(tofu output -raw postgres_password)

# Exécuter les scripts dans l'ordre
for script in 00-pre-setup.sql 00-initial-schema.sql 01-auth-schema.sql \
              02-storage-schema.sql 03-post-setup.sql 04-mfa-types.sql \
              05-realtime-schema.sql 06-graphql-setup.sql; do
  echo "Executing $script..."
  PGPASSWORD=$DB_PASS psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME \
    -f scripts/$script
done
```

**Scripts SQL (ordre d'exécution) :**

| Script | Description |
|--------|-------------|
| `00-pre-setup.sql` | Configuration préalable (extensions, rôles de base) |
| `00-initial-schema.sql` | Schéma initial Supabase |
| `01-auth-schema.sql` | Schéma auth (GoTrue) |
| `02-storage-schema.sql` | Schéma storage |
| `03-post-setup.sql` | Configuration post-installation |
| `04-mfa-types.sql` | Types MFA pour authentification |
| `05-realtime-schema.sql` | Schéma realtime |
| `06-graphql-setup.sql` | Configuration GraphQL (graphql_public) |

### 6. Vérifier le déploiement

```bash
./scripts/smoke-test.sh $(tofu output -raw supabase_url) $(tofu output -raw supabase_anon_key)
```

## Configuration

### Variables Requises

| Variable | Description |
|----------|-------------|
| `organisation` | ID organisation Clever Cloud |
| `site_url` | URL de votre application frontend |
| `api_external_url` | URL publique de l'API Supabase |
| `anon_key` | Clé JWT anonyme (générer avec script) |
| `service_role_key` | Clé JWT service role (générer avec script) |

### Variables Optionnelles

| Variable | Default | Description |
|----------|---------|-------------|
| `environment` | `production` | Nom de l'environnement |
| `region` | `par` | Région Clever Cloud |
| `enable_storage` | `true` | Activer Storage API |
| `enable_studio` | `false` | Activer Studio Dashboard |
| `disable_signup` | `false` | Désactiver les inscriptions |

### Configuration SMTP

Pour activer l'authentification par email :

```hcl
smtp_host = "smtp.example.com"
smtp_port = 587
smtp_user = "noreply@example.com"
smtp_pass = "password"
```

### Sizing des Instances

```hcl
flavors = {
  postgresql = "M"   # 2GB RAM minimum recommandé
  kong       = "XS"  # 512MB
  gotrue     = "XS"  # 512MB
  postgrest  = "XS"  # 512MB
  realtime   = "S"   # 1GB (Elixir/BEAM)
  supavisor  = "XS"  # 512MB
  storage    = "XS"  # 512MB
}
```

## Structure des Fichiers

```
infrastructure/
├── main.tf                 # Configuration principale
├── variables.tf            # Variables d'entrée
├── outputs.tf              # Outputs
├── secrets.tf              # Génération secrets
├── terraform.tfvars.example
├── modules/
│   ├── config/             # Cellar S3
│   ├── postgresql/         # Addon PostgreSQL Clever Cloud
│   ├── kong/               # API Gateway
│   ├── gotrue/             # Auth
│   ├── postgrest/          # REST API
│   ├── realtime/           # WebSocket
│   ├── supavisor/          # Connection pooler
│   ├── storage/            # File storage
│   ├── studio/             # Dashboard Supabase
│   └── pg-meta/            # PostgreSQL metadata API
├── docker/                 # Dockerfiles personnalisés
│   ├── kong/
│   │   ├── Dockerfile
│   │   ├── kong.yml        # Configuration déclarative Kong
│   │   └── docker-entrypoint.sh
│   ├── gotrue/
│   ├── postgrest/
│   ├── realtime/
│   ├── supavisor/
│   ├── storage/
│   ├── studio/
│   └── pg-meta/
└── scripts/
    ├── generate-secrets.sh # Génération des secrets JWT
    └── *.sql               # Scripts initialisation DB
```

## Dockerfiles

Les Dockerfiles doivent être hébergés dans un repository Git accessible par Clever Cloud.

### Option 1 : Repository dédié

Créer un repository contenant le dossier `docker/` et configurer chaque module avec l'URL du repository.

### Option 2 : Registry Docker privé

```hcl
docker_registry          = "registry.example.com"
docker_registry_user     = "username"
docker_registry_password = "password"
```

## Coût Estimé

> **Note** : Les prix sont indicatifs et peuvent varier. Consultez le [calculateur Clever Cloud](https://www.clever.cloud/pricing/) pour les tarifs actuels.

| Service | Flavor | RAM | Coût/mois |
|---------|--------|-----|-----------|
| PostgreSQL Addon | Small Space | 1 GB | ~15€ |
| Kong | XS | 1 GB | ~16€ |
| GoTrue | XS | 1 GB | ~16€ |
| PostgREST | XS | 1 GB | ~16€ |
| Realtime | XS | 1 GB | ~16€ |
| Supavisor | XS | 1 GB | ~16€ |
| Storage | XS | 1 GB | ~16€ |
| Studio | XS | 1 GB | ~16€ |
| pg-meta | XS | 1 GB | ~16€ |
| Cellar (S3) | - | 100 GB | ~5€ |
| **Total** | | | **~150€/mois** |

*Tarifs basés sur XS (1 vCPU, 1 GB RAM) ≈ 16€/mois*

> **Note Realtime** : XS (1 GB) supporte ~1 000-3 000 connexions WebSocket simultanées. Passer en S (2 GB, ~27€) si besoin de plus de capacité.

## Maintenance

### Mise à jour des images

1. Mettre à jour les versions dans les Dockerfiles
2. Push vers le repository Git
3. Redéployer via Clever Cloud console ou CLI

### Backup PostgreSQL

Utiliser `pg_dump` via connexion SSH ou configurer des backups automatiques via Clever Cloud.

### Monitoring

- Logs disponibles dans Clever Cloud console
- Métriques via Clever Cloud dashboard
- Healthchecks configurés sur chaque service

## Troubleshooting

### Service ne démarre pas

1. Vérifier les logs : `clever logs --app <app-id>`
2. Vérifier les variables d'environnement
3. Vérifier la connexion à PostgreSQL

### Erreurs de connexion inter-services

1. Vérifier que les services sont dans le même Network Group
2. Vérifier les URLs internes dans les variables d'environnement

### Realtime ne fonctionne pas

1. Vérifier que le slot de réplication existe
2. Vérifier les logs pour les erreurs WAL

## Utilisation API (N8N, applications externes)

Les routes API sont accessibles via l'URL Kong avec le header `apikey` :

```bash
# Exemple avec curl
curl -X GET "https://<kong-url>/rest/v1/users" \
  -H "apikey: <service_role_key>" \
  -H "Authorization: Bearer <service_role_key>"

# Pour N8N ou autres outils
# - Host: https://<kong-url>
# - Header: apikey = <service_role_key> ou <anon_key>
```

**Routes disponibles** :
- `/rest/v1/*` - API REST (PostgREST)
- `/graphql/v1` - API GraphQL (via PostgREST + pg_graphql)
- `/auth/v1/*` - Authentification (GoTrue)
- `/realtime/v1/*` - WebSocket
- `/storage/v1/*` - Fichiers (Storage gère sa propre auth)
- `/functions/v1/*` - Edge Functions (Deno)
- `/pg/*` - Metadata DB (admin uniquement)

## Ressources

- [Supabase Self-Hosting Docs](https://supabase.com/docs/guides/self-hosting)
- [Clever Cloud Documentation](https://www.clever-cloud.com/developers/doc/)
- [OpenTofu Documentation](https://opentofu.org/docs/)
- [Clever Cloud Terraform Provider](https://registry.terraform.io/providers/CleverCloud/clevercloud/latest)
