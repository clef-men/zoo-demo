Require Import zoo.prelude.
Require Import zoo.iris.base_logic.lib.excl.
Require Import zoo.base.
Require Export zoo_demo.mutex__spec.
Require Import zoo_demo.mutex__types.
Require Import zoo.options.

Implicit Type b : bool.
Implicit Type l : location.
Implicit Type t : val.

Zoo global :=
  { locked : excl unitO
  }.

Section mutex۰G.
  Context `{mutex۰G : MutexG Σ}.

  Implicit Type γ : gname.

  #[local] Definition locked γ :=
    excl γ ().

  #[local] Definition inv۰inner l γ P : iProp Σ :=
    ∃ b,
    l ↦ᵣ #b ∗
    match b with
    | true =>
        True
    | false =>
        locked γ ∗
        P
    end.
  Please Definition mutex۰inv t P : iProp Σ :=
    ∃ l γ,
    ⌜t = #l⌝ ∗
    l ↪ γ ∗
    inv nroot (inv۰inner l γ P).
  #[local] Instance : CustomIpat "inv" :=
    " ( %l
      & %γ
      & ->
      & #Hmeta
      & #Hinv
      )
    ".

  Please Definition mutex۰locked t : iProp Σ :=
    ∃ l γ,
    ⌜t = #l⌝ ∗
    l ↪ γ ∗
    locked γ.
  #[local] Instance : CustomIpat "locked" :=
    " ( %l{;_}
      & %γ{;_}
      & %Heq{}
      & #Hmeta{_{}}
      & Hlocked{_{}}
      )
    ".

  #[global] Instance mutex۰invｰcontractive t :
    Contractive (mutex۰inv t).
  Proof.
    rewrite /mutex۰inv /inv۰inner.
    solve_contractive.
  Qed.
  #[global] Instance mutex۰invｰne t :
    NonExpansive (mutex۰inv t).
  Proof.
    apply _.
  Qed.
  #[global] Instance mutex۰invｰproper t :
    Proper ((≡) ==> (≡)) (mutex۰inv t).
  Proof.
    apply _.
  Qed.

  Zoo derive Timeless for mutex۰locked.

  Zoo derive Persistent for mutex۰inv.

  Lemma mutex۰lockedｰexclusive t :
    mutex۰locked t -∗
    mutex۰locked t -∗
    False.
  Proof.
    iIntros "(:locked =1) (:locked =2)". simp.
    iDestruct (metaｰagree with "Hmeta_1 Hmeta_2") as %<-.
    iApply (exclｰexclusive with "Hlocked_1 Hlocked_2").
  Qed.

  Lemma mutex٠createｰspec :
    ⊢ mutex٠create۰specification mutex۰inv.
  Proof.
    iIntros "%P !> %Φ HP HΦ".

    wp۰rec.
    wp۰ref l as "Hl" meta:"Hmeta".

    iMod exclｰalloc as "(%γ & Hlocked)".
    iMod (metaｰset γ with "Hmeta") as "#Hmeta"; first done.

    iApply "HΦ".
    iExists l, γ. iStep 2.
    iApply inv_alloc.
    iExists false. iFrame.
  Qed.

  Lemma mutex٠lockｰspec :
    ⊢ mutex٠lock۰specification mutex۰inv mutex۰locked.
  Proof.
    iIntros "%t %P !> %Φ (:inv) HΦ".
    iLöb as "HLöb".

    wp۰rec. wp۰pures.

    wp۰bind (𝗰𝗮𝘀 _ _ _)%E.
    iInv "Hinv" as "(%b & Hl & Hb)".
    destruct b.

    - wp۰cas as _ | [=].
      iSplitR "HΦ"; first iSteps.
      iModIntro.

      wp۰pures.
      iApply ("HLöb" with "HΦ").

    - iSteps.
  Qed.

  Lemma mutex٠unlockｰspec :
    ⊢ mutex٠unlock۰specification mutex۰inv mutex۰locked.
  Proof.
    iIntros "%t %P !> %Φ ((:inv) & (:locked =1) & HP) HΦ". simp.
    iDestruct (metaｰagree with "Hmeta Hmeta_1") as %<-. iClear "Hmeta_1".
    iSteps.
  Qed.
End mutex۰G.

Require zoo_demo.mutex__opaque.

Please opacify.
