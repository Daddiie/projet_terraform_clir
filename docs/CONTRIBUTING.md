# Conventions d'équipe : Projet MediLab

- Compte porteur AWS : Learner Lab de Camille (us-east-1), suppléant AWS : Lounick (ou Isaac, Robin).
- Bucket S3 de state : medilab-tfstate-cli (versionné et chiffré, verrouillage natif use_lockfile = true; dynamodb_table est déprécié et non utilisé).
- Équipe & identité Git : Camille (Référente Git & AWS), Lounick (Sécurité & Dérive), Isaac (Module & Réseau) et Robin (CI/CD & GitHub Actions), chaque membre commite depuis son poste sous son propre git config user.name et user.email.
- Branches : une branche par changement, jamais de push direct sur main ni de fork.
- Pull Requests : toute modification passe par une PR relue et approuvée par un autre membre avant le merge sur main.
- Tags : un tag par version de module (v1.0.0, v1.1.0…) et le tag de gel final rendu-final posé avant la date limite.
- .gitignore non négociable : aucun fichier *.tfstate*, *.tfvars, *.pem, .env, .terraform/ ou inventaire généré n'est jamais commité.
- Verrou du state : ne jamais lancer terraform force-unlock sans avoir vérifié avec l'équipe qu'aucune opération n'est en cours.
- Hygiène des coûts : terraform destroy systématique (ou stop-evening.sh hors ALB/ASG) avant de quitter chaque session de travail.