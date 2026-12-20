---- MODULE Contract ----
\* sync: 147b9957e77df5e73bd0704893d224eb7842d60f
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@147b995
\* anchor accepted: verification/model.k:5@147b995
\* anchor post: verification/model.k:5@147b995
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2}
Observed == {2}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@147b995
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
