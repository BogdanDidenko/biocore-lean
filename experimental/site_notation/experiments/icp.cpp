// Interval constraint propagation with splitting. Every rounding goes outwards (std::nextafter after each
// operation). A problem is a box and rules "expression in [lo, hi]"; expressions use + - * and square only.
#include <chrono>
#include <cmath>
#include <vector>
using namespace std;
struct I { double l, h; };
static const double INF = INFINITY;
static inline double dn(double x) { return isinf(x) ? x : nextafter(x, -INF); }
static inline double up(double x) { return isinf(x) ? x : nextafter(x, INF); }
static inline double m0(double a, double b) { return (a == 0 || b == 0) ? 0.0 : a * b; }
static inline I add(I a, I b) { return {dn(a.l + b.l), up(a.h + b.h)}; }
static inline I sub(I a, I b) { return {dn(a.l - b.h), up(a.h - b.l)}; }
static inline I mul(I a, I b) {
  double p = m0(a.l, b.l), q = m0(a.l, b.h), r = m0(a.h, b.l), s = m0(a.h, b.h);
  return {dn(min(min(p, q), min(r, s))), up(max(max(p, q), max(r, s)))};
}
static inline I sqr(I a) {
  double p = m0(a.l, a.l), q = m0(a.h, a.h);
  return {(a.l <= 0 && a.h >= 0) ? 0.0 : max(0.0, dn(min(p, q))), up(max(p, q))};
}
static inline I dvd(I a, I b) {
  if (b.l <= 0 && b.h >= 0) return {-INF, INF};
  return mul(a, {dn(1 / b.h), up(1 / b.l)});
}
static inline bool cut(I& a, I b) { a.l = max(a.l, b.l); a.h = min(a.h, b.h); return a.l <= a.h; }
struct Node { int op, a, b; double c; };   // op: 0 constant, 1 variable, 2 +, 3 -, 4 *, 5 square
struct Rule { int first, last; double lo, hi; };
static bool revise(const vector<Node>& N, const Rule& r, vector<I>& box, vector<I>& v) {
  for (int k = r.first; k <= r.last; k++) {
    const Node& n = N[k];
    switch (n.op) {
      case 0: v[k] = {n.c, n.c}; break;
      case 1: v[k] = box[n.a]; break;
      case 2: v[k] = add(v[n.a], v[n.b]); break;
      case 3: v[k] = sub(v[n.a], v[n.b]); break;
      case 4: v[k] = mul(v[n.a], v[n.b]); break;
      default: v[k] = sqr(v[n.a]);
    }
  }
  if (!cut(v[r.last], {r.lo, r.hi})) return false;
  for (int k = r.last; k >= r.first; k--) {
    const Node& n = N[k]; I t = v[k];
    switch (n.op) {
      case 1: if (!cut(box[n.a], t)) return false; break;
      case 2: { I a = v[n.a], b = v[n.b]; if (!cut(v[n.a], sub(t, b)) || !cut(v[n.b], sub(t, a))) return false; break; }
      case 3: { I a = v[n.a], b = v[n.b]; if (!cut(v[n.a], add(t, b)) || !cut(v[n.b], sub(a, t))) return false; break; }
      case 4: { I a = v[n.a], b = v[n.b];
        if (!(b.l <= 0 && b.h >= 0) && !cut(v[n.a], dvd(t, b))) return false;
        if (!(a.l <= 0 && a.h >= 0) && !cut(v[n.b], dvd(t, a))) return false; break; }
      case 5: { double q = t.h < 0 ? -1 : up(sqrt(t.h)), p = t.l > 0 ? max(0.0, dn(sqrt(t.l))) : 0.0; if (q < 0) return false;
        I a = v[n.a], P = a, M = a; bool x = cut(P, {p, q}), y = cut(M, {-q, -p}); if (!x && !y) return false;
        v[n.a] = {y ? M.l : P.l, x ? P.h : M.h}; break; }
    }
  }
  return true;
}
static bool narrow(const vector<Node>& N, const vector<Rule>& R, vector<I>& box, vector<I>& v, int rounds, double gain) {
  for (int t = 0; t < rounds; t++) {
    vector<I> old = box;
    for (const Rule& r : R) if (!revise(N, r, box, v)) return false;
    double best = 0;
    for (size_t i = 0; i < box.size(); i++) { double w = old[i].h - old[i].l; if (w > 0) best = max(best, isinf(w) ? (isinf(box[i].h - box[i].l) ? 0 : 1) : 1 - (box[i].h - box[i].l) / w); }
    if (best < gain) break;
  }
  return true;
}
extern "C" {
// 1: empty (proved); 0: not decided. `box` returns the narrowed first box. small: boxes narrower than this are given up.
int icp_solve(int nv, double* lo, double* hi, int nn, const int* op, const int* a, const int* b, const double* c,
              int nr, const int* first, const int* last, const double* rl, const double* rh,
              double seconds, double small, int split, long* boxes, double* hull_lo, double* hull_hi) {
  vector<Node> N(nn); for (int i = 0; i < nn; i++) N[i] = {op[i], a[i], b[i], c[i]};
  vector<Rule> R(nr); for (int i = 0; i < nr; i++) R[i] = {first[i], last[i], rl[i], rh[i]};
  vector<I> v(nn), box(nv); for (int i = 0; i < nv; i++) box[i] = {lo[i], hi[i]};
  *boxes = 1;
  bool ok = narrow(N, R, box, v, split ? 30 : 2000, split ? 0.1 : 1e-4);
  for (int i = 0; i < nv; i++) { hull_lo[i] = box[i].l; hull_hi[i] = box[i].h; }
  if (!ok) return 1;
  if (!split) return 0;
  auto t0 = chrono::steady_clock::now();
  vector<vector<I>> st{box};
  while (!st.empty()) {
    if (chrono::duration<double>(chrono::steady_clock::now() - t0).count() > seconds) return 0;
    vector<I> x = move(st.back()); st.pop_back();
    int k = 0; double w = -1; for (int i = 0; i < nv; i++) if (x[i].h - x[i].l > w) { w = x[i].h - x[i].l; k = i; }
    if (w < small) return 0;
    double m = (x[k].l + x[k].h) / 2;
    for (int s = 0; s < 2; s++) { vector<I> y = x; if (s) y[k].l = m; else y[k].h = m; ++*boxes; if (narrow(N, R, y, v, 8, 0.1)) st.push_back(move(y)); }
  }
  return 1;
}
}
