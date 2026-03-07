# Somatic Variant Calling Pipeline from Cell-Free DNA (cfDNA) with UMI

## Description

This project is a modular, reproducible **Nextflow (DSL2) pipeline for somatic variant detection from UMI-tagged cfDNA data**, developed as a personal project.

Cell-free DNA has a short half-life in circulation, typically a few hours, meaning variants detected in a plasma sample reflect the tumor state at the exact time of the blood draw. This makes cfDNA-based analysis one of the closest things we have to real-time tumor monitoring without invasive tissue biopsies, which is what motivated the focus of this project.

The pipeline integrates **UMI-based error suppression** and **molecular consensus read generation** to reduce sequencing and PCR artifacts, and covers the full workflow from raw FASTQ files to an annotated interactive clinical report.

---

## Input Data Requirements (UMI)

**Important:**

The pipeline assumes that UMIs have already been extracted and are embedded in the read headers of the input FASTQ files before the pipeline is run.

---

## Pipeline Objectives

- Automate somatic variant analysis on UMI-tagged cfDNA data
- Reduce technical noise through molecular consensus read generation
- Provide a clear annotation report highlighting clinically relevant information
- Implement correct Nextflow DSL2 channel handling to support multi-sample runs
- Follow bioinformatics workflow development best practices (Nextflow, Docker)

---

## Workflow Steps

1. **Quality Control**
   Read quality assessment using FastQC.

2. **Trimming and Filtering**
   Adapter removal and low-quality base filtering using fastp.

3. **First Alignment**
   Alignment of trimmed reads to the human reference genome (GRCh38) using BWA-MEM.

4. **UMI Processing and Consensus Read Generation**
   Mate fixing, UMI copying, read grouping by UMI, and molecular consensus calling using fgbio (SetMateInformation, CopyUmiFromReadName, GroupReadsByUmi, CallMolecularConsensusReads).

5. **Consensus Read Realignment**
   Consensus reads are converted back to FASTQ and realigned to the reference genome to correct alignment artifacts introduced during consensus calling.

6. **Read Group Metadata Addition**
   Read group tags are added using GATK AddOrReplaceReadGroups, with sample-specific identifiers to ensure correct Mutect2 tumor sample matching.

7. **Somatic Variant Calling**
   SNV detection from consensus BAM files using GATK Mutect2, followed by statistical post-filtering with FilterMutectCalls.

8. **Variant Annotation**
   Functional and clinical annotation using Ensembl VEP, integrating ClinVar for clinical significance and gnomAD for population allele frequency.

9. **Report Generation**
   Automated interactive HTML variant reports generated using bcftools and pandas.

---

## Output Report

The pipeline produces an interactive HTML variant annotation report containing:

- **CHROM / POS / REF / ALT**: chromosomal position and nucleotide change
- **SYMBOL / Gene**: affected gene
- **Feature / Consequence / IMPACT**: variant type and functional impact
- **HGVSc / HGVSp**: coding and protein-level variant description
- **ClinVar_SIG**: clinical annotation from ClinVar
- **gnomAD_AF**: population allele frequency from gnomAD

![Report example](docs/example_report.png)

---

## Execution Environment

The pipeline relies on **Docker containers** for all bioinformatics tools, ensuring a consistent and reproducible software environment. Singularity is also supported for HPC environments. Containers are defined at the process level in each Nextflow module.

---

## System Requirements

The only requirements on the host machine are:

- Linux
- Java (>= 11)
- Nextflow
- Docker

---

## Required Resources and Databases

The following reference data must be provided by the user via a parameters file. They are not included in the containers.

- FASTQ data (UMI-tagged cfDNA)
- Human reference genome (FASTA, GRCh38)
- Ensembl VEP cache
- ClinVar database (VCF + index)
- gnomAD database (VCF + index)

---

## Parameters

An example parameters file is provided at: `params/example.yml`

After adapting the parameters file to your paths:

```bash
nextflow run main.nf -params-file params/example.yml
```

---

## Roadmap

The pipeline is actively being developed. The next planned addition is a **Random Forest classifier** trained on GATK Mutect2 feature scores (AF, DP, TLOD, SOR) to distinguish true somatic variants from technical artifacts in a data-driven way, moving beyond hard threshold filtering.

Feedback and contributions are welcome. For any issues or questions: saad_didouz@outlook.fr

**Author:** Saad Didouz
**GitHub:** artoriusGWYN

---
---

# Pipeline d'analyse de variants somatiques a partir d'ADN libre circulant (cfDNA) avec UMI

## Description

Ce projet est un **pipeline Nextflow (DSL2) modulaire et reproductible pour la detection de variants somatiques a partir de donnees cfDNA marquees par UMI**, developpe dans un cadre personnel.

L'ADN libre circulant a une demi-vie courte dans la circulation sanguine, de l'ordre de quelques heures, ce qui signifie que les variants detectes dans un echantillon plasmatique refletent l'etat de la tumeur au moment exact du prelevement. Cela fait de l'analyse cfDNA l'une des approches les plus proches d'une surveillance tumorale en temps reel, sans biopsie tissulaire invasive. C'est cette dimension clinique qui a motive le choix de ce sujet.

Le pipeline integre la **suppression d'erreurs basee sur les UMI** et la **generation de reads consensus moleculaires** pour reduire les artefacts de sequencage et de PCR, et couvre l'ensemble du workflow depuis les fichiers FASTQ bruts jusqu'a un rapport clinique interactif annote.

---

## Prerequis sur les donnees d'entree (UMI)

**Important :**

Le pipeline suppose que les UMI ont deja ete extraites et sont integrees dans les en-tetes des reads des fichiers FASTQ d'entree avant l'execution du pipeline.

---

## Objectifs du pipeline

- Automatiser une analyse de variants somatiques sur des donnees cfDNA UMI-taguees
- Reduire le bruit technique via la generation de reads consensus moleculaires
- Fournir un rapport d'annotation clair mettant en avant les informations cliniquement pertinentes
- Implémenter une gestion correcte des canaux Nextflow DSL2 pour les analyses multi-echantillons
- Respecter les bonnes pratiques de developpement de workflows en bioinformatique (Nextflow, Docker)

---

## Etapes principales du workflow

1. **Controle qualite**
   Evaluation de la qualite des reads avec FastQC.

2. **Trimming et filtrage**
   Suppression des adaptateurs et des bases de faible qualite avec fastp.

3. **Premier alignement**
   Alignement des reads sur le genome de reference humain (GRCh38) avec BWA-MEM.

4. **Traitement UMI et generation de reads consensus**
   Correction des informations de paires, copie des UMI, groupement des reads par UMI et generation de sequences consensus avec fgbio (SetMateInformation, CopyUmiFromReadName, GroupReadsByUmi, CallMolecularConsensusReads).

5. **Realignement des reads consensus**
   Les reads consensus sont reconvertis en FASTQ et realignes sur le genome de reference afin de corriger les artefacts d'alignement introduits lors de la generation du consensus.

6. **Ajout des metadonnees de groupes de lecture**
   Les tags de groupe de lecture sont ajoutes avec GATK AddOrReplaceReadGroups, avec des identifiants specifiques a chaque echantillon pour assurer la correspondance correcte avec l'echantillon tumoral dans Mutect2.

7. **Appel de variants somatiques**
   Detection de SNV a partir des fichiers BAM consensus avec GATK Mutect2, suivi d'un filtrage statistique avec FilterMutectCalls.

8. **Annotation des variants**
   Annotation fonctionnelle et clinique avec Ensembl VEP, integrant ClinVar pour la signification clinique et gnomAD pour la frequence allelique en population.

9. **Generation du rapport**
   Rapports HTML interactifs generes automatiquement avec bcftools et pandas.

---

## Rapport de sortie

Le pipeline genere un rapport HTML interactif d'annotation des variants contenant :

- **CHROM / POS / REF / ALT** : position chromosomique et changement nucleotidique
- **SYMBOL / Gene** : gene concerne
- **Feature / Consequence / IMPACT** : type de variant et impact fonctionnel
- **HGVSc / HGVSp** : description codante et proteique du variant
- **ClinVar_SIG** : annotation clinique issue de ClinVar
- **gnomAD_AF** : frequence allelique en population selon gnomAD

![Exemple de rapport](docs/example_report.png)

---

## Environnement d'execution

Le pipeline repose sur des **conteneurs Docker** pour tous les outils bioinformatiques, garantissant un environnement logiciel coherent et reproductible. Singularity est egalement supporte pour les environnements HPC. Les conteneurs sont definis au niveau de chaque processus Nextflow.

---

## Prerequis systeme

Les seuls prerequis necessaires sur la machine hote sont :

- Linux
- Java (>= 11)
- Nextflow
- Docker

---

## Ressources et bases de donnees requises

Les donnees de reference suivantes doivent etre fournies par l'utilisateur via un fichier de parametres. Elles ne sont pas incluses dans les conteneurs.

- Donnees FASTQ (cfDNA UMI-tague)
- Genome de reference humain (FASTA, GRCh38)
- Cache Ensembl VEP
- Base de donnees ClinVar (VCF + index)
- Base de donnees gnomAD (VCF + index)

---

## Parametrage

Un exemple de fichier de parametres est fourni dans : `params/example.yml`

Apres avoir adapte le fichier de parametres a vos chemins :

```bash
nextflow run main.nf -params-file params/example.yml
```

---

## Perspectives

Le pipeline est en cours de developpement actif. La prochaine fonctionnalite planifiee est un **classificateur Random Forest** entraine sur les scores de features GATK Mutect2 (AF, DP, TLOD, SOR) pour distinguer les vrais variants somatiques des artefacts techniques de maniere orientee donnees, en allant au-dela des filtres a seuil fixe.

Les retours et contributions sont les bienvenus. Pour tout probleme ou question : saad_didouz@outlook.fr

**Auteur :** Saad Didouz
**GitHub :** artoriusGWYN
