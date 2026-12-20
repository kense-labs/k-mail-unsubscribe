---- MODULE Contract ----
\* sync: dea017a34004b69fde4a9c383726bd231757586c
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@dea017a
\* anchor accepted: verification/model.k:5@dea017a
\* anchor post: verification/model.k:5@dea017a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2}
Observed == {2}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@dea017a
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
