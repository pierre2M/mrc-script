<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pilote C — écriture duale entre titulaires : table de règles (phase 1.2–1.3)

*État au 07/10/2026. Base : NT-ARCH v5.7 et ProfReg (empreinte et arbre git au manifeste `corpus/_MANIFESTE_v5.7.md`). Porteur du registre pilote : P. M.*

## Objet

Un **dossier** soumet deux registres à titulaire, A et B, et leurs lignes réciproques (schéma : `schema/ecriture_duale.schema.json`). L'écriture duale est une **propriété du couple de registres**, non une condition de bonne formation d'une inscription (PR-35, D-ED-3) : un écart ne fait pas échouer le contrôle, il est porté dans l'état de rapprochement.

## Les dix-sept règles

| Fiche | Règle | Statut | Périmètre | Effet du défaut |
| --- | --- | --- | --- | --- |
| C-01 | Ancrage de l'écriture duale : deux titulaires, un ancrage déclaré par côté (D7) | théorème (PR-31) | noyau | E1 refus |
| C-02 | Deux titulaires distincts | théorème (PR-31, D7) + AX-15 | noyau | E1 refus |
| C-03 | Ligne : contrepartie nommée, typage ; couples internes d'une écriture à quatre couples (étape 3) | définition | noyau | E1 (schéma) ; typage de la grammaire hors C±/D± sans couple interne : non instruit (décision n° 88) ; E1 `[HORS DOMAINE — COMPTABILITÉ TENUE]` ou `[REMISE DE DETTE FUSIONNÉE]` (décision n° 104) ; E5 `[PRODUIT DIFFÉRÉ REPRIS — LIVRE DU CLIENT ABSENT]` (décision n° 192) ou `[DETTE ÉTEINTE PAR UN ALÉA]` (décision n° 198) |
| C-04 | État de rapprochement, écriture duale | théorème (PR-35) | noyau | — calculé |
| C-05 | Garde : deux silences | théorème, nature **G** | hors noyau | E5 `[AUCUNE LIGNE RÉCIPROQUE]` (D9) |
| C-06 | Existence sans valeur | théorème (PR-35) | hors noyau | — information |
| C-07 | Registre du milieu : déclaration des concernés | théorème (PR-37) + AX-7 | noyau | E6 `[REGISTRE DU MILIEU NON OPPOSABLE]` (D8) |
| C-08 | Maintien structuré, dû au titulaire (décision n° 89) | **convention** CONV-11 | noyau | E4 `[MAINTIEN NON STRUCTURÉ]` (calculé pour un registre de milieu, exception déclarée §A.15.4) |
| C-09 | Triplet porteur | définition, sans Lean | noyau | E3 |
| C-10 | Instance de contrôle commune | **convention** CONV-16 + AX-16 | noyau (ancrages PR-43, 10/10/2026) | E4 `[ÉCART SANS INSTANCE DE CONTRÔLE]` ou `[ÉCART SANS FORMATION D'ARBITRAGE]` (composition et formation, PR-60, décision n° 92) |
| C-11 | Statut de l'écart selon la communication | théorème (PR-40) | hors noyau | — information |
| C-12 | Identité des entités et lien entre titulaires | **procédure** (décision n° 96) | hors noyau | E5 `[TITULAIRES LIÉS]` ou `[LIEN ENTRE TITULAIRES NON DÉCLARÉ]` ; équivalences d'identifiants appliquées avant C-01 à C-11 |
| C-13 | Écriture à quatre couples : chaque couple dans la table au 08/12, avec son lieu (étape 3 du programme mrc-pced) | théorème (PR-62) | hors noyau | E2 `[COUPLE ABSENT DE LA TABLE]` — lacune de table, mise en attente |
| C-14 | Écrivants des deux registres (schéma v0.2, décisions D-2, D-3) | **procédure** | hors noyau | E5 `[MÊME ÉCRIVANT DES DEUX CÔTÉS]` ; E3 `[ÉCRIVANT CONTREDIT]` |
| C-15 | Régimes choisis, statuts de traduction, reprises ESEF (schéma v0.2, décisions E-2, E-2a, F-1 ; v0.3, X1, X2, X20) | **procédure** | hors noyau | E5 `[TRADUCTION NON DÉCLARÉE]` ; E2 `[EXTENSION SANS ANCRAGE IFRS]` ; E4 `[RÉGIME NON DÉCLARÉ]`, `[MOUVEMENT NON DÉCLARÉ]`, `[TOTAL REPRIS]`, `[REPRISE HORS JOURNAL ÉTENDU]` |
| C-16 | Journal étendu d'une organisation, collectif associé (schéma v0.2, décisions D-4b, E-3a, P-b) | théorème (PR-63) | noyau | E1 `[JOURNAL ÉTENDU NON ADMISSIBLE]`, `[VALIDATION PAR UN ORGANE DE L'ORGANISATION]`, `[REGISTRE ASSOCIÉ D'UN TITULAIRE QUI N'EST PAS UN COLLECTIF]`, `[NATURE DU TITULAIRE CONTREDITE]` ; E3 `[VALIDATEUR HORS DU COLLECTIF]` ; E5 `[POSITION DE L'ORGANISATION NON DÉCLARÉE]`, `[DUALE COLLECTIF–ORGANISATION SANS LIEN DÉCLARÉ]` |
| C-17 | Points de donnée d'un référentiel de durabilité, statut de traduction en durabilité (schéma v0.3, décision X20 ; F-1 à F-4, F-7, CONV-14) | théorème (PR-64) | noyau (décision du porteur sur X21, 9/12/2026) | E1 `[TOTAL REPRIS DANS UN AGRÉGAT]`, `[RÉFÉRENTIEL NON CHOISI]`, `[POINT DE DÉCLARATION QUI AGRÈGE]`, `[AGRÉGATION HORS DU REGISTRE]`, `[PÉRIMÈTRE DU POINT CONTREDIT]`, `[MESURE ABSENTE DU VALORIMÈTRE]`, `[STATUT CONTREDIT PAR LES POINTS]` ; E4 `[POINT NON ADOSSÉ]` |

Schéma v0.2 (décision E-7 du porteur, 9/12/2026) : seule la version `pilote-C/0.2` est contrôlée ; un dossier `pilote-C/0.1` rend CONTROLE_NON_APPLICABLE (E-7.3 (ii)), et les anciens noms de champs (`teneur`, `lien_entre_teneurs`) ne sont plus lus (E-7.4 α). C-01 s'applique aussi à l'ancrage propre d'un côté (`[CÔTÉ SANS ANCRAGE]`, décision D-1) ; C-03 marque une arité déclarée contredite (E4). Les codes d'effet des règles v0.2 suivent le critère de l'Annexe §A.15.11 (décision du porteur, 09/12/2026) ; C-07 vaut pour un milieu ou un collectif déclaré sans déclaration des concernés. Une règle peut porter plusieurs effets (`defect_effect.effets_autres`).

Schéma v0.3 (décisions X1, X2, X20 du porteur, 9/12/2026 ; fichier d'état du set n° 131) : seule la version `pilote-C/0.3` est contrôlée ; un dossier `pilote-C/0.2` (ou 0.1) rend CONTROLE_NON_APPLICABLE ; les vecteurs v0.2 ont été migrés sans changement d'issue. L'ancrage d'une comptabilité tenue déclare son régime financier (X1) ; toute traduction TRADUITE dans un régime financier porte son mouvement M (X2) ; un référentiel de durabilité se traduit par des points de donnée (`points_de_donnee`, règle C-17 ; X20). C-17 est au noyau depuis PR-64 (décision du porteur du 9/12/2026 sur X21, fichier d'état n° 132) : elle refuse, comme l'ontologie mrc-pced, un point mal formé et un statut de durabilité contredit ; le point non adossé reste marqué (E4).

« Noyau » : règle adossée à un théorème de `rules/theoremes.yaml`, ou définition de type de ce noyau. Une règle hors noyau ne produit jamais de refus (garde-fou G6).

## Issue du contrôle formel

L'issue suit l'ordre des effets (Annexe méthodologique §A.15.11) ; le premier rang atteint fixe l'issue.

| Rang | Effets | Issue (`formal_control.issue`) | Décisions humaines admises |
| --- | --- | --- | --- |
| 0 | E1 | `refuse` | `rejetee` seulement |
| 1 | E2, E0 | `en_attente` — défaut de référentiel, ou règle non classée par le set : remontée au porteur. Aucune règle du pilote C n'est en E0 depuis D8–D9 | toutes |
| 2 | E3, E4 | `mal_forme` | toutes ; `validee` garde les marqueurs |
| 3 | E5, E6 | `conforme_marque` | toutes |
| — | aucun | `conforme` | toutes |

Les règles s'évaluent après C-01 : un refus d'ancrage arrête le contrôle.

## Garde-fous (phase 1.3)

`python3 tools/check_rules.py --profreg <ProfReg>` vérifie dix garde-fous (en-tête du script). En particulier : une règle de nature G ou L n'est jamais l'appui seul et ne produit ni refus ni mauvaise formation ; une convention ne s'affiche jamais « démontrée » ; le drapeau `noyau` de chaque théorème est confronté à la forme machine du noyau.

## Hors phase 1

| Objet | Module | Motif |
| --- | --- | --- |
| Raccord registre augmenté ↔ écriture duale | PR-36 (`raccord_augmente_duale`, noyau) ; PR-63 (`raccord_journal_etendu`) | Le schéma v0.2 porte le journal étendu et ses régimes, non le livre financier qu'on en tire : le raccord n'est pas contrôlé |
| Réalisation du maintien | PR-39 | Suit l'inscription : relève du suivi, non du contrôle d'entrée |
| Arbitrage d'un écart par l'instance | PR-41, PR-43 (`arbitrerInstitue`) | Acte de l'instance de contrôle, postérieur au contrôle formel |
| Constat unilatéral, protocole d'attestation (CONV-17) | PR-44, PR-45 | Hors du pilote |

## Constats faits en préparant la phase 1

- `[INCOHÉRENCE INTER-COUCHES]` *levée le 10/10/2026* : NT-ARCH v5.7 §8 annonçait « AX-1 à AX-14 » et « CONV-1 à CONV-15 » alors que sa table listait CONV-16 ; il renvoie désormais aux tables canoniques de l'Annexe (AX-1 à AX-17, CONV-1 à CONV-18).
- Le programme (phase 1, candidat C) comptait CONV-16 et AX-16 parmi les nœuds du noyau. Depuis le 10/10/2026, NT-ARCH cite les ancrages PR-43 de CONV-16 : ils sont au noyau (§10.7) et C-10 passe dans le périmètre du noyau. AX-16 n'est toujours pas rattaché à un théorème.
- `[DÉCOUPLAGE DE RÉGIMES]` levé le 07/10/2026 (D7 (b)) : PR-31 (`ancreeDuale`), NT-ARCH §8.5.0 et PR-35 / AX-15 admettent tous deux titulaires quelconques, chaque côté ancré. Vérification : `tests/lean/D7_Verification_PR31.lean`.
