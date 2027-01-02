-- SPDX-License-Identifier: AGPL-3.0-only
-- GÉNÉRÉ par tools/check_vectors.py — NE PAS ÉDITER À LA MAIN.
-- Chaque `example` fixe une valeur attendue d'un vecteur de tests/ ; `decide` l'établit
-- contre les définitions de ProfReg (arbre de référence : corpus/_MANIFESTE_v5.7.md). Identités encodées en `Nat`.

import ProfReg.PR31_BonneFormationDeclarative
import ProfReg.PR35_EcritureDuale
import ProfReg.PR37_RegistreDuMilieu
import ProfReg.PR40_StatutDeLEcart
import ProfReg.PR43_InstanceDeControle
import ProfReg.PR60_InstanceInclusiveEtFormationDArbitrage
import ProfReg.PR62_EcritureDualeQuatreCouples
import ProfReg.PR63_JournalEtenduEtCollectifAssocie
import ProfReg.PR64_PointsDeDonnee

namespace V_ko_01_sans_ancrage_B

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, none⟩ = false := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, none⟩⟩ = false := by decide

end V_ko_01_sans_ancrage_B

namespace V_ko_02_meme_titulaire

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨0, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨0, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = false := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨0, ⟨some 1, none⟩⟩ = false := by decide

end V_ko_02_meme_titulaire

namespace V_ko_04_riviere_ratifiee

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .ratifiee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = false := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_04_riviere_ratifiee

namespace V_ko_05_declaration_echue

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2031 = false := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2031 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2031 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2031 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2031 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_05_declaration_echue

namespace V_ko_06_milieu_ecrivant

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 1, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = false := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_06_milieu_ecrivant

namespace V_ko_07_sans_maintien

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := none
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = false := by decide
example : ProfRegPR37.bienForme RBm 2026 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = none := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_07_sans_maintien

namespace V_ko_08_maintien_autre_registre

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 0, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = false := by decide
example : ProfRegPR37.bienForme RBm 2026 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_08_maintien_autre_registre

namespace V_ko_09_triplet_incomplet

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_09_triplet_incomplet

namespace V_ko_10_instance_unilaterale

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = false := by decide

end V_ko_10_instance_unilaterale

namespace V_ko_11_instance_ratifiee

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .ratifiee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = false := by decide

end V_ko_11_instance_ratifiee

namespace V_ko_13_maintien_du_a_un_autre

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 0, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = false := by decide
example : ProfRegPR37.bienForme RBm 2026 = false := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [⟨1, .Dplus, 100⟩] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ko_13_maintien_du_a_un_autre

namespace V_ko_14_composition_absente

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide

end V_ko_14_composition_absente

namespace V_ko_15_formation_vide

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩]⟩ RA.titulaire RB.titulaire).isEmpty = true := by decide

end V_ko_15_formation_vide

namespace V_ko_16_compositions_divergentes

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide

end V_ko_16_compositions_divergentes

namespace V_ko_17_meme_entite_deux_identifiants

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨0, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨0, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = false := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨0, ⟨some 1, none⟩⟩ = false := by decide

end V_ko_17_meme_entite_deux_identifiants

namespace V_ko_18_engagements_reciproques_un_livre

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨(⟨SondePCEDed.Prim.C, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.C, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage)⟩ = [((⟨SondePCEDed.Prim.C, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), ProfRegPR29.Lieu.unLivre), ((⟨SondePCEDed.Prim.D, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.C, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), ProfRegPR29.Lieu.unLivre)] := by decide

end V_ko_18_engagements_reciproques_un_livre

namespace V_ko_19_miroir_P_E

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨(⟨SondePCEDed.Prim.P, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.P, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.E, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.E, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage)⟩ = [((⟨SondePCEDed.Prim.P, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.E, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), ProfRegPR29.Lieu.deuxLivres), ((⟨SondePCEDed.Prim.P, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.E, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage), ProfRegPR29.Lieu.deuxLivres)] := by decide

end V_ko_19_miroir_P_E

namespace V_ko_20_remise_fusionnee

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, false, false⟩ = false := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, false, false⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨true, false, false⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨true, false, false⟩ = false := by decide

end V_ko_20_remise_fusionnee

namespace V_ko_21_journal_sans_extra_financier

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = false := by decide

end V_ko_21_journal_sans_extra_financier

namespace V_ko_22_validation_par_un_organe

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .collectifHumain, some 2, [3, 4], 1, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨1, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 5, .arretee⟩, ⟨1, 5, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨5, [⟨0, false⟩, ⟨1, true⟩, ⟨6, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : registre d'un collectif associé, issue de la validation (PR-63)
def C : ProfRegPR63.RegistreAssocie Nat := ⟨RBm, 0, .refuse, [7]⟩
example : ProfRegPR63.issueValidation C 7 = .refusee := by decide

end V_ko_22_validation_par_un_organe

namespace V_ko_23_validateur_hors_collectif

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .collectifHumain, some 2, [3, 4], 1, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨1, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 5, .arretee⟩, ⟨1, 5, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨5, [⟨0, false⟩, ⟨1, true⟩, ⟨6, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : registre d'un collectif associé, issue de la validation (PR-63)
def C : ProfRegPR63.RegistreAssocie Nat := ⟨RBm, 0, .nonSollicitee, [7]⟩
example : ProfRegPR63.issueValidation C 8 = .enAttente := by decide

end V_ko_23_validateur_hors_collectif

namespace V_ko_25_ancrage_regime_non_choisi

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ko_25_ancrage_regime_non_choisi

namespace V_ko_26_mouvement_journal_etendu

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩, ⟨3, .extraFinancier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = true := by decide

-- C-17 : points de donnée du registre A (PR-64)
def RPA : ProfRegPR64.RegistreP := ⟨0, some 9, [7, 8], [⟨4, false, [5, 6]⟩]⟩
def PA0 : ProfRegPR64.Point := ⟨10, 8, .flux, some 9, some 6, [4]⟩
example : ProfRegPR64.bienForme RPA PA0 = true := by decide
example : ProfRegPR64.adosse PA0 = true := by decide

end V_ko_26_mouvement_journal_etendu

namespace V_ko_27_total_repris_dans_un_point

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩, ⟨3, .extraFinancier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = true := by decide

-- C-17 : points de donnée du registre A (PR-64)
def RPA : ProfRegPR64.RegistreP := ⟨0, some 9, [7, 8], [⟨4, true, [5, 6]⟩]⟩
def PA0 : ProfRegPR64.Point := ⟨10, 8, .flux, some 9, some 6, [4]⟩
example : ProfRegPR64.bienForme RPA PA0 = false := by decide
example : ProfRegPR64.adosse PA0 = true := by decide

end V_ko_27_total_repris_dans_un_point

namespace V_ko_28_statut_contredit_par_les_points

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩, ⟨3, .extraFinancier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = true := by decide

-- C-17 : points de donnée du registre A (PR-64)
def RPA : ProfRegPR64.RegistreP := ⟨0, some 9, [7, 8], [⟨4, false, [5, 6]⟩]⟩
def PA0 : ProfRegPR64.Point := ⟨10, 8, .flux, some 9, some 6, []⟩
example : ProfRegPR64.bienForme RPA PA0 = true := by decide
example : ProfRegPR64.adosse PA0 = false := by decide

end V_ko_28_statut_contredit_par_les_points

namespace V_ko_29_referentiel_non_choisi

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩, ⟨3, .extraFinancier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = true := by decide

-- C-17 : points de donnée du registre A (PR-64)
def RPA : ProfRegPR64.RegistreP := ⟨0, some 9, [7, 8], [⟨4, false, [5, 6]⟩]⟩
def PA0 : ProfRegPR64.Point := ⟨10, 8, .flux, some 9, some 6, [4]⟩
example : ProfRegPR64.bienForme RPA PA0 = true := by decide
example : ProfRegPR64.adosse PA0 = true := by decide
def PA1 : ProfRegPR64.Point := ⟨11, 12, .flux, some 9, some 6, [4]⟩
example : ProfRegPR64.bienForme RPA PA1 = false := by decide
example : ProfRegPR64.adosse PA1 = true := by decide

end V_ko_29_referentiel_non_choisi

namespace V_ko_31_reprise_sans_creancier_nomme

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨false, false, true⟩, false, false⟩ = false := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨false, false, true⟩, false, false⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨false, false, true⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨false, false, true⟩ = false := by decide

end V_ko_31_reprise_sans_creancier_nomme

namespace V_ko_32_alea_sans_clause

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, true, false⟩ = false := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, true, false⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨true, false, false⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨true, false, false⟩ = false := by decide

end V_ko_32_alea_sans_clause

namespace V_ko_33_alea_sans_creancier_nomme

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨false, false, false⟩, true, true⟩ = false := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨false, false, false⟩, true, true⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨false, false, false⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨false, false, false⟩ = false := by decide

end V_ko_33_alea_sans_creancier_nomme

namespace V_ok_01_pret_bancaire

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ok_01_pret_bancaire

namespace V_ok_02_apres_remboursement

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩, ⟨1, .Cmoins, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([⟨1, .Cmoins, 100⟩], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = false := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = false := by decide

-- C-11 statut de l'écart (PR-40)
example : (ProfRegPR40.ecartQualifie .nonCommunique RA RB).map (·.2) = [.nonVerifiable] := by decide

end V_ok_02_apres_remboursement

namespace V_ok_03_riviere_arretee

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 5, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨5, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 6, .arretee⟩, ⟨1, 6, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨6, [⟨0, false⟩, ⟨5, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ok_03_riviere_arretee

namespace V_ok_04_deux_silences

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ok_04_deux_silences

namespace V_ok_05_montants_differents

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 97⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = false := by decide

end V_ok_05_montants_differents

namespace V_ok_06_titulaires_lies

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ok_06_titulaires_lies

namespace V_ok_07_lien_non_declare

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ok_07_lien_non_declare

namespace V_ok_08_troc

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨(⟨SondePCEDed.Prim.e, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.e, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage)⟩ = [] := by decide

end V_ok_08_troc

namespace V_ok_09_achat_credit_prestation

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨(⟨SondePCEDed.Prim.e, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.E, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.C, SondePCEDed.Signe.plus⟩ : SondePCEDed.Typage)⟩ = [] := by decide

end V_ok_09_achat_credit_prestation

namespace V_ok_10_reglement_par_prestation

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨(⟨SondePCEDed.Prim.e, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.C, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage), (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage)⟩ = [] := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, true, false⟩, false, false⟩ = true := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, true, false⟩, false, false⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨true, true, false⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨true, true, false⟩ = false := by decide

end V_ok_10_reglement_par_prestation

namespace V_ok_11_meme_ecrivant

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .milieu, some 2, [3, 4], 0, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨0, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 5, .arretee⟩, ⟨1, 5, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨5, [⟨0, false⟩, ⟨3, true⟩, ⟨2, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

end V_ok_11_meme_ecrivant

namespace V_ok_12_journal_etendu

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨none, some 0⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨none, some 0⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 2, .arretee⟩, ⟨1, 2, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨2, [⟨3, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : journal étendu d'une organisation (PR-63)
example : ProfRegPR63.admissible (⟨⟨0, []⟩, 0, [⟨2, .financier⟩, ⟨3, .extraFinancier⟩]⟩ : ProfRegPR63.JournalEtendu Nat) = true := by decide

-- C-17 : points de donnée du registre A (PR-64)
def RPA : ProfRegPR64.RegistreP := ⟨0, some 9, [7, 8], [⟨4, false, [5, 6]⟩]⟩
def PA0 : ProfRegPR64.Point := ⟨10, 8, .flux, some 9, some 6, [4]⟩
example : ProfRegPR64.bienForme RPA PA0 = true := by decide
example : ProfRegPR64.adosse PA0 = true := by decide

end V_ok_12_journal_etendu

namespace V_ok_13_collectif_associe

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Dplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Cplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨none, some 1⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨none, some 1⟩⟩ = true := by decide

def decl : ProfRegPR37.DeclarationConcernes := ⟨1, .collectifHumain, some 2, [3, 4], 1, some 2, .arretee, some 2030⟩
def mt : Option ProfRegPR37.MaintienMilieu := some ⟨1, 1, 1, ⟨100, 60⟩, 2030, 3⟩
def RBm : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, rfl, mt⟩

-- C-07 déclaration des concernés ; C-08 maintien structuré
example : ProfRegPR37.declarationValide decl 2026 = true := by decide
example : (match mt with | some m => m.registre == decl.titulaire && m.contrepartie == decl.titulaire | none => false) = true := by decide
example : ProfRegPR37.bienForme RBm 2026 = true := by decide
example : mt.map ProfRegPR23.MaintienCONV11.solde = some 40 := by decide

-- C-04 (via PR-37) : colonne A = écart envers le titulaire
example : ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] := by decide
example : ProfRegPR35.ecart RB RA = [] := by decide
example : decide (ProfRegPR37.ecartEnversMilieu 2026 RA 1 (some RBm) = [] ∧ ProfRegPR37.bienForme RBm 2026 = true ∧ ProfRegPR35.ecart RB RA = []) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-10 instance désignée par les deux registres et formation d'arbitrage (CONV-16 révisée, PR-60)
def ds : List ProfRegPR43.DesignationControle := [⟨0, 5, .arretee⟩, ⟨1, 5, .arretee⟩]
example : (ds.map (·.instanceCtrl)).any (fun t => ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨t, []⟩) = true := by decide
example : (ProfRegPR60.formation ⟨5, [⟨0, false⟩, ⟨1, true⟩, ⟨6, false⟩]⟩ RA.titulaire RB.titulaire).isEmpty = false := by decide

-- C-16 : registre d'un collectif associé, issue de la validation (PR-63)
def C : ProfRegPR63.RegistreAssocie Nat := ⟨RBm, 0, .refuse, [7]⟩
example : ProfRegPR63.issueValidation C 3 = .admise := by decide

end V_ok_13_collectif_associe

namespace V_ok_14_traduction_non_declaree

def RA : ProfRegPR35.Registre Nat := ⟨0, [⟨1, .Cplus, 100⟩]⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, [⟨0, .Dplus, 100⟩]⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = false := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

end V_ok_14_traduction_non_declaree

namespace V_ok_15_reprise_produit_differe

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, true⟩, false, false⟩ = true := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, true⟩, false, false⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨true, false, true⟩) = false := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨true, false, true⟩ = true := by decide

end V_ok_15_reprise_produit_differe

namespace V_ok_16_dette_eteinte_par_alea

def RA : ProfRegPR35.Registre Nat := ⟨0, []⟩
def RB : ProfRegPR35.Registre Nat := ⟨1, []⟩

-- C-01 ancrage par côté ; C-01 et C-02 ancrage de l'écriture duale (D7)
example : ProfRegPR31.ancree ⟨some 0, none⟩ = true := by decide
example : ProfRegPR31.ancree ⟨some 1, none⟩ = true := by decide
example : decide (RA.titulaire ≠ RB.titulaire) = true := by decide
example : ProfRegPR31.ancreeDuale ⟨0, ⟨some 0, none⟩⟩ ⟨1, ⟨some 1, none⟩⟩ = true := by decide

-- C-04 état de rapprochement et écriture duale
example : ProfRegPR35.etatRapprochement RA RB = ([], []) := by decide
example : decide (ProfRegPR35.EcritureDuale RA RB) = true := by decide

-- C-05 garde des deux silences
example : decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = []) = true := by decide

-- C-06 concordance (information)
example : decide (ProfRegPR35.Concordante RA RB) = true := by decide

-- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; étape 3)
example : ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 (⟨SondePCEDed.Prim.d, SondePCEDed.Signe.neutre⟩ : SondePCEDed.Typage) (⟨SondePCEDed.Prim.D, SondePCEDed.Signe.moins⟩ : SondePCEDed.Typage) ProfRegPR29.Lieu.unLivre = true := by decide
example : ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, true, true⟩ = true := by decide
example : (ProfRegPR29.bienFormeeDmoinsD2312 ⟨⟨true, false, false⟩, true, true⟩ && !ProfRegPR29.bienFormeeDmoinsD2212 ⟨true, false, false⟩) = true := by decide
example : ProfRegPR29.livreDuClientAbsent ⟨true, false, false⟩ = false := by decide

end V_ok_16_dette_eteinte_par_alea
