# Plateforme CEDILLE

Code Terraform pour configurer GitHub, Omni et plus...

## Déploiements sur main

Les PR OpenTofu vérifient le format et la configuration sans accéder à
l'état distant. Vérifier les changements de droits dans la PR. Une fusion
qui modifie `terraform/` déclenche le plan et son application sur le même
runner. Aucun plan n'est publié. Une modification des fichiers
`omni/*.acl.yaml` déclenche la synchronisation des permissions.

Restreindre les environnements GitHub suivants à la branche `main` et
retirer les copies des secrets accessibles aux PR. Vérifier également les
secrets d'organisation hérités par le dépôt.

| Environnement | Configuration |
| --- | --- |
| `opentofu-production` | `GH_APP_PEM` et `KUBECONFIG` ou, pour générer le kubeconfig, `OMNI_SERVICE_ACCOUNT_KEY` et la variable `OMNI_ENDPOINT` |
| `omni-production` | `OMNI_SERVICE_ACCOUNT_KEY` et la variable `OMNI_ENDPOINT` |
| `club-render-production` | `GH_APP_PEM` pour générer la PR des clubs dans `k8s-shared` |

Utiliser des identités distinctes avec les droits nécessaires à chaque
traitement. Les variables `GH_APP_ID` et `GH_INSTALL_ID` remplacent les
identifiants par défaut du workflow OpenTofu. Le rendu des clubs utilise
`GH_APP_ID`.

Sur `main`, le lancement manuel d'OpenTofu ou d'Omni vérifie par défaut
le plan ou les règles fusionnées. Cocher `apply` uniquement pour appliquer
les changements en attente. Après une pause, contrôler les règles générées
avant de relancer explicitement la synchronisation Omni.

## Configuration des clubs

Les définitions des clubs et leurs accès transverses (Nextcloud, Authentik,
Forgejo, Matomo) vivent dans [`clubs/`](./clubs/README.md).

Le workflow `Render club configuration` valide ces fichiers et génère les
artefacts consommés par `k8s-shared`. Ne pas modifier directement les fichiers
générés dans `k8s-shared`.

## RBAC Kubernetes et comptes Omni

Le niveau d'accès Kubernetes vient des groupes d'impersonation déclarés dans
les ACL (`kubernetes.impersonate.groups`), pas du nom du rôle Omni. Voir
[`k8s-base/common/rbac/README.md`](https://github.com/ClubCedille/k8s-base/blob/master/common/rbac/README.md)
pour le modèle complet et les groupes `cedille-reader` / `cedille-operator`.

Un rôle Omni `Operator` ou `Admin` ajoute automatiquement le groupe Kubernetes
`system:masters` (cluster-admin) sur tous les clusters, et RBAC ne peut pas le
retirer. Pour donner un accès operator sans faire la personne Omni Operator,
utiliser `cluster_role = "Reader"` et
`kubernetes_groups = ["cedille-operator"]` (voir
`terraform/examples/rbac-poc.tf.example`).

La variable `cluster_name` vaut maintenant `k8s-shared` par défaut et refuse un
nom qui ne commence pas par `k8s-`, pour éviter l'ancien `cedille-cluster` qui
n'existe plus (les règles ACL ne matchaient alors aucun cluster).

Chaque ACL générée contient aussi un bloc `spec.tests` : `omnictl apply`
vérifie que l'utilisateur obtient bien le rôle et les groupes Kubernetes
attendus, et rejette la politique si le résultat diffère.
