# Pipeline d’analyse de variants somatiques à partir d’ADN libre circulant (cfDNA) avec UMI

## Description

Ce projet correspond au développement d’un **pipeline d’analyse de variants somatiques à partir de données de cfDNA (ADN libre circulant) marquées par UMI**, conçu dans un cadre personnel.

Le pipeline intègre la **gestion des UMI** et la **génération de reads consensus** afin de réduire les erreurs de séquençage et de PCR.  

Implémenté avec **Nextflow** et utilisant **Docker**, il automatise l’ensemble des étapes, depuis le contrôle qualité des données brutes jusqu’à l’annotation des variants, et produit un **rapport synthétique orienté interprétation clinique**.


## Pré-requis sur les données d’entrée (UMI)

**Important :**

Le pipeline **suppose que les UMI ont déjà été extraites** et sont **intégrées dans l’en-tête des reads** 

---

## Objectifs du pipeline

- Automatiser une analyse de variants somatiques sur cfDNA UMI-taggué  
- Réduire le bruit technique via la génération de reads consensus  
- Fournir un rapport d’annotation clair mettant en avant les informations cliniquement pertinentes  
- Explorer les bonnes pratiques de développement de workflows en bioinformatique (Nextflow, Docker)

---

## Étapes principales du workflow

Le pipeline couvre les étapes suivantes :

1. **Contrôle qualité des reads**  
   Évaluation de la qualité des données de séquençage.

2. **Trimming et filtrage**  
   Suppression des adaptateurs et des bases de faible qualité.

3. **Alignement sur le génome de référence**  
   Alignement des reads sur le génome humain (GRCh38).

4. **Traitement UMI et génération de reads consensus**  
   Regroupement des reads par UMI et construction de séquences consensus afin de réduire les erreurs de séquençage et de PCR.

5. **Appel de variants somatiques**  
   Détection de variants nucléotidiques simples (SNV) à partir des reads consensus.

6. **Annotation des variants**  
   Annotation fonctionnelle et clinique à l’aide de bases de données publiques.

---

## Rapport de sortie

Le pipeline génère un **rapport d’annotation des variants** mettant en avant les informations essentielles pour l’interprétation clinique, notamment :

- **CHROM / POS / REF / ALT** : position chromosomique et changement nucléotidique  
- **SYMBOL / Gene** : gène concerné  
- **Feature / Consequence / IMPACT** : type de variant et impact fonctionnel  
- **HGVSc / HGVSp** : description codante et protéique du variant  
- **ClinVar_SIG** : annotation clinique issue de la base ClinVar  
- **gnomAD_AF** : fréquence allélique en population selon gnomAD

Voici un exemple de rapport généré :  

![Exemple de rapport](docs/example_report.png)

---

## Environnements d’exécution

Le pipeline repose sur des **conteneurs Docker**, permettant d’exécuter les outils bioinformatiques dans un environnement logiciel cohérent.  

Les principaux outils (fastp, FastQC, BWA, fgbio/UMI-tools, Mutect2, VEP) sont exécutés via des conteneurs définis au niveau des processus Nextflow.

---

## Prérequis système

Les seuls prérequis nécessaires sur la machine hôte sont :

- Linux  
- Java (≥ 11)  
- Nextflow  
- Docker  

---

## Ressources et bases de données requises

Les **données et bases de référence ne sont pas incluses dans les conteneurs** et doivent être fournies par l’utilisateur via un fichier de paramètres.

- Données FASTQ (cfDNA UMI-taggué)  
- Génome de référence humain (FASTA, GRCh38)  
- Cache Ensembl VEP  
- Base de données ClinVar (VCF + index)  
- Base de données gnomAD (VCF + index)

---

## Paramétrage

Un exemple de fichier de paramètres est fourni dans : params/example.yml

Exécution du pipeline

Après avoir adapté le fichier de paramètres :

nextflow run main.nf -params-file params/example.yml

## Perspectives

Le pipeline est encore en cours de développement, et des améliorations seront progressivement intégrées dans les versions futures.

Je serais ravi que toute personne intéressée essaie le pipeline et me fasse part de ses retours.
En cas de problème ou d’erreur rencontrée : saad_didouz@outlook.fr

Auteur

Saad Didouz
GitHub : artoriusGWYN