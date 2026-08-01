# Polylogarithmic sunset control calculation

This note reproduces the sunset comparison needed in the paper.  The source is
James C. Matthew's 2020 thesis, *Diagrammatic Coaction of Two-Loop Feynman
Integrals*, and its expanded publication with Abreu, Britto, Duhr and Gardi,
[*The diagrammatic coaction beyond one
loop*](https://arxiv.org/abs/2106.01280), JHEP 10 (2021) 131.  The executable
check is [`verify_polylog_sunset_comparison.wls`](verify_polylog_sunset_comparison.wls).

The terminology is potentially confusing.  The published paper's **one-mass
sunset** has one massive and two massless propagators.  Its **two-mass sunset**
has two massive and one massless propagator.  Both families expand in multiple
polylogarithms.  The second is the example relevant to the question of whether
maximal cuts span the full solution space.

## One massive propagator: why the relation works

Set $m^2=1$ and $z=p^2/m^2$.  The two pure master integrals are

\[
\begin{aligned}
S^{(1)}={}&(1-z)e^{2\gamma_E\epsilon}
 \Gamma(1+2\epsilon)\Gamma(1-\epsilon)\Gamma(1+\epsilon)
 {}_2F_1(1+2\epsilon,1+\epsilon;1-\epsilon;z),\\
S^{(2)}={}&e^{2\gamma_E\epsilon}
 \Gamma(1+2\epsilon)\Gamma(1-\epsilon)\Gamma(1+\epsilon)
 {}_2F_1(2\epsilon,\epsilon;1-\epsilon;z).
\end{aligned}
\]

Let $C_1$ and $C_2$ denote the two dual maximal contours of the published
paper.  In both components, the definition of $C_2$ subtracts the $C_1$
term.  Their sum is therefore the remaining Gauss function.  Pfaff's
transformation gives

\[
\begin{aligned}
{}_2F_1\!\left(-2\epsilon,1+2\epsilon;1-\epsilon;
 \frac{z}{z-1}\right)
 &=(1-z)^{1+2\epsilon}
 {}_2F_1(1+\epsilon,1+2\epsilon;1-\epsilon;z),\\
{}_2F_1\!\left(1-2\epsilon,2\epsilon;1-\epsilon;
 \frac{z}{z-1}\right)
 &=(1-z)^{2\epsilon}
 {}_2F_1(\epsilon,2\epsilon;1-\epsilon;z).
\end{aligned}
\]

For $0<z<1$ and $\arg(z-1)=+\pi$, both master components consequently
obey the exact relation

\[
 C_1S^{(i)}+C_2S^{(i)}
 =e^{-2\pi i\epsilon}
   \frac{1}{\Gamma(1-2\epsilon)\Gamma(1+2\epsilon)}S^{(i)}
 =e^{-2\pi i\epsilon}\frac{\sin(2\pi\epsilon)}{2\pi\epsilon}S^{(i)}.
\]

The opposite rim conjugates the phase.  Every nonconstant term in the
$\epsilon$-expansion of the prefactor belongs to the full
$i\pi\mathcal A$ ideal.  This proves, rather than merely tests at leading
order,

\[
 S^{(i)}=C_1S^{(i)}+C_2S^{(i)}\pmod {i\pi}.
\]

The distinction matters when comparing sources.  Equations (5.46) of the
2020 thesis display the sum without the qualifier modulo $i\pi$.  On a fixed
principal rim that literal equality is too strong: the phase/sine factor
above remains.  Equation (4.20) of the 2021 paper includes the quotient and
is the correct branch-independent statement.

The Wolfram script checks this connection at 150-digit working precision for
both masters and at two kinematic points.  It also differentiates the uncut
column and both maximal-cut columns and verifies that all three obey the same
two-by-two differential system.  For the explicit rim convention

\[
 \operatorname{Disc}_+S(z)=S(z+i0)-S(z-i0),\qquad z>1,
\]

direct 150-digit evaluation gives the all-$\epsilon$ identity

\[
 \operatorname{Disc}_+ S^{(i)}=8\pi i\epsilon\,C_1S^{(i)}.
\]

Reversing the rim difference reverses the sign.  Dividing by $2\pi i$
leaves the relative coefficient $4\epsilon$; the opposite orientation gives
the $-4\epsilon$ convention displayed in the published paper.  Its symbol
$\sim$ deliberately left the overall definition of the discontinuity open.

This case is special for a simple reason: both pinches are scaleless.  There
are two master integrals, both in the top sector, and the two maximal contours
already form a basis of the full solution space.  The result is not a generic
consequence of polylogarithmicity.

## Two massive and one massless propagator: the control obstruction

The two-mass sunset remains polylogarithmic, but its master vector is

\[
 \vec S=(S^{(1)},S^{(2)},S^{(3)},J)^T,
\]

where $J$ is the double-tadpole subtopology.  With
$z_i=m_i^2/p^2$, the two first-order systems have the form

\[
 \theta\vec S=\epsilon\mathcal A\vec S,
 \qquad
 \phi\vec S=\epsilon\mathcal B\vec S.
\]

The last row of each matrix is exactly

\[
 (0,0,0,-1).
\]

A maximal cut also cuts the massless third propagator, which is absent from
$J$, and therefore every maximal-cut column has fourth component zero:

\[
 C_{123}^{(a)}\vec S
 =\bigl(C_{123}^{(a)}S^{(1)},C_{123}^{(a)}S^{(2)},
        C_{123}^{(a)}S^{(3)},0\bigr)^T.
\]

No linear combination of such columns can reproduce a contour with nonzero
$J$ component.  There are three independent maximal contours and a fourth
independent contour $C_{12}$ cutting only the two massive propagators.  The
coaction correspondingly pairs $J$ with a deformation containing
$C_{12}$ and the three maximal cuts.

The same conclusion is visible directly in the scalar Appell-$F_4$ system.
The full local solution space has four branches,

\[
\begin{aligned}
F_4(1+2\epsilon,1+3\epsilon;1+\epsilon,1+\epsilon;z_1,z_2),&\\
z_1^{-\epsilon}F_4(1+2\epsilon,1+\epsilon;
                    1-\epsilon,1+\epsilon;z_1,z_2),&\\
z_2^{-\epsilon}F_4(1+2\epsilon,1+\epsilon;
                    1+\epsilon,1-\epsilon;z_1,z_2),&\\
z_1^{-\epsilon}z_2^{-\epsilon}F_4(1+\epsilon,1;
                    1-\epsilon,1-\epsilon;z_1,z_2).&
\end{aligned}
\]

Maximal cuts obey one additional differential operator

\[
\mathcal D_3=\theta\phi-
 \frac{1+2\epsilon}{\lambda(1,z_1,z_2)}
 \left[z_2(1+3z_1-z_2)\theta
 +z_1(1-z_1+3z_2)\phi
 +2(1+3\epsilon)z_1z_2\right].
\]

Using exact differentiation identities for $F_4$, the script verifies at
150-digit working precision that $\mathcal D_3$ annihilates the first three
branches and does not annihilate the fourth.  Thus the fourth branch is the
non-maximal, subtopology direction.  This is a numerical check of an exact
sector statement, not a PSLQ inference.

## Diagnosis

There is no conflict between the polylogarithmic result and the unequal-mass
elliptic calculation.

- In the one-mass degeneration, all subtopologies are scaleless, so two
  maximal contours span the two-dimensional full space.
- In the two-mass polylogarithmic family, a double-tadpole survives.  Three
  maximal contours span only the three-dimensional top-sector subsystem; the
  fourth direction requires $C_{12}$.
- In the fully massive unequal-mass family, maximal contours likewise vanish
  on the lower-sector projection.  They span the top-sector projection but
  cannot span the complete period vector.

Ellipticity changes the functions and the top-sector period geometry.  It is
not what causes the maximal-cut spanning relation to fail.  The decisive fact
is whether pinched subtopologies survive.

## Typographical issue in the source

The conceptual relations withstand the checks.  There is, however, one
harmless transcription error in the published paper.  In the last term of
eq. (4.13), the denominator is printed as
$(p^2)^{-1+2\epsilon}$.  That term is supposed to repeat
$-C_{123}^{(1)}S^{(2)}$, so the denominator must be
$(p^2)^{1-2\epsilon}$, as it is in eq. (C.8).  The executable check records
the nonzero discrepancy produced by the printed exponent.  It does not affect
the coaction or the cut-space conclusions.
