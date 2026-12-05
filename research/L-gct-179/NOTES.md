# L-gct-179 notes (7-dim subspace of C^{4x5} with e_1..e_4 vanishing)

> Published copy (2026-12-05): an agent write-up, not a checked proof. Round labels (rNa, rNb) and the files they cite are scratch work that is not published; see README.md here, including "Relation to the project's checked units".



## SUMMARY (verdict: NOT FOUND; no witness.txt)
Exact (proved by hand and/or machine-checked):
- row+column 6-dim example verified (verify.py, ex6_rowcol.txt); a second 6-dim example with cube-root
  entries (ex6_R0_cuberoots.txt) verified exactly.
- Both row+column types are maximal: ex6_rowcol.txt (contains the full zero-sum column) by the exact
  extension test over Q (extend.py: W/L 1-dim) plus second-order failure (try7.txt); the other type
  contains a full zero-sum row and is covered by the theorem below.
- THEOREM (item 10): no 7-dim solution contains the full zero-sum space of a single row
  (key identities machine-checked by check_r0_identities.py).
- 2xn: maximum is n-1 (= m+n-3).
- Z5-invariant structure (item 16): U_0 = 0, d_m + d_{-m} <= 4, d_1 = 4 forces U_2 = U_3 = 0.
Numerical WITH a positive control at the next lower dimension:
- full 4x5 complex d=7: 254 starts, null (best residual 20); control d=6: 5/37.
- real d=7: 150 starts, null (best 12.8); control real d=6: 2/20.
- zero-sum column (C0)+4: 0/30; control C0+3: 9/10.  (R0+3: 0/30, control 10/10, and proved.)
- column-transposition class rows[1^4]xcols[2,1,1,1] at d=7: null; control d=6 hit at once.
- 2D Fourier character subsets (exhaustive, L invariant under row 4-cycle x col 5-cycle): no subset of
  size 5, 6, 7; control d=4: 16 hits.
- small shapes: nothing found at m+n-2 in 2x3, 2x4, 3x3, 3x4, 4x4, 3x5 while m+n-3 is found
  (controls 20/20, 20/20, 5/20, 1/20, 9/20, 1/20 -- 3x4 and 3x5 controls are WEAK). Only 2xn is proved.
- the 7 numerically found 6-solutions tested with secorder.py are maximal.
Numerical WITHOUT a positive control: involution classes rows[2,1,1]xcols[2,1,1,1], rows[2,2]xcols[2,2,1],
  rows[2,1,1]xcols[2,2,1], rows[2,2]xcols[2,1,1,1], rows[2,1,1]xcols[1^5], rows[2,2]xcols[1^5],
  rows[1^4]xcols[2,2,1]; rows[3,1]xcols[3,1,1]; rows[3,1]xcols[1^5]; column 4-cycle; row 4-cycle;
  Z5 column cycle (no Z5-invariant 6 found either); L containing C^4 (x) w_1; d=7 started at 6-solution+v.
NOT completed / not run: rows[2,2]xcols[5] (killed mid-run), rows[2,1,1]xcols[5]; higher-order
  elements (orders 6, 10, 12, 20 with many eigenspaces); exact proof of the zero-sum-column (C0) case.
Conjecture suggested by the data: max dim = m+n-3 (6 for 4x5), so the unit's 7 is likely EMPTY.
Process note: the very first d=6 launch ran ~1 min outside systemd-run; 5-6 processes ran for short periods.

## Setup
- `core.py` numeric e_k and gradients (via 120 injections; e_k = (1/(5-k)!) sum_f E_k(t_{i,f(i)})).
- `verify.py` exact sympy check of a witness file (e_k on generic span element, full polynomial - 120, rank).
- `extend.py` exact extension test: W = {v : e_1(v)=0, grad e_k(l).v=0 for all l in L, k=2..4}.
  Any 7-dim solution containing L lies in L+<v>, v in W. A 7 exists iff some 6 extends.
- `search.py` complex Levenberg-Marquardt on Grassmannian chart B=[I|Y]G, residual = e_k at 400 random points.
- `analyze.py` structure of numerical solutions. `run.sh` = systemd-run wrapper.

## Results so far
1. Row+column 6-dim example verified exactly (`ex6_rowcol.txt`, verify.py: OK).
2. Extension test on it (exact over Q): dim W = 7; the single extra direction v fails at
   second order (e_2(v) = -120 etc., `try7.txt` FAIL). So row+column is a MAXIMAL solution (exact).
3. Reduction (column split t=[c|N]): e_k(t) = e_k(N) + sum_i c_i e_{k-1}(N_{-i}).
   L = {c : sum c = 0} (+) M is a solution iff for N in M: row sums 0, e_2(N_{-i}) = e_3(N_{-i}) = 0
   for every deleted row i, per(N)=0. Family: N rows (a, Ka, 0, 0), K skew, K1=0, sum a=0 gives dim 6
   (row+column is K=0).
4. Numerical LM search, full problem: d=6 hits ~5/40 random starts (slow, singular convergence,
   residual 1e-16..1e-19). Found 6-dim solutions NOT of row+column type: generic element rank 4,
   L meets no row/column space (sol_d6_*.npy). [CORRECTED 2026-12-05, r24a/REVIEW24A.md: WRONG, a 1e-7 threshold
   artefact in analyze.py; after polish (r24a/polish_pc.py) the stored files meet single rows/columns, e.g.
   sol3_d6_s1_32: L∩row2 dim 1, L∩col3 dim 2, L∩col4 dim 1.] All found 6-solutions (incl. reduced-ansatz ones) have
   numerically dim W = dim L + 1 (one extra first-order direction, sv ~ sqrt(residual)), same as
   row+column. d=7 full search: 80 random starts, best residual 24 (no convergence at all).
5. Reduced ansatz R0 (L contains the full zero-sum row space of one row, 4-dim):
   calibration (dim 6 = R0 + 2) 10/10 hits; dim 7 (R0+3) 0/30.
   (A first hand proof here was wrong (assumed row sums of P vanish); the corrected, complete
   proof is item 10.)
6. Reduced ansatz C0 (L contains zero-sum column, 3-dim): calibration dim 6 = C0+3: 9/10 hits;
   dim 7 = C0+4: 0/30 hits (numerical, not proved).
7. Universal first-order direction (OBSERVATION, not explained): at every 6-solution found, W/L is
   1-dim and the extra vector looks J-like. Related identity: per_rect((1+s)J + l) = 120(1+s)^4 for l in L,
   so D_J e_k vanishes on L for k>=2; but e_1(J)=20, so this alone does not put a vector in W.
   Equivalent reformulation: a 7-dim L exists iff there is an 8-dim V containing J on which
   per_rect restricts to a perfect 4th power x^4 (x linear, x(J) != 0); then L = ker x.
   The extra W direction at every 6-solution found is (J-like) and L+<v> fails at 2nd order with
   O(10) residual (`secorder.py`): every numerically found 6-solution is maximal.
8. Zariski tangent dims at 6-solutions (`tangent.py`, numerical, fuzzy): ~12 at C0-type,
   ~15 at R0-type, 3-6 at full-search ones (these converged poorly).
9. All 2D-Fourier character subsets (v_ab = i^{ar} w^{bc}, i.e. L invariant under row 4-cycle x col 5-cycle):
   no subset of size 5, 6 or 7 works (`fourier_subsets.py`, exhaustive, numerical test at random points).
10. THEOREM (exact, by hand; R0 case closed): no solution L that contains the 4-dim space of
    zero-sum matrices supported on one row has dim > 6.  Proof sketch:
    * Write t=[r;P] (row 0, then 3x5 block P). e_k(t) = e_k(P) + sum_j r_j e_{k-1}(P_{-j}).
      Put L = R0 (+) M with M-elements having row 0 = mu*1. Linear-in-r' terms force e_{k-1}(P_{-j})
      independent of j; then e_k(P) = -(6-k) mu e_{k-1}(P) gives e_4(P) = 120 mu^4, but P has 3 rows,
      so mu = 0. Hence e_k(P) = 0 (k=1..3), column sums of P vanish, and (sum identities
      sum_j e_2(P_{-j}) = 3e_2(P), sum_j e_3(P_{-j}) = 2e_3(P)) e_2(P_{-j}) = e_3(P_{-j}) = 0 for all j.
      Conversely these suffice.
    * Columns p_j lie in V3={x in C^3: sum x=0}; write p_j[i] = a_j w^i + b_j w^{-i}, w=e^{2 pi i/3}.
      Then p.q = 3(a_p b_q + a_q b_p), the 3x3 permanent of zero-sum columns is 2 sum_i x_i y_i z_i,
      and sum_i prod_{l in T}(a_l w^i + b_l w^{-i}) = 3(a^T + b^T). The conditions become, with A=sum a,
      B=sum b:  (Q_j) a_j(2b_j - B) = b_j A   and   (C_j) e_3(a_{-j}) + e_3(b_{-j}) = 0,
      as polynomial identities on M (dim M = 3 needed; a_j,b_j are linear forms spanning M*).
    * A,B both nonzero forms: by unique factorisation of (Q_j) each nonzero column has
      (a_j,b_j) = ((A+lB)/2,(B+A/l)/2) or (mA, m B/(2m-1)); all forms lie in span(A,B): rank <= 2.
    * B = 0, A != 0: columns with b_j != 0 have a_j = A/2 (set T, |T| != 1). |T|=0: each a_j is a root
      of z^3 - A z^2 + e2 z - e3, so at most 3 distinct forms f_i with multiplicities n_i; rank 3 would
      force roots = {f1,f2,f3}, sum = A = sum n_i f_i, so all n_i = 1, but sum n_i = 5. |T|=2: C_3,C_4,C_5
      force (a_3,a_4,A) onto a line, rank <= 2. |T|=3: C_4-C_5 gives a_4=a_5=-A/4, then C_1 gives
      -A^3/16 = 0. |T|=4: triple products of b all equal 5A^3/8 -> all b_j equal -> b=0. |T|=5: A=5A/2.
      (A=0, B != 0 symmetric.)
    * A = B = 0: a_j b_j = 0, each column on one isotropic line; split (n+,n-): (5,0): roots of
      z^3+e2 z-e3 with f1+f2+f3=0 -> rank <= 2; (4,1),(3,2) and smaller: products of triples vanish ->
      rank <= 2.  So dim M <= 2 always.  (Numerics agree: R0+3 search 0/30, R0+2 10/10.)
11. L containing C^4 (x) w_1 (the 4-dim Z5-Fourier block u w_1^T, w_1=(1,w5,...,w5^4), on which all e_k
    vanish): even dim 6 = W1 + 2 found 0/12 (best residual 20), so this block does not extend
    (numerical).
12. d=7 LM started at (known 6-solution) + random 7th vector (`search5.py`): converges to local minima
    with residual ~0.2-0.5, never to 0.
13. Sanity checks (advisor): `check_r0_identities.py` (sympy, exact mod W^2+W+1) confirms
    e_3(P_{-j}) = 6(e_3(a_{-j})+e_3(b_{-j})) and e_2(P_{-j}) = 3(a_jB+b_jA-2a_jb_j) - 3(AB - sum a_l b_l).
    End-to-end: `ex6_R0_cuberoots.txt` (zero-sum row 0 + the 2-dim M of the |T|=2 case, cube-root entries)
    passes verify.py exactly (VERDICT OK) -- a 6-dim solution with complex entries, and a test that
    verify.py handles algebraic entries. Positive control for fourier_subsets.py at d=4: 16 hits
    (e.g. all a with fixed b), so item 9's nulls at d=5,6,7 are meaningful.
14. Small-shape ladder (`core_mn.py`, `search_mn.py`, `ladder.sh`, log_ladder.txt), 20 starts each,
    dims m+n-3 (row+column bound) vs m+n-2:
      2x3: 2 -> 20/20, 3 -> 0/20 (min f 3e-3)      2x4: 3 -> 20/20, 4 -> 0/20 (min 3e-3)
      3x3: 3 -> 5/20 (9 with f<1e-6), 4 -> 0/20 (min 7)
      3x4: 4 -> 1/20 (5 with f<1e-6), 5 -> 0/20 (min 1.1)
      4x4: 5 -> 9/20, 6 -> 0/20 (min 19)
      3x5: 5 -> 1/20 (2 with f<1e-6), 6 -> 0/20 (min 1.4)
    2xn maximum n-1 is provable: e_2 = (sum a)(sum b) - a.b has matrix J-I (nonsingular), restricted to
    ker e_1 stays nondegenerate (1^T (J-I)^{-1} 1 != 0), so isotropic dim <= floor((2n-1)/2) = n-1.
    Consistent pattern: max = m+n-3 in every shape tested; 4x5 would be 6.
15. Symmetric ansatz (L invariant under a row x column permutation g; L = sum of pieces in g-eigenspaces;
    all eigen-dimension distributions enumerated, 4 LM starts each; `search4.py`, logs log4_*.txt):
    calibration d=6 for g = transposition of 2 columns: hit (5,1) at once.  d=7 NULL for
    rows[2,1,1]xcols[2,1,1,1], rows[2,2]xcols[2,2,1], rows[2,1,1]xcols[2,2,1], rows[2,2]xcols[2,1,1,1],
    rows[1^4]xcols[2,1,1,1], rows[2,1,1]xcols[1^5], rows[2,2]xcols[1^5], rows[1^4]xcols[2,2,1]
    (best residuals 6..40, never near 0).
16. Z5 (column 5-cycle) invariant L = sum_m U_m (x) w_m: e_k = sum_alpha alpha! E_alpha(u) E_alpha(W)
    (permanental Binet-Cauchy). `z5_EW.py` lists the alpha with E_alpha(W) != 0. Exact consequences:
    U_0 = 0 (pure mode-0 terms force e_1..e_4(u_0)=0); modes m,-m pair through u_m^T (J-I) u_{-m} = 0,
    so d_1+d_4 <= 4, d_2+d_3 <= 4; d_1 = 4 forces U_2 = U_3 = 0 (alpha = (0,3,1,0,0),(0,2,0,1,0)).
    So a Z5-invariant 7 needs {d1+d4, d2+d3} = {4,3}; targeted numerical run over these 40
    distributions: see log4_Z5t.txt.
17. Z5 results (numerical): targeted d=7 run over the 40 admissible distributions (4 starts each):
    NULL, best residual 0.97 at (0,1,1,2,3); 40 more starts on that distribution: best 2.7.
    Z5-invariant dim 6 (46 admissible distributions, 6 starts each): also NULL (best 0.087 at
    (0,2,1,2,1)); reruns with 3000 iterations stop at local minima 0.18 / 1.4 (LM damping blows up;
    no slow singular convergence). Since dropping one dimension inside a graded piece of a
    Z5-invariant 7 gives a Z5-invariant 6, the d=6 null also argues against a Z5-invariant 7.
    No positive control exists in this class (no Z5-invariant 6 known), so treat as uncalibrated.
18. Real search (`search_r.py ... real`): d=6 calibration 2/20 hits; d=7 150 starts, NULL (min 12.8).
    Note: over R a 7-dim solution would be a maximal e_2-isotropic space for signature (12,7) on
    ker e_1, i.e. the graph of a (weighted) isometry from the 7-dim row/column-profile space
    {r 1^T + 1 c^T : sum r = sum c = 0} into the 12-dim doubly-centred space (2e_2 = |p|^2 - 20|r|^2 - 12|c|^2).
19. Full complex d=7 random starts (`search.py 7`): about 233 completed starts in total
    (log_d7_s11/12/21/22.txt), NULL, best residual 20.  Calibration at d=6: about 5/40 hits.
20. More symmetric classes at d=7 (all NULL): rows[3,1]xcols[3,1,1] (best 3.4), rows[1^4]xcols[4,1]
    (best 0.25 at eigen-dims (3,1,1,2); 30 more starts on it: best 0.15; 12 probe starts with 5000
    iterations all stop early at local minima 0.08..48), rows[4]xcols[1^5] (all 104 distributions, 2 starts each, log4_Z4rows.txt: best 5.1).
