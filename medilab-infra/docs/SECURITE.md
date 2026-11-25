# Sécurité medilab

## Les secrets et où ils vivent 

Secret   

1 - Mot de passe applicatif    
2 - Mot de passe pour la CI    
3 - Identifiants AWS du lab    

Où il vit

1 - Parameter Store, `/medilab/<env>/db_password`, en SecureString (un chemin par environnement)     
2 - secret GitHub `DB_PASSWORD`     
3 - secrets GitHub `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`     

Qui le lit 

1 - l'instance au démarrage, avec son profil IAM     
2 - le workflow, via `TF_VAR_db_password`      
3 - les workflows uniquement      

Le mot de passe n'est jamais dans le code, le state, le user_data, l'historique Git ni les logs de CI.
En local, on le tape avec `read -rsp` : il ne s'affiche pas et ne part pas dans l'historique du shell.

## Preuves de fuite constatées

Nous avons d'abord reproduit la fuite avec une valeur de test, sans rien commiter, pour voir où le secret se retrouve.

### 1. Dans le code
Commande : `git grep -n --untracked 'medifuite-cli'`
Résultat : <les lignes trouvées, ex. envs/dev/variables.tf:NN et envs/dev/bootstrap.sh:NN>
Ce que ça montre : une variable avec un `default` met le secret directement dans le code.

### 2. Dans le state
Commande : `terraform state pull | grep -c 'medifuite-cli'`
Résultat : <le nombre affiché>
Ce que ça montre : `SecureString` chiffre chez AWS, mais avec `value` la valeur reste en clair dans le tfstate, donc dans le bucket.

### 3. Dans le user_data
Commande : `aws ec2 describe-launch-template-versions ... | base64 -d | grep 'medifuite-cli'`
Résultat : `DB_PASSWORD=medifuite-cli`
Ce que ça montre : le user_data est juste encodé en base64, pas chiffré. N'importe qui qui peut décrire une instance peut le lire.

## Écriture seule

`value_wo` n'est jamais gardé dans le state, donc Terraform ne peut pas savoir si la valeur a changé.
`value_wo_version` est le seul signal : si on l'incrémente, Terraform renvoie une nouvelle valeur à AWS (rotation).
Vérif : `terraform state pull | grep -c` donne 0 pour l'ancienne et pour la nouvelle valeur.

## La valeur qui a fui a-t-elle disparu d'AWS ?

Non. L'ancienne valeur est encore dans :
- les anciennes versions du state, gardées par le versionnement du bucket (activé en S01) 
- les anciennes versions du Launch Template, leur user_data la contient toujours

C'est pour ça qu'une valeur qui a fui, on la change. On ne peut pas être sûr de l'effacer partout.

## Limite assumée : Learner Lab

Ce que nous avons constaté c'est qu'une instance dev arrive à lire `/medilab/prod/db_password` (paramètre factice créé pour le test, supprimé ensuite).
Pourquoi : le Launch Template utilise `LabInstanceProfile` (rôle `LabRole`), imposé par le lab et beaucoup trop large. Dans le lab, on ne peut pas créer de rôle IAM.
Hors lab : avec le rôle de `iam_compte_classique.tf.exemple`, cette lecture échouerait en `AccessDeniedException`.

La politique que l'instance devrait avoir :
- action : `ssm:GetParameter` uniquement 
- ressource : `arn:aws:ssm:us-east-1:<compte>:parameter/medilab/dev/*` (le numéro de compte vient d'une data source, pas écrit en dur) 
- jamais `Resource = "*"`

## Security Groups

- ALB : port 80 ouvert à Internet, c'est le seul point d'entrée
- Instances : port 80 accepté **uniquement depuis le SG de l'ALB**, par référence et pas par CIDR
- Aucun port SSH ouvert sur les instances. Pour vérifier une instance, j'utilise Session Manager
- IMDSv2 exigé sur le Launch Template

## Résultats checkov

Scan : `checkov -d envs/dev --framework terraform --compact`, environ 15 résultats.

Corrigés :
- CKV_AWS_79 : IMDSv2 exigé (`metadata_options { http_tokens = "required" }` sur le Launch Template)
- CKV_AWS_131 : `drop_invalid_header_fields = true` sur l'ALB

Documenté, pas corrigé :
- CKV_AWS_2 (listener en HTTP) : pas de certificat ni de domaine dans le Learner Lab. Le skip est justifié directement dans le code

Pas corrigés, volontairement :
- CKV_AWS_150 : la protection contre la suppression bloquerait le destroy de fin de séance
- CKV_AWS_23 : ajouter une description à un Security Group existant le remplacerait

## Dérives traitées

- Règle : port 8080 ouvert à `0.0.0.0/0` sur le SG des instances dev, ajouté à la main en dehors de Terraform
- Décision : le code a raison. J'ai fait `terraform apply`, ça a refermé le port, et le plan est revenu vide
- Pourquoi : seul l'ALB doit joindre les instances. Si le besoin était réel, la règle irait dans le code avec une source restreinte, jamais `0.0.0.0/0`

## CI : OIDC contre secrets du lab

- Hors lab (OIDC) : aucun secret stocké. GitHub donne un jeton signé à chaque run, AWS délivre des identifiants valables une heure
- La condition `sub` (`repo:Daddiie/projet_terraform_clir:*`) fait que seuls les workflows de ce dépôt peuvent prendre le rôle. Un autre dépôt est refusé
- Dans le lab : impossible de créer le fournisseur OIDC ni le rôle. J'utilise donc les identifiants de session du lab en secrets du dépôt. Ils durent 4 h et je les recopie à chaque Start Lab avec `scripts/ci-secrets.sh` Ça reste un secret stocké, c'est moins bien qu'OIDC.
- Le modèle OIDC est écrit dans `ci_oidc_compte_classique.tf.exemple`, que Terraform ne lit pas

## Ce que montrent les logs publics de la CI

Les logs publics affichent l'ID du compte AWS (dans les ARN), `ADMIN_CIDR` et le nom DNS de l'ALB. Ce ne sont pas des secrets : sans identifiants, ils ne donnent accès à rien. Les vrais secrets sont masqués par GitHub (`***`)

## Hygiène Git

- `.gitignore` jamais allégé : `*.tfstate`, `*.tfvars`, `*.pem`, `.env`, inventaires générés.
- Vérif : `git log --all -S '<valeur de test>'` et `git grep` ne trouvent rien.
- Aucune valeur de mot de passe n'est recopiée dans la doc.