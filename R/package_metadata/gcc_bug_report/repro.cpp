// Wrong code with g++ -O2 -fno-math-errno (GCC 15.2.0 and GCC 16 trunk), x86_64.
//   g++ -O2 -fno-math-errno repro.cpp && ./a.out ; echo $?     -> prints wrong values, exit 1
// Correct (exit 0) with: -O0/-O1, -O2 without -fno-math-errno, -fno-inline, -fno-tree-pre,
// -fno-tree-forwprop, -fno-thread-jumps, -fno-builtin, -fsanitize=undefined, clang 19/21.
#include <cmath>
#include <cstdio>
inline double fast_erfc_polevl(double x, const double* coef, int degree) {
    double result = coef[0];
    for (int i = 1; i <= degree; ++i) result = result * x + coef[i];
    return result;
}

inline double fast_erfc_p1evl(double x, const double* coef, int degree) {
    double result = x + coef[0];
    for (int i = 1; i < degree; ++i) result = result * x + coef[i];
    return result;
}

inline double fast_erfc(double x) {
    const double ax = std::abs(x);
    if (ax > 5.6) return 0.0;

    static constexpr double P[] = {
        2.46196981473530512524E-10,
        5.64189564831068821977E-1,
        7.46321056442269912687E0,
        4.86371970985681366614E1,
        1.96520832956077098289E2,
        5.26445194995477358631E2,
        9.34528527171957607540E2,
        1.02755188689515710272E3,
        5.57535335369399327526E2
    };
    static constexpr double Q[] = {
        1.32281951154744992508E1,
        8.67072140885989742329E1,
        3.54937778887819891062E2,
        9.75708501743205489753E2,
        1.82390916687909736289E3,
        2.24633760818710981792E3,
        1.65666309194161341348E3,
        5.57535340817727675546E2
    };
    const double y = std::exp(-ax * ax) *
        fast_erfc_polevl(ax, P, 8) / fast_erfc_p1evl(ax, Q, 8);
    return x < 0.0 ? 2.0 - y : y;
}

static constexpr double kSqrt1_2   = 0.7071067811865476;
inline double fast_log_dnorm(double x) {
    constexpr double kLnSqrt2Pi = 0.9189385332046728;
    return -0.5 * x * x - kLnSqrt2Pi;
}

inline double fast_log_pnorm(double x) {
    if (x >= 0.0) return std::log1p(-0.5 * fast_erfc(x * kSqrt1_2));
    if (x >= -20.0) return std::log(0.5 * fast_erfc(-x * kSqrt1_2));

    return 0.0;
}

static inline double log_pnorm_lower(double x) { if (x > -6.0 && x < 6.0) return std::log(0.5 * fast_erfc(-x * kSqrt1_2)); return fast_log_pnorm(x); }
static inline double log_pnorm_upper(double x) { if (x > -6.0 && x < 6.0) return std::log(0.5 * fast_erfc(x * kSqrt1_2)); return fast_log_pnorm(-x); }
__attribute__((noinline)) void run(const double* eta, int n, double* lqo) {
  for (int i = 0; i < n; ++i) { const double lp = log_pnorm_lower(eta[i]); const double lq = log_pnorm_upper(eta[i]); lqo[i] = lq + 0 * lp; }
}
int main() { double eta[3] = {2.156251947, 3.94671681, 4.05522983}, lq[3]; run(eta, 3, lq);
  const double ref[3] = {-4.16485296, -10.13630051, -10.59493555}; int bad = 0;
  for (int i = 0; i < 3; ++i) { printf("%.9f expected %.8f\n", lq[i], ref[i]); bad |= std::abs(lq[i] - ref[i]) > 1e-6; }
  return bad; }
