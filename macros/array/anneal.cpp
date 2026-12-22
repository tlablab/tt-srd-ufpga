// Simulated annealing of one row of cells for place_glue.py: total horizontal wire length, plus a penalty where many nets
// pass the same point. stdin: seconds seed limit t0 | sites cells nets | per cell: sites width x flip (x < 0: random start)
// | per net: k (cell offset)*k  f fixed*f  a alternative*a. stdout: cost length most | per cell: x flip
#include <chrono>
#include <cmath>
#include <cstdio>
#include <random>
#include <vector>
#include <algorithm>
using namespace std;
struct Net { vector<pair<int, double>> pins; vector<double> fixed, near; };
#ifndef WEIGHT
#define WEIGHT .6
#endif
const double SITE = .48, X0 = 2.88;
int S, C, K; double limit_; vector<int> W; vector<double> WU; vector<Net> N;
static double eval(const vector<int>& seq, const vector<char>& flip, vector<double>& X, double* len = 0, int* most = 0) {
  static thread_local vector<int> d; d.assign(S + 2, 0); int x = 0; double t = 0, over = 0;
  for (int i : seq) if (i >= 0) { X[i] = X0 + x * SITE; x += W[i]; } else x -= i;
  for (auto& n : N) {
    double a = 1e9, b = -1e9;
    for (auto& p : n.pins) { double v = X[p.first] + (flip[p.first] ? WU[p.first] - p.second : p.second); a = min(a, v); b = max(b, v); }
    for (double v : n.fixed) { a = min(a, v); b = max(b, v); }
    if (!n.near.empty()) { double g = 1e9, q = 0; for (double v : n.near) { double e = max({a - v, v - b, 0.}); if (e < g) g = e, q = v; } a = min(a, q); b = max(b, q); }
    t += b - a; int i = max(0, min(S, int((a - X0) / SITE))), j = max(0, min(S, int((b - X0) / SITE))); if (j > i) d[i]++, d[j]--;
  }
  int c = 0, m = 0; for (int i = 0; i < S; i++) { c += d[i]; m = max(m, c); double o = c - limit_; if (o > 0) over += o * o; }
  if (len) *len = t; if (most) *most = m; return t + WEIGHT * over;
}
int main() {
  double sec, T0; int seed; if (scanf("%lf %d %lf %lf %d %d %d", &sec, &seed, &limit_, &T0, &S, &C, &K) != 7) return 1;
  W.resize(C); WU.resize(C); N.resize(K); vector<double> X(C), start(C); vector<char> flip(C); vector<int> seq; mt19937 r(seed); auto U = [&] { return r() / 4294967296.; };
  int used = 0; for (int i = 0; i < C; i++) { int f; if (scanf("%d %lf %lf %d", &W[i], &WU[i], &start[i], &f) != 4) return 1; flip[i] = f; used += W[i]; }
  for (auto& n : N) { int k; double v; if (scanf("%d", &k) != 1) return 1; while (k--) { int i; if (scanf("%d %lf", &i, &v) != 2) return 1; n.pins.push_back({i, v}); }
    for (auto* L : {&n.fixed, &n.near}) { if (scanf("%d", &k) != 1) return 1; while (k--) { if (scanf("%lf", &v) != 1) return 1; L->push_back(v); } } }
  if (start[0] < 0) {
    for (int i = 0; i < C; i++) seq.push_back(i), flip[i] = r() & 1;
    shuffle(seq.begin(), seq.end(), r); for (int i = 0; i < S - used; i++) seq.insert(seq.begin() + r() % (seq.size() + 1), -1);
  } else {
    vector<int> o(C); for (int i = 0; i < C; i++) o[i] = i;
    sort(o.begin(), o.end(), [&](int a, int b) { return start[a] < start[b]; }); int x = 0;
    for (int i : o) { int s = lround((start[i] - X0) / SITE); while (x < s) seq.push_back(-1), x++; seq.push_back(i); x += W[i]; }
    while (x < S) seq.push_back(-1), x++;
  }
  double c = eval(seq, flip, X), best = c; auto bs = seq; auto bf = flip; auto t0 = chrono::steady_clock::now(); double T = T0, f = 0; int n = seq.size();
  for (long it = 0;; it++) {
    if (it % 256 == 0) { f = chrono::duration<double>(chrono::steady_clock::now() - t0).count() / sec; if (f > 1) break; T = T0 * pow(.05 / T0, f); }
    double q = U(); int i = r() % n, j = r() % n, kind;
    if (q < .15) { i = r() % C; flip[i] ^= 1; kind = 0; }
    else if (q < .5) { swap(seq[i], seq[j]); kind = 1; }
    else { int w = 1 + int(60 * (1 - f)); if (q < .9) j = max(0, min(n - 1, i + int(r() % (2 * w + 1)) - w));
      if (i < j) rotate(seq.begin() + i, seq.begin() + i + 1, seq.begin() + j + 1); else rotate(seq.begin() + j, seq.begin() + i, seq.begin() + i + 1); kind = 2; }
    double e = eval(seq, flip, X);
    if (e <= c || U() < exp((c - e) / T)) { c = e; if (c < best) best = c, bs = seq, bf = flip; }
    else if (kind == 0) flip[i] ^= 1;
    else if (kind == 1) swap(seq[i], seq[j]);
    else if (i < j) rotate(seq.begin() + i, seq.begin() + j, seq.begin() + j + 1);
    else rotate(seq.begin() + j, seq.begin() + j + 1, seq.begin() + i + 1);
  }
  double len; int most; eval(bs, bf, X, &len, &most); printf("%.3f %.1f %d\n", best, len, most); for (int i = 0; i < C; i++) printf("%.2f %d\n", X[i], bf[i]);
}
