---- MODULE Contract ----
\* sync: 81623cf9c8776b603aea0081149b15bc91d02c4d
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@81623cf
\* anchor accepted: verification/model.k:5@81623cf
\* anchor post: verification/model.k:5@81623cf
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,5,9,11}
Observed == {3,5,9,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@81623cf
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
