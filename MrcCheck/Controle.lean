-- SPDX-License-Identifier: AGPL-3.0-only
import MrcCheck.Dossier
import ProfReg.PR31_BonneFormationDeclarative
import ProfReg.PR35_EcritureDuale
import ProfReg.PR37_RegistreDuMilieu
import ProfReg.PR40_StatutDeLEcart
import ProfReg.PR43_InstanceDeControle
import ProfReg.PR60_InstanceInclusiveEtFormationDArbitrage
import ProfReg.PR62_EcritureDualeQuatreCouples
import ProfReg.PR63_JournalEtenduEtCollectifAssocie
import ProfReg.PR64_PointsDeDonnee

/-! # Contrôle formel du pilote C et reçu

Chaque calcul appelle une définition de ProfReg (`ancree`, `ancreeDuale`,
`etatRapprochement`, `EcritureDuale`, `lignesVers`, `Concordante`,
`declarationValide`, `bienForme`, `ecartEnversMilieu`, `instanceCommune`,
`ecartQualifie`, `MaintienCONV11.solde` ; v0.2 : `ProfRegPR63.admissible`, `ProfRegPR63.issueValidation`). Ce module n'en redéfinit aucune : il
encode le dossier (identités en `Nat`, règle des deux portes de PR-31), applique
l'ordre des effets (Annexe §A.15.11, table `rules/pilote_C`) et rédige le reçu.

Exception déclarée : C-09 (triplet porteur) n'a pas de prédicat dans ProfReg ;
c'est une vérification de présence de champs, faite au décodage.

Le reçu ne porte jamais `VALIDE` ni `OPPOSABLE` : le type `Statut` ne les a pas. -/

namespace MrcCheck
open Lean (Json)
open ProfRegPR35 (Registre Ligne)

/-- Les seuls statuts que le reçu peut porter (programme, phase 2b). -/
inductive Statut where
  | formellementBienFormee | formellementIncomplete | controleNonApplicable
  | controleEchoue | donneeManquante | ecartDeVersion
  deriving DecidableEq, Repr, Inhabited

def Statut.texte : Statut → String
  | .formellementBienFormee => "FORMELLEMENT_BIEN_FORMEE"
  | .formellementIncomplete => "FORMELLEMENT_INCOMPLETE"
  | .controleNonApplicable  => "CONTROLE_NON_APPLICABLE"
  | .controleEchoue         => "CONTROLE_ECHOUE"
  | .donneeManquante        => "DONNEE_MANQUANTE"
  | .ecartDeVersion         => "ECART_DE_VERSION"

structure Effet where
  regle : String
  code : String
  marqueur : Option String
  deriving Repr

/-- Effet MRC du défaut (Annexe §A.15.11) : refus, délibération, marqueur, attente. -/
def nature : String → String
  | "E1" => "refus" | "E3" => "deliberation" | "E0" | "E2" => "attente" | _ => "marqueur"

/-- Rang d'un code dans l'ordre des effets ; le premier rang atteint fixe le statut. -/
def rang : String → Nat
  | "E1" => 0 | "E0" | "E2" => 1 | "E3" | "E4" => 2 | _ => 3

def statutDe (es : List Effet) : Statut :=
  match (es.map (rang ·.code)).min? with
  | some 0 => .controleEchoue
  | some 1 => .controleNonApplicable
  | some 2 => .formellementIncomplete
  | _      => .formellementBienFormee

/-! ## Encodage -/

/-- Table d'identités : ordre de première apparition dans un parcours fixe. -/
def table (xs : List String) : Array String :=
  xs.foldl (fun t s => if t.contains s then t else t.push s) #[]

def idx (t : Array String) (s : String) : Nat := (t.findIdx? (· == s)).getD t.size

def entites (d : DossierJ) : List String :=
  let reg (r : RegistreJ) : List String :=
    [r.titulaire, r.ecrivant] ++ (r.lignes.toList.map (·.contrepartie)) ++ (r.lignes.toList.filterMap (·.validePar)) ++
    (match r.association with | none => [] | some a => [a.organisation] ++ a.organes.toList) ++
    (match r.milieu with
     | none => []
     | some (dc, mt) => [dc.titulaire] ++ dc.concernes.toList ++ [dc.ecrivant] ++ dc.interprete.toList ++
         (match mt with | none => [] | some m => [m.porteur, m.contrepartie, m.registre]))
  reg d.A ++ reg d.B ++ ((d.designations.getD #[]).toList.flatMap fun x =>
    [x.registre, x.inst] ++ (x.composition.getD #[]).toList.map (·.personne))

def codes (d : DossierJ) : List String :=
  let reg (r : RegistreJ) : List String :=
    (r.ancrage.traduction.toList.map ("tr:" ++ ·)) ++ (r.ancrage.communalite.toList.map ("co:" ++ ·)) ++
    (r.lignes.toList.flatMap fun l => match l.ancrage with
      | none => []
      | some a => (a.traduction.toList.map ("tr:" ++ ·)) ++ (a.communalite.toList.map ("co:" ++ ·))) ++
    (match r.milieu with
     | none => []
     | some (dc, mt) => (dc.inclusion.toList.map ("inc:" ++ ·)) ++ (mt.toList.map ("crit:" ++ ·.critere)))
  reg d.A ++ reg d.B

def typage : String → Option ProfRegPR20.TypageIA
  | "C+" => some .Cplus | "D+" => some .Dplus | "C-" => some .Cmoins | "D-" => some .Dmoins | _ => none

def typageTexte : ProfRegPR20.TypageIA → String
  | .Cplus => "C+" | .Dplus => "D+" | .Cmoins => "C-" | .Dmoins => "D-"

/-! ## Écriture à quatre couples (étape 3 du programme mrc-pced ; PR-62, PR-29 §6) -/

open SondePCEDed (Prim Signe Typage) in
/-- Typage simple de la grammaire, notation du schéma (`e`, `d` : signe neutre). -/
def typage6 : String → Option SondePCEDed.Typage
  | "P+" => some ⟨.P, .plus⟩ | "P-" => some ⟨.P, .moins⟩ | "C+" => some ⟨.C, .plus⟩
  | "C-" => some ⟨.C, .moins⟩ | "E+" => some ⟨.E, .plus⟩ | "E-" => some ⟨.E, .moins⟩
  | "D+" => some ⟨.D, .plus⟩ | "D-" => some ⟨.D, .moins⟩ | "e" => some ⟨.e, .neutre⟩
  | "d" => some ⟨.d, .neutre⟩ | _ => none

def typage6Texte (t : SondePCEDed.Typage) : String :=
  let s := match t.signe with | .plus => "+" | .moins => "-" | .neutre => ""
  let p := match t.prim with | .P => "P" | .C => "C" | .E => "E" | .D => "D" | .e => "e" | .d => "d"
  p ++ s

def lieuTexte : ProfRegPR29.Lieu → String
  | .unLivre => "unLivre" | .deuxLivres => "deuxLivres" | .troisLivres => "troisLivres"

def coupleJson (c : SondePCEDed.Typage × SondePCEDed.Typage × ProfRegPR29.Lieu) : Json :=
  Json.arr #[Json.str (typage6Texte c.1), Json.str (typage6Texte c.2.1), Json.str (lieuTexte c.2.2)]

/-- Même paire non ordonnée. -/
def memePaire (x y a b : String) : Bool := (x == a && y == b) || (x == b && y == a)

/-- Décision n° 104 : `C+ ↔ D+` et `C− ↔ D−` en intra-écriture sont hors domaine pour la
    comptabilité tenue (registre dont l'ancrage porte une traduction R). -/
def horsDomaine (tenue : Bool) (c : SondePCEDed.Typage × SondePCEDed.Typage × ProfRegPR29.Lieu) : Bool :=
  let x := typage6Texte c.1; let y := typage6Texte c.2.1
  tenue && c.2.2 == .unLivre && (memePaire x y "C+" "D+" || memePaire x y "C-" "D-")

/-- Une entrée du contrôle à quatre couples : une paire de lignes miroirs, ou une ligne sans miroir
    (seul son couple interne est contrôlé). -/
structure QuatreJ where
  idA : Option String
  idB : Option String
  manquants : List (SondePCEDed.Typage × SondePCEDed.Typage × ProfRegPR29.Lieu)
  horsDom : List (SondePCEDed.Typage × SondePCEDed.Typage × ProfRegPR29.Lieu)
  remiseFusionnee : Bool
  /-- Décision n° 192 : couple `D− ↔ d` admis comme reprise déclarée, sans le livre du client (marqueur). -/
  livreAbsent : Bool := false
  /-- Décision n° 198 (CP-10) : couple `D− ↔ d` admis parce qu'un aléa nommé éteint la dette (marqueur). -/
  parAlea : Bool := false

def quatreJson (q : QuatreJ) : Json :=
  Json.mkObj ([("A", match q.idA with | some s => Json.str s | none => Json.null),
              ("B", match q.idB with | some s => Json.str s | none => Json.null),
              ("couples_manquants", Json.arr (q.manquants.map coupleJson).toArray),
              ("hors_domaine", Json.arr (q.horsDom.map coupleJson).toArray),
              ("remise_fusionnee", Json.bool q.remiseFusionnee)] ++
              (if q.livreAbsent then [("livre_du_client_absent", Json.bool true)] else []) ++
              (if q.parAlea then [("dette_eteinte_par_alea", Json.bool true)] else []))

/-- Les déclarations d'un couple interne `{d, D−}` (PR-29 §10 et §11) ; `none` pour un autre couple. -/
def extinctionContreProduit (l : LigneJ) (autreTitulaire : String) (autre : Option LigneJ) :
    Option ProfRegPR29.ExtinctionParAlea :=
  match l.typageInterne with
  | none => none
  | some i =>
    if !memePaire l.typage i "d" "D-" then none
    else
      let creancierNomme := l.contrepartie == autreTitulaire
      let miroirChez := match autre with
        | some m => match m.typageInterne with
          | some j => memePaire m.typage j "e" "C-"
          | none => false
        | none => false
      some ⟨⟨creancierNomme, miroirChez, l.repriseProduitDiffere⟩, l.aleaNomme, l.clauseCitee⟩

/-- Condition de `D− ↔ d` : la contrepartie (le créancier) est nommée, et l'autre livre porte `{e, C−}`
    (décision n° 104) ou la ligne se déclare reprise d'un produit constaté d'avance (décision n° 192 ;
    PR-29 §10), ou nomme l'aléa qui éteint la dette et la clause qui le prévoit (décision n° 198, CP-10 ;
    `ProfRegPR29.bienFormeeDmoinsD2312`). Faux = remise de dette fusionnée, refusée. -/
def remiseFusionnee (l : LigneJ) (autreTitulaire : String) (autre : Option LigneJ) : Bool :=
  match extinctionContreProduit l autreTitulaire autre with
  | none => false
  | some x => !ProfRegPR29.bienFormeeDmoinsD2312 x

/-- Décision n° 192 : la ligne est admise sans le livre du client (`ProfRegPR29.livreDuClientAbsent`). -/
def livreAbsent (l : LigneJ) (autreTitulaire : String) (autre : Option LigneJ) : Bool :=
  match extinctionContreProduit l autreTitulaire autre with
  | none => false
  | some x => ProfRegPR29.livreDuClientAbsent x.toExtinctionContreProduit

/-- Décision n° 198 (CP-10) : la ligne n'est admise que par l'aléa — bien formée au sens du §11, non au sens du §10. -/
def parAlea (l : LigneJ) (autreTitulaire : String) (autre : Option LigneJ) : Bool :=
  match extinctionContreProduit l autreTitulaire autre with
  | none => false
  | some x => ProfRegPR29.bienFormeeDmoinsD2312 x && !ProfRegPR29.bienFormeeDmoinsD2212 x.toExtinctionContreProduit

/-- Le contrôle à quatre couples (PR-62 `couplesManquants` sur `branches0812`). -/
def quatreCouples (d : DossierJ) : List QuatreJ :=
  let qa := d.A.lignes.toList.filter (·.typageInterne.isSome)
  let qb := d.B.lignes.toList.filter (·.typageInterne.isSome)
  let tenueA := d.A.ancrage.traduction.isSome
  let tenueB := d.B.ancrage.traduction.isSome
  let miroirDe (l : LigneJ) (dans : List LigneJ) : Option LigneJ :=
    match l.miroir with
    | none => none
    | some m => dans.find? fun x => x.id == m && (x.miroir.isNone || x.miroir == some l.id)
  let typ (s : String) : SondePCEDed.Typage := (typage6 s).getD ⟨.P, .neutre⟩
  let interne (l : LigneJ) : SondePCEDed.Typage × SondePCEDed.Typage :=
    (typ l.typage, typ (l.typageInterne.getD ""))
  let seul (l : LigneJ) (tenue : Bool) (autreTitulaire : String) (estA : Bool) : QuatreJ :=
    let (x, y) := interne l
    let man := if ProfRegPR62.admisAvecLieu ProfRegPR29.branches0812 x y .unLivre then [] else [(x, y, .unLivre)]
    ⟨if estA then some l.id else none, if estA then none else some l.id, man,
     man.filter (horsDomaine tenue), remiseFusionnee l autreTitulaire none, livreAbsent l autreTitulaire none,
     parAlea l autreTitulaire none⟩
  let paires : List QuatreJ := qa.map fun la =>
    match miroirDe la qb with
    | none => seul la tenueA d.B.titulaire true
    | some lb =>
      let (a₁, a₂) := interne la
      let (b₁, b₂) := interne lb
      let man := ProfRegPR62.couplesManquants ProfRegPR29.branches0812 ⟨a₁, a₂, b₁, b₂⟩
      -- le premier couple est dans le livre de A, le deuxième dans celui de B
      let hd := (man.filter fun c => (c.1 == a₁ && c.2.1 == a₂ && horsDomaine tenueA c)
                                    || (c.1 == b₁ && c.2.1 == b₂ && horsDomaine tenueB c))
      ⟨some la.id, some lb.id, man, hd,
       remiseFusionnee la d.B.titulaire (some lb) || remiseFusionnee lb d.A.titulaire (some la),
       livreAbsent la d.B.titulaire (some lb) || livreAbsent lb d.A.titulaire (some la),
       parAlea la d.B.titulaire (some lb) || parAlea lb d.A.titulaire (some la)⟩
  let apparies := qa.filterMap fun la => (miroirDe la qb).map (·.id)
  let seulsB := (qb.filter fun lb => !apparies.contains lb.id).map fun lb => seul lb tenueB d.A.titulaire false
  paires ++ seulsB

/-! ## Reçu -/

structure Recu where
  statut : Statut
  effets : List Effet
  calculs : Json
  motif : Option String

instance : Inhabited Recu := ⟨⟨.donneeManquante, [], Json.null, none⟩⟩

def ligneJson (te : Array String) (l : Ligne Nat) : Json :=
  Json.mkObj [("contrepartie", Json.str (te.getD l.contrepartie "?")), ("typage", Json.str (typageTexte l.typage)),
              ("montant", Json.num (l.montant : Nat))]

def colonne (te : Array String) (ls : List (Ligne Nat)) : Json :=
  Json.arr (ls.map (ligneJson te)).toArray

def effetJson (e : Effet) : Json :=
  Json.mkObj ([("regle", Json.str e.regle), ("code", Json.str e.code), ("effet", Json.str (nature e.code))] ++
    (match e.marqueur with | some m => [("marqueur", Json.str m)] | none => []))

def statutEcartTexte : ProfRegPR40.StatutEcart → String
  | .constate => "constate" | .nonVerifiable => "nonVerifiable" | .refuse => "refuse" | .conteste => "conteste"

/-! ## Contrôle -/

/-- Décision E-7.3 (ii), 9/12/2026 : une seule version du schéma est contrôlée ; v0.3 depuis la décision du
    porteur du 9/12/2026 (fichier d'état du set n° 131 : vecteurs migrés, v0.2 retirée). -/
def versionControlee : String := "pilote-C/0.3"

/-- v0.2 — régimes choisis, au codage de PR-63 (famille financière ou extra-financière). -/
def regimesPR63 (K : String → Nat) (r : RegistreJ) : List ProfRegPR63.RegimeChoisi :=
  r.regimes.toList.map fun (c, f) => ⟨K ("reg:" ++ c), if f == "financier" then .financier else .extraFinancier⟩

def issueTexte : ProfRegPR63.IssueValidation → String
  | .admise => "admise" | .enAttente => "enAttente" | .refusee => "refusee"

def controler (d0 : DossierJ) : Except Recu Recu := do
  -- Décision n° 96 : équivalences d'identifiants appliquées avant tout contrôle.
  let d := canonDossier d0
  let echec (st : Statut) (m : String) : Recu := ⟨st, [], Json.null, some m⟩
  if d.schemaVersion != versionControlee then
    throw (echec .controleNonApplicable s!"schema_version {d.schemaVersion} : seul {versionControlee} est contrôlé")
  if d.A.milieu.isSome || d.A.nature != "organisation" then
    throw (echec .controleNonApplicable "registre d'un milieu ou d'un collectif côté A : hors du pilote C (côté B seulement)")
  if (d.A.lignes ++ d.B.lignes).any (·.arite == some "troisLivres") then
    throw (echec .controleNonApplicable "arité déclarée « troisLivres » : hors du pilote C")
  let te := table (entites d)
  let tc := table (codes d)
  let E := idx te
  let K := idx tc
  -- Étape 3 : une ligne qui porte son couple interne relève du contrôle à quatre couples (PR-62),
  -- non du codage `TypageIA` de PR-35.
  let lignes (r : RegistreJ) : Except Recu (List (Ligne Nat)) :=
    (r.lignes.toList.filter (·.typageInterne.isNone)).mapM fun l => match typage l.typage with
      | some t => pure ⟨E l.contrepartie, t, l.montant⟩
      -- Décision n° 88 : un typage de la grammaire (admis par le schéma) hors de la moitié
      -- inter-acteurs n'est pas refusé au titre du set ; le pilote ne l'instruit pas.
      -- Hors de la grammaire (lettre initiale hors P, C, E, D, e, d) : refus C-03, comme le schéma.
      | none =>
        if "PCEDed".toList.contains l.typage.front then
          throw ⟨.controleNonApplicable, [], Json.null,
                 some s!"ligne {l.id} : typage {l.typage} hors du périmètre inter-acteurs du pilote C (C+, D+, C-, D-) ; non instruit"⟩
        else
          throw ⟨.controleEchoue, [⟨"C-03", "E1", none⟩], Json.null,
                 some s!"ligne {l.id} : typage {l.typage} hors de la grammaire P-C-E-D-e-d"⟩
  let RA : Registre Nat := ⟨E d.A.titulaire, ← lignes d.A⟩
  let RB : Registre Nat := ⟨E d.B.titulaire, ← lignes d.B⟩
  let anc (r : RegistreJ) : ProfRegPR31.EcritureT :=
    ⟨r.ancrage.traduction.map (K ∘ ("tr:" ++ ·)), r.ancrage.communalite.map (K ∘ ("co:" ++ ·))⟩
  -- C-01, C-02 : ancrage de l'écriture duale (PR-31, D7)
  let ancA := ProfRegPR31.ancree (anc d.A)
  let ancB := ProfRegPR31.ancree (anc d.B)
  let distincts := decide (RA.titulaire ≠ RB.titulaire)
  let ancDuale := ProfRegPR31.ancreeDuale ⟨RA.titulaire, anc d.A⟩ ⟨RB.titulaire, anc d.B⟩
  -- v0.2 (décision D-1) : un côté qui porte son propre ancrage doit être ancré
  let ligneNonAncree (l : LigneJ) : Bool := match l.ancrage with
    | none => false
    | some a => !ProfRegPR31.ancree ⟨a.traduction.map (K ∘ ("tr:" ++ ·)), a.communalite.map (K ∘ ("co:" ++ ·))⟩
  let nonAncrees := (d.A.lignes ++ d.B.lignes).toList.filter ligneNonAncree |>.map (·.id)
  let base : List (String × Json) :=
    [("ancrage", Json.mkObj [("A", Json.bool ancA), ("B", Json.bool ancB)]), ("titulaires_distincts", Json.bool distincts),
     ("ancrage_duale", Json.bool ancDuale), ("lignes_non_ancrees", Json.arr (nonAncrees.map Json.str).toArray)]
  if !ancDuale then
    let e : Effet := if ancA && ancB then ⟨"C-02", "E1", none⟩ else ⟨"C-01", "E1", none⟩
    return ⟨.controleEchoue, [e], Json.mkObj base, none⟩
  if !nonAncrees.isEmpty then
    return ⟨.controleEchoue, [⟨"C-01", "E1", some "[CÔTÉ SANS ANCRAGE]"⟩], Json.mkObj base, none⟩
  let mut effets : List Effet := []
  let mut champs := base
  -- C-12 : lien déclaré entre titulaires (décision n° 96 ; patron ISA 550 §10(b), PR-60 `lie`)
  match d.lien with
  | none =>
    champs := champs ++ [("lien_entre_titulaires", Json.null)]
    effets := effets ++ [⟨"C-12", "E5", some "[LIEN ENTRE TITULAIRES NON DÉCLARÉ]"⟩]
  | some l =>
    champs := champs ++ [("lien_entre_titulaires", Json.str l)]
    if l != "AUCUN" then effets := effets ++ [⟨"C-12", "E5", some "[TITULAIRES LIÉS]"⟩]
  -- C-04 (via PR-37 si B est le registre d'un milieu), C-07, C-08
  if (d.B.milieu.map (·.1.nature)).any (· != d.B.nature) then
    effets := effets ++ [⟨"C-16", "E1", some "[NATURE DU TITULAIRE CONTREDITE]"⟩]
  match d.B.milieu with
  | none =>
    -- v0.2 : un milieu ou un collectif déclaré sans déclaration des concernés (PR-37 `sans_declaration_pas_de_registre`)
    if d.B.nature != "organisation" then
      effets := effets ++ [⟨"C-07", "E6", some "[REGISTRE DU MILIEU NON OPPOSABLE]"⟩]
    let (ca, cb) := ProfRegPR35.etatRapprochement RA RB
    champs := champs ++ [("etat_rapprochement", Json.mkObj [("A_vers_B", colonne te ca), ("B_vers_A", colonne te cb)]),
                         ("ecriture_duale", Json.bool (decide (ProfRegPR35.EcritureDuale RA RB))), ("milieu", Json.null)]
  | some (dc, mt) =>
    if h : RB.titulaire = E dc.titulaire then
      let nat : ProfRegPR37.NatureTitulaire := if dc.nature == "milieu" then .milieu else .collectifHumain
      let mode : ProfRegPR37.ModeDeclaration :=
        if dc.mode == "arretee" then .arretee else if dc.mode == "ratifiee" then .ratifiee else .nonDeclare
      let decl : ProfRegPR37.DeclarationConcernes :=
        ⟨E dc.titulaire, nat, dc.inclusion.map (K ∘ ("inc:" ++ ·)), dc.concernes.toList.map E, E dc.ecrivant,
         dc.interprete.map E, mode, dc.reexamen⟩
      let m : Option ProfRegPR37.MaintienMilieu :=
        mt.map fun x => ⟨E x.porteur, E x.contrepartie, E x.registre, ⟨x.du, x.paye⟩, x.horizon, K ("crit:" ++ x.critere)⟩
      let R : ProfRegPR37.RegistreDuMilieu Nat := ⟨decl, RB, h, m⟩
      let t := d.date
      let dv := ProfRegPR37.declarationValide decl t
      -- Décision n° 89 : le maintien nomme le registre du titulaire et lui est dû (contrepartie, décision n° 84).
      let ms := match m with | some x => x.registre == decl.titulaire && x.contrepartie == decl.titulaire | none => false
      let bf := ProfRegPR37.bienForme R t
      let ca := ProfRegPR37.ecartEnversMilieu t RA decl.titulaire (some R)
      let cb := ProfRegPR35.ecart RB RA
      champs := champs ++ [("etat_rapprochement", Json.mkObj [("A_vers_B", colonne te ca),
                              ("B_vers_A", if bf then colonne te cb else Json.null)]),
                           ("ecriture_duale", Json.bool (decide (ca = [] ∧ bf = true ∧ cb = []))),
                           ("milieu", Json.mkObj [("declaration_valide", Json.bool dv), ("maintien_structure", Json.bool ms), ("bien_forme", Json.bool bf),
                              ("solde_maintien", match m with | some x => Json.num (x.solde : Nat) | none => Json.null)])]
      if !dv then effets := effets ++ [⟨"C-07", "E6", some "[REGISTRE DU MILIEU NON OPPOSABLE]"⟩]
      if !ms then effets := effets ++ [⟨"C-08", "E4", some "[MAINTIEN NON STRUCTURÉ]"⟩]
      -- C-16 (v0.2, E-3a (ii)–(iii), F-5 ; PR-63) : registre d'un collectif associé à une organisation
      match d.B.association with
      | none => champs := champs ++ [("validations", Json.null)]
      | some a =>
        let st : ProfRegPR63.StatutOrganisation :=
          if a.statut == some "ACCEPTE" then .accepte else if a.statut == some "REFUSE" then .refuse else .nonSollicitee
        let C : ProfRegPR63.RegistreAssocie Nat := ⟨R, E a.organisation, st, a.organes.toList.map E⟩
        let vs := d.B.lignes.toList.filterMap fun l => l.validePar.map fun v => (l.id, ProfRegPR63.issueValidation C (E v))
        champs := champs ++ [("validations", Json.arr (vs.map fun (i, x) =>
          Json.mkObj [("ligne", Json.str i), ("issue", Json.str (issueTexte x))]).toArray)]
        if decl.nature != .collectifHumain then
          effets := effets ++ [⟨"C-16", "E1", some "[REGISTRE ASSOCIÉ D'UN TITULAIRE QUI N'EST PAS UN COLLECTIF]"⟩]
        else if vs.any (·.2 == .refusee) then
          effets := effets ++ [⟨"C-16", "E1", some "[VALIDATION PAR UN ORGANE DE L'ORGANISATION]"⟩]
        if decl.nature == .collectifHumain && vs.any (·.2 == .enAttente) then
          effets := effets ++ [⟨"C-16", "E3", some "[VALIDATEUR HORS DU COLLECTIF]"⟩]
        if a.statut.isNone then
          effets := effets ++ [⟨"C-16", "E5", some "[POSITION DE L'ORGANISATION NON DÉCLARÉE]"⟩]
        if d.A.titulaire == a.organisation && !(["SUBORDINATION", "CONTROLE", "MEME_GROUPE", "AUTRE"].any (some · == d.lien)) then
          effets := effets ++ [⟨"C-16", "E5", some "[DUALE COLLECTIF–ORGANISATION SANS LIEN DÉCLARÉ]"⟩]
    else
      return ⟨.controleNonApplicable, [], Json.mkObj champs, some "registre du milieu : son titulaire n'est pas celui de B (phase 1)"⟩
  -- C-03 (étendue) et C-13 : écriture à quatre couples (PR-62, PR-29 §6 ; décisions n° 102 à 104)
  let qs := quatreCouples d
  let aQuatre := !qs.isEmpty
  if aQuatre then
    let sansMiroir := qs.any (fun q => q.idA.isNone || q.idB.isNone)
    champs := champs.map fun (k, v) =>
      if k == "ecriture_duale" then (k, Json.bool (v == Json.bool true && !sansMiroir)) else (k, v)
    champs := champs ++ [("quatre_couples", Json.arr (qs.map quatreJson).toArray)]
    if qs.any (·.remiseFusionnee) then
      effets := effets ++ [⟨"C-03", "E1", some "[REMISE DE DETTE FUSIONNÉE]"⟩]
    else if qs.any (fun q => !q.horsDom.isEmpty) then
      effets := effets ++ [⟨"C-03", "E1", some "[HORS DOMAINE — COMPTABILITÉ TENUE]"⟩]
    if qs.any (·.livreAbsent) then
      effets := effets ++ [⟨"C-03", "E5", some "[PRODUIT DIFFÉRÉ REPRIS — LIVRE DU CLIENT ABSENT]"⟩]
    if qs.any (·.parAlea) then
      effets := effets ++ [⟨"C-03", "E5", some "[DETTE ÉTEINTE PAR UN ALÉA]"⟩]
    if qs.any (fun q => q.manquants.length > q.horsDom.length) then
      effets := effets ++ [⟨"C-13", "E2", some "[COUPLE ABSENT DE LA TABLE]"⟩]
  -- C-05 : garde des deux silences (les lignes à quatre couples sont des lignes réciproques)
  let silence := !aQuatre && decide (ProfRegPR35.lignesVers RA RB = [] ∧ ProfRegPR35.lignesVers RB RA = [])
  if silence then effets := effets ++ [⟨"C-05", "E5", some "[AUCUNE LIGNE RÉCIPROQUE]"⟩]
  -- C-06 : concordance, information
  champs := champs ++ [("aucune_ligne_reciproque", Json.bool silence), ("concordante", Json.bool (decide (ProfRegPR35.Concordante RA RB)))]
  -- C-09 : triplet porteur (présence de champs ; sans prédicat ProfReg)
  if (d.A.ancrage.communalite.isSome && !d.A.ancrage.tripletComplet) ||
     (d.B.ancrage.communalite.isSome && !d.B.ancrage.tripletComplet) then
    effets := effets ++ [⟨"C-09", "E3", some "[TRIPLET PORTEUR INCOMPLET]"⟩]
  -- C-10 : instance de contrôle commune et formation d'arbitrage (CONV-16 révisée, PR-60 ; décision n° 92)
  if d.A.ancrage.communalite.isSome || d.B.ancrage.communalite.isSome then
    let mode (s : String) : ProfRegPR37.ModeDeclaration :=
      if s == "arretee" then .arretee else if s == "ratifiee" then .ratifiee else .nonDeclare
    let desig := (d.designations.getD #[]).toList
    let ds : List ProfRegPR43.DesignationControle :=
      desig.map fun x => ⟨E x.registre, E x.inst, mode x.mode⟩
    -- instances désignées par les deux registres, par une désignation arrêtée (PR-60 `instanceDesignee`)
    let designees := (desig.map (·.inst)).eraseDups.filter fun t =>
      ProfRegPR60.instanceDesignee ds RA.titulaire RB.titulaire ⟨E t, []⟩
    -- P1 (a) : la composition est déclarée par le registre qui désigne (première désignation arrêtée)
    let compo (r t : String) : Option (List MembreJ) :=
      match desig.find? (fun x => x.registre == r && x.inst == t && x.mode == "arretee") with
      | some x => x.composition.map (·.toList)
      | none => none
    let contient (l : List MembreJ) (m : MembreJ) : Bool :=
      l.any (fun n => n.personne == m.personne && n.lie == m.lie)
    let memeComposition (la lb : List MembreJ) : Bool :=
      la.all (contient lb) && lb.all (contient la)
    -- P2 (a) : deux compositions déclarées qui divergent ne font pas d'instance commune
    let divergente (t : String) : Bool :=
      match compo d.A.titulaire t, compo d.B.titulaire t with
      | some la, some lb => !memeComposition la lb
      | _, _ => false
    let communes := designees.filter (fun t => !divergente t)
    let ic := !communes.isEmpty
    -- P3 (a) : sans composition déclarée par les deux registres, aucune formation n'est établie
    let formationNonVide (t : String) : Bool :=
      match compo d.A.titulaire t, compo d.B.titulaire t with
      | some la, some _ =>
        let c : ProfRegPR60.Composition := ⟨E t, la.map fun m => ⟨E m.personne, m.lie⟩⟩
        !(ProfRegPR60.formation c RA.titulaire RB.titulaire).isEmpty
      | _, _ => false
    let fa := communes.any formationNonVide
    champs := champs ++ [("instance_designee", Json.bool !designees.isEmpty), ("instance_commune", Json.bool ic),
      ("formation_arbitrage", if ic then Json.bool fa else Json.null)]
    if !ic then
      effets := effets ++ [⟨"C-10", "E4", some "[ÉCART SANS INSTANCE DE CONTRÔLE]"⟩]
    else if !fa then
      effets := effets ++ [⟨"C-10", "E4", some "[ÉCART SANS FORMATION D'ARBITRAGE]"⟩]
  else
    champs := champs ++ [("instance_commune", Json.null)]
  -- Codes d'effet des règles v0.2 : critère de l'Annexe §A.15.11 (décision du porteur, 09/12/2026).
  -- C-03 (v0.2) : arité déclarée contredite par la ligne
  if (d.A.lignes ++ d.B.lignes).any (fun l => match l.arite with
      | some "interActeurs" => l.typageInterne.isSome
      | some "intraEtInterActeurs" => l.typageInterne.isNone
      | _ => false) then
    effets := effets ++ [⟨"C-03", "E4", some "[ARITÉ DÉCLARÉE CONTREDITE]"⟩]
  -- C-14 (v0.2, décision D-3) : écrivants
  let ecrContredit := match d.B.milieu with
    | some (dc, _) => dc.ecrivant != d.B.ecrivant
    | none => false
  if ecrContredit then effets := effets ++ [⟨"C-14", "E3", some "[ÉCRIVANT CONTREDIT]"⟩]
  let memeEcrivant := d.A.ecrivant == d.B.ecrivant
  champs := champs ++ [("ecrivants", Json.mkObj [("A", Json.str d.A.ecrivant), ("B", Json.str d.B.ecrivant)]),
                       ("meme_ecrivant", Json.bool memeEcrivant)]
  if memeEcrivant then effets := effets ++ [⟨"C-14", "E5", some "[MÊME ÉCRIVANT DES DEUX CÔTÉS]"⟩]
  -- C-15 (v0.2, décisions E-2, E-2a, F-1 ; v0.3, décisions X1, X2, X20) : régimes, statuts de traduction, reprises
  let mut nonDeclarees : List Json := []
  let mut sansMouvement := false
  let mut sansRegime := false
  let mut total := false
  let mut extension := false
  let mut repriseMalPlacee := false
  for (g, r) in [("A", d.A), ("B", d.B)] do
    -- v0.3 (X1) : le régime de chaque ancrage de comptabilité tenue (du registre ou d'un côté) est un régime choisi
    let regimeChoisi (a : AncrageJ) : Bool := match a.regime with
      | some x => r.regimes.any (·.1 == x)
      | none => a.traduction.isNone
    if !regimeChoisi r.ancrage || r.lignes.any (fun l => (l.ancrage.map regimeChoisi) == some false) then sansRegime := true
    let agregee (c lid : String) : Bool := r.points.any (fun p => p.referentiel == c && p.lignes.contains lid)
    for l in r.lignes do
      for (c, _) in r.regimes do
        if !l.traductions.any (·.regime == c) && !agregee c l.id then
          nonDeclarees := nonDeclarees ++ [Json.mkObj [("registre", Json.str g), ("ligne", Json.str l.id), ("regime", Json.str c)]]
      -- v0.3 (X2) : toute traduction TRADUITE dans un régime financier porte son mouvement M, quel que soit le registre
      if l.traductions.any (fun t => t.statut == "TRADUITE" && regimesFinanciers.contains t.regime && t.mouvement.isNone) then
        sansMouvement := true
    let journal := r.nature == "organisation" && r.ancrage.communalite.isSome
    for x in r.reprises do
      if x.estTotal then total := true
      if !x.concept.startsWith "ifrs-full:" && x.ancrageIfrs.isNone then extension := true
      if !journal || !r.lignes.any (·.id == x.ligne) then repriseMalPlacee := true
  champs := champs ++ [("traductions_non_declarees", Json.arr nonDeclarees.toArray)]
  if sansRegime then effets := effets ++ [⟨"C-15", "E4", some "[RÉGIME NON DÉCLARÉ]"⟩]
  if sansMouvement then effets := effets ++ [⟨"C-15", "E4", some "[MOUVEMENT NON DÉCLARÉ]"⟩]
  if extension then effets := effets ++ [⟨"C-15", "E2", some "[EXTENSION SANS ANCRAGE IFRS]"⟩]
  if total then effets := effets ++ [⟨"C-15", "E4", some "[TOTAL REPRIS]"⟩]
  if repriseMalPlacee then effets := effets ++ [⟨"C-15", "E4", some "[REPRISE HORS JOURNAL ÉTENDU]"⟩]
  if !nonDeclarees.isEmpty then effets := effets ++ [⟨"C-15", "E5", some "[TRADUCTION NON DÉCLARÉE]"⟩]
  -- C-17 (v0.3, décision X20 ; noyau depuis la décision du porteur du 9/12/2026 sur X21, fichier d'état n° 132) :
  -- points de donnée et statut de traduction en durabilité, par les définitions de PR-64. Refus (E1) des six défauts
  -- de `ProfRegPR64.bienForme` et du statut contredit (`statutCoherent`) ; point non adossé : marque (E4).
  -- Encodage local des identités (règle des deux portes de PR-31) : lignes, points, référentiels, périmètres, unités.
  let cles : List String := ([d.A, d.B].map fun r =>
      r.lignes.toList.map (fun l => "l:" ++ l.id) ++ r.points.toList.map (fun p => "q:" ++ p.id)
      ++ r.lignes.toList.flatMap (fun l => l.traductions.toList.filterMap (fun t => t.point.map ("q:" ++ ·)))
      ++ r.regimes.toList.map (fun x => "r:" ++ x.1) ++ r.points.toList.map (fun p => "r:" ++ p.referentiel)
      ++ r.lignes.toList.flatMap (fun l => l.traductions.toList.map (fun t => "r:" ++ t.regime))
      ++ r.perimetre.toList.map ("p:" ++ ·) ++ r.points.toList.filterMap (fun p => p.perimetre.map ("p:" ++ ·))
      ++ r.lignes.toList.flatMap (fun l => l.mesures.toList.map ("u:" ++ ·))
      ++ r.points.toList.filterMap (fun p => p.valorimetre.map ("u:" ++ ·))).flatten
  let P := idx (table cles)
  let sorte (s : String) : ProfRegPR64.Sorte :=
    if s == "FLUX" then .flux else if s == "SOLDE" then .solde else .declaration
  let mut c17 : List (String × String) := []
  let mut pointsJ : List Json := []
  for (g, r) in [("A", d.A), ("B", d.B)] do
    let totaux := r.reprises.filter (·.estTotal) |>.map (·.ligne)
    let RP : ProfRegPR64.RegistreP :=
      ⟨0, r.perimetre.map (P ∘ ("p:" ++ ·)), r.regimes.toList.map (fun x => P ("r:" ++ x.1)),
       r.lignes.toList.map fun l => ⟨P ("l:" ++ l.id), totaux.contains l.id, l.mesures.toList.map (P ∘ ("u:" ++ ·))⟩⟩
    let pt (p : PointJ) : ProfRegPR64.Point :=
      ⟨P ("q:" ++ p.id), P ("r:" ++ p.referentiel), sorte p.sorte, p.perimetre.map (P ∘ ("p:" ++ ·)),
       p.valorimetre.map (P ∘ ("u:" ++ ·)), p.lignes.toList.map (P ∘ ("l:" ++ ·))⟩
    let pts := r.points.toList.map pt
    for p in r.points do
      let q := pt p
      pointsJ := pointsJ ++ [Json.mkObj [("registre", Json.str g), ("point", Json.str p.id),
        ("bien_forme", Json.bool (ProfRegPR64.bienForme RP q)), ("adosse", Json.bool (ProfRegPR64.adosse q))]]
      if !ProfRegPR64.referentielChoisi RP q then c17 := c17 ++ [("E1", "[RÉFÉRENTIEL NON CHOISI]")]
      if !ProfRegPR64.declarationVide q then c17 := c17 ++ [("E1", "[POINT DE DÉCLARATION QUI AGRÈGE]")]
      if !ProfRegPR64.dansLeRegistre RP q then c17 := c17 ++ [("E1", "[AGRÉGATION HORS DU REGISTRE]")]
      if !ProfRegPR64.sansTotalRepris RP q then c17 := c17 ++ [("E1", "[TOTAL REPRIS DANS UN AGRÉGAT]")]
      if !ProfRegPR64.perimetreCoherent RP q then c17 := c17 ++ [("E1", "[PÉRIMÈTRE DU POINT CONTREDIT]")]
      if !ProfRegPR64.mesuresDansValorimetre RP q then c17 := c17 ++ [("E1", "[MESURE ABSENTE DU VALORIMÈTRE]")]
      if !ProfRegPR64.adosse q then c17 := c17 ++ [("E4", "[POINT NON ADOSSÉ]")]
    for l in r.lignes do
      for t in l.traductions do
        if referentielsDurabilite.contains t.regime then
          let st : ProfRegPR64.Statut :=
            if t.statut == "TRADUITE" then .traduite (t.point.map (P ∘ ("q:" ++ ·))) else .sansTraduction
          if !ProfRegPR64.statutCoherent pts (P ("r:" ++ t.regime)) (P ("l:" ++ l.id)) st then
            c17 := c17 ++ [("E1", "[STATUT CONTREDIT PAR LES POINTS]")]
  if !pointsJ.isEmpty then champs := champs ++ [("points_de_donnee", Json.arr pointsJ.toArray)]
  for m in ["[RÉFÉRENTIEL NON CHOISI]", "[POINT DE DÉCLARATION QUI AGRÈGE]", "[AGRÉGATION HORS DU REGISTRE]",
            "[TOTAL REPRIS DANS UN AGRÉGAT]", "[PÉRIMÈTRE DU POINT CONTREDIT]", "[MESURE ABSENTE DU VALORIMÈTRE]",
            "[STATUT CONTREDIT PAR LES POINTS]", "[POINT NON ADOSSÉ]"] do
    match c17.find? (·.2 == m) with
    | some (c, _) => effets := effets ++ [⟨"C-17", c, some m⟩]
    | none => pure ()
  -- C-16 (v0.2, décisions D-4b, E-3a, P-b ; PR-63) : journal étendu d'une organisation
  let journalJ (r : RegistreJ) : Option Bool :=
    if r.nature == "organisation" && r.ancrage.communalite.isSome then
      some (ProfRegPR63.admissible (⟨⟨E r.titulaire, []⟩, E r.ecrivant, regimesPR63 K r⟩ : ProfRegPR63.JournalEtendu Nat))
    else none
  let jA := journalJ d.A
  let jB := journalJ d.B
  let jj (o : Option Bool) : Json := match o with | some b => Json.bool b | none => Json.null
  champs := champs ++ [("journal_etendu", Json.mkObj [("A", jj jA), ("B", jj jB)])]
  if jA == some false || jB == some false then
    effets := effets ++ [⟨"C-16", "E1", some "[JOURNAL ÉTENDU NON ADMISSIBLE]"⟩]
  -- C-11 : statut de l'écart (PR-40), information
  match d.B.communication with
  | none => champs := champs ++ [("statut_ecart", Json.null)]
  | some c =>
    let com : ProfRegPR40.Communication :=
      if c == "extraitCommunique" then .extraitCommunique else if c == "nonCommunique" then .nonCommunique else .refuse
    let q := ProfRegPR40.ecartQualifie com RA RB
    champs := champs ++ [("statut_ecart", Json.arr (q.map fun (l, s) =>
      Json.mkObj [("ligne", ligneJson te l), ("statut", Json.str (statutEcartTexte s))]).toArray)]
  return ⟨statutDe effets, effets, Json.mkObj champs, none⟩

/-! ## Contexte de version et reçu complet -/

structure Contexte where
  setEmpreinte : String
  ntarch : String
  arbreManifeste : String
  arbreProfReg : String
  schema : String
  rules : String
  toolchain : String

def decContexte (j : Json) : D Contexte := do
  let c := "contexte"
  pure ⟨← chaine j "set_empreinte" c, ← chaine j "ntarch_sha256" c, ← chaine j "profreg_arbre_manifeste" c,
        ← chaine j "profreg_arbre" c, ← chaine j "schema_sha256" c, ← chaine j "rules_sha256" c,
        ← chaine j "toolchain" c⟩

def contexteJson (c : Contexte) : Json :=
  Json.mkObj [("set_empreinte", Json.str c.setEmpreinte), ("ntarch_sha256", Json.str c.ntarch),
    ("profreg_arbre", Json.str c.arbreProfReg), ("schema_sha256", Json.str c.schema),
    ("rules_sha256", Json.str c.rules), ("toolchain", Json.str c.toolchain)]

def recuJson (id : String) (c : Contexte) (r : Recu) : Json :=
  Json.mkObj [("recu_version", Json.str "mrc-check/0.3"), ("dossier_id", Json.str id),
    ("statut", Json.str r.statut.texte), ("effets", Json.arr (r.effets.map effetJson).toArray),
    ("calculs", r.calculs), ("motif", match r.motif with | some m => Json.str m | none => Json.null),
    ("contexte", contexteJson c),
    ("portee", Json.str "Reçu de contrôle formel : il ne vaut ni validation humaine ni opposabilité.")]

/-- Décodage et contrôle d'un dossier dont la version est admise. -/
def recuDecode (j : Json) (id : String) (c : Contexte) : Json :=
    match decDossier j with
    | .error e => recuJson id c ⟨.donneeManquante, [], Json.null, some e⟩
    | .ok d =>
      if c.arbreManifeste != c.arbreProfReg then
        recuJson id c ⟨.ecartDeVersion, [], Json.null, some "l'arbre de ProfReg compilé diffère de celui du manifeste"⟩
      else if d.ntarch != c.ntarch || d.arbre != c.arbreProfReg then
        recuJson id c ⟨.ecartDeVersion, [], Json.null, some "la référence du dossier (NT-ARCH, ProfReg) diffère de l'état de référence"⟩
      else
        match controler d with
        | .ok r | .error r => recuJson id c r

/-- Point d'entrée pur : texte du dossier, contexte → reçu. -/
def recu (dossier : String) (c : Contexte) : Json :=
  match Json.parse dossier with
  | .error e => recuJson "?" c ⟨.donneeManquante, [], Json.null, some s!"JSON illisible : {e}"⟩
  | .ok j =>
    let id := (j.getObjValAs? String "dossier_id").toOption.getD "?"
    -- E-7.3 (ii) : la version se lit avant le décodage (un dossier d'une autre version n'a pas les champs de celle-ci)
    match (j.getObjValAs? String "schema_version").toOption with
    | some v =>
      if v != versionControlee then
        recuJson id c ⟨.controleNonApplicable, [], Json.null, some s!"schema_version {v} : seul {versionControlee} est contrôlé"⟩
      else recuDecode j id c
    | none => recuDecode j id c

end MrcCheck
