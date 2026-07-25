# monitoring-stack

Stack de monitoring (Prometheus, Grafana, Alertmanager, Node Exporter, cAdvisor) déployée entièrement en Infra as Code : **Terraform** provisionne la VM cible, **Ansible** installe Docker et déploie la stack.

## Architecture

```
┌─────────────────────┐        ┌──────────────────────────────────────┐
│   VM de contrôle     │        │        VM monitoring (Proxmox)       │
│   (Debian, Terraform │  SSH   │                                       │
│   + Ansible)         │──────▶ │  Docker Compose :                    │
│                      │        │   - Prometheus   (9090)              │
└─────────────────────┘        │   - Node Exporter (9100)             │
                                │   - cAdvisor      (8080)             │
                                │   - Grafana       (3000)             │
                                │   - Alertmanager  (9093)             │
                                └──────────────────────────────────────┘
```

- **Terraform** clone un template cloud-init Debian 12 préparé sur Proxmox (provider `bpg/proxmox`)
- **Ansible** installe Docker, puis déploie la stack via un `docker-compose.yml`
- **Grafana** est connecté à Prometheus, avec un dashboard construit sur-mesure (voir plus bas)

## Prérequis

- Un hyperviseur Proxmox VE avec un template cloud-init Debian 12 déjà créé (voir section Template)
- Terraform >= 1.5.0
- Ansible + la collection `community.docker` (`ansible-galaxy collection install community.docker`)
- Une clé SSH dédiée injectée dans le template

## Structure du repo

```
monitoring-stack/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   └── outputs.tf
├── terraform-oracle-reference/     # référence théorique (non déployée), provider OCI
├── ansible/
│   ├── ansible.cfg
│   ├── inventory.yml
│   ├── playbook.yml
│   ├── files/monitoring/
│   │   ├── docker-compose.yml
│   │   ├── prometheus/prometheus.yml
│   │   └── alertmanager/alertmanager.yml
│   └── roles/
│       ├── docker/tasks/main.yml
│       └── monitoring_stack/tasks/main.yml
└── README.md
```

## Déploiement

### 1. Provisionner la VM avec Terraform

```bash
cd terraform/
cp terraform.tfvars.example terraform.tfvars
# renseigner proxmox_endpoint, proxmox_api_token, proxmox_node, proxmox_storage...

terraform init
terraform plan
terraform apply
```

### 2. Déployer la stack avec Ansible

```bash
cd ../ansible/
# adapter inventory.yml avec l'IP obtenue après le terraform apply

ansible-playbook playbook.yml
```

### 3. Accéder aux services

- Grafana : `http://<ip_vm>:3000` (login par défaut `admin`/`admin`, à changer au premier login)
- Prometheus : `http://<ip_vm>:9090`

## Dashboard Grafana

Un dashboard "vue essentielle" a été construit sur-mesure plutôt que d'importer un dashboard généraliste (souvent trop chargé pour être exploitable au quotidien). Il regroupe 5 panels clés :

- CPU utilisé (%)
- RAM utilisée (%)
- Disque utilisé (%)
- Trafic réseau (in/out)
- Statut serveur (UP/DOWN)

<img width="1544" height="685" alt="Capture d&#39;écran 2026-07-25 210415" src="https://github.com/user-attachments/assets/d7a8bf43-ab94-46aa-9b16-9e644f7abc96" />

## Problèmes rencontrés et solutions

Ce projet a été l'occasion de rencontrer (et résoudre) plusieurs erreurs classiques en provisioning Proxmox :

| Erreur | Cause | Solution |
|---|---|---|
| `hostname lookup 'pve' failed` | Le node Proxmox ne s'appelle pas forcément `pve` | Vérifier le vrai nom du node (`hostname` sur le Proxmox) et l'utiliser dans `terraform.tfvars` |
| `Permission check failed (Datastore.AllocateSpace)` | Le rôle attaché au token API ne couvrait pas les droits sur le stockage | Ajouter une permission sur `/storage/<storage>` avec le rôle `PVEDatastoreUser` |
| `Permission check failed (SDN.Use)` | Permission réseau SDN manquante pour le bridge utilisé | Ajouter une permission sur `/sdn/zones/.../vmbr0` |
| Console VM inaccessible (série et VGA) | Rendu console capricieux, sans lien avec le boot réel | Vérifier via `qm status --verbose` (trafic réseau présent = VM opérationnelle) puis se connecter directement en SSH |
| `Permission denied (publickey)` en SSH | Tentative de connexion depuis la mauvaise machine (Proxmox au lieu de la VM de contrôle), ou sans préciser la bonne clé | Se connecter depuis la VM de contrôle avec `-i ~/.ssh/<clé_dédiée>`, ou déclarer un alias dans `~/.ssh/config` |


## Stack technique

Terraform · Ansible · Docker · Prometheus · Grafana · Alertmanager · Node Exporter · cAdvisor · Proxmox VE
