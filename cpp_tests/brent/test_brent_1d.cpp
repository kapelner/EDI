// edi_brent_root() / edi_brent_minimize() (R/EDI/src/_helper_functions_core.h) against R's uniroot() / optimize().
//
// Reference values were computed with R 4.x by this script (each test function below has the same body in R):
//   rf <- list(cubic = list(function(x) x^3 - 2*x - 5, 2, 3), ...)        # the ROOT_FUNS table below
//   for (nm in names(rf)) for (tol in c(1e-4, 1e-6, 1e-8, 1e-10, 1e-12)) {
//     r <- suppressWarnings(uniroot(rf[[nm]][[1]], c(rf[[nm]][[2]], rf[[nm]][[3]]), tol = tol, maxiter = 1000))
//     cat(sprintf('{"%s", %.0e, %.17g, %d, %.17g},\n', nm, tol, r$root, r$iter, r$estim.prec)) }
//   mf <- list(quad = list(function(x) (x - 1/3)^2, 0, 1), ...)           # the MIN_FUNS table below
//   for (nm in names(mf)) for (tol in ...) {
//     n <- 0L; g <- function(x) { n <<- n + 1L; mf[[nm]][[1]](x) }
//     o <- suppressWarnings(optimize(g, c(mf[[nm]][[2]], mf[[nm]][[3]]), tol = tol))
//     cat(sprintf('{"%s", %.0e, %.17g, %d},\n', nm, tol, o$minimum, n - 2L)) }   # n - 2: initial + final f(xmin)
// R's uniroot is the Keselyov/R variant of zeroin (resets the contrapoint differently from Brent's `zero`), so root
// iteration counts can differ by a few; roots must agree within tol. The minimizer is the same algorithm as R's
// Brent_fmin, so xmin and the evaluation count are expected to match exactly.

#include "_helper_functions_core.h"

#include <catch_amalgamated.hpp>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <functional>
#include <limits>
#include <map>
#include <string>

namespace {

constexpr double kInf = std::numeric_limits<double>::infinity();
constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();
const double kEps = std::numeric_limits<double>::epsilon();

double pnorm_lower(double z) { return 0.5 * std::erfc(-z / std::sqrt(2.0)); }

struct Fun1 { std::function<double(double)> f; double a, b; };

const std::map<std::string, Fun1>& root_funs() {
    static const std::map<std::string, Fun1> m = {
        {"cubic", {[](double x) { return x * x * x - 2 * x - 5; }, 2, 3}},
        {"sqrt2", {[](double x) { return x * x - 2; }, 0, 2}},
        {"exp", {[](double x) { return std::exp(x) - 2; }, -1, 3}},
        {"log", {[](double x) { return std::log(x); }, 0.1, 5}},
        {"cosx", {[](double x) { return std::cos(x) - x; }, 0, 1}},
        {"sinpi", {[](double x) { return std::sin(x); }, 3, 4}},
        {"steep", {[](double x) { return std::atan(1e6 * (x - 0.3)); }, 0, 1}},
        {"flat9", {[](double x) { return std::pow(x - 0.5, 9); }, 0, 1.3}},
        {"tangent", {[](double x) { return x * x - 1e-10; }, 0, 1}},
        {"step", {[](double x) { return x < 0.37 ? -1.0 : 1.0; }, 0, 1}},
        {"pole", {[](double x) { return 1 / (x - 0.5); }, 0, 1}},
        {"infregion", {[](double x) { return (x > 0.3 && x < 0.7) ? kInf : x - 0.5; }, 0, 1}},
        {"tiny", {[](double x) { return x - 1 - 3e-11; }, 1 - 1e-10, 1 + 1e-10}},
        {"wide", {[](double x) { return x - 12345.678; }, -1e6, 1e6}},
        {"wideexp", {[](double x) { return std::exp(x) - 1e10; }, -100, 100}},
        // Shapes like the CI-inversion target f(delta) = p(delta) - alpha (smooth, expensive in real use).
        {"p_normal", {[](double d) { return 2 * pnorm_lower(-std::fabs((1 - d) / 0.5)) - 0.05; }, 1, 3}},
        {"p_normal_wide", {[](double d) { return 2 * pnorm_lower(-std::fabs((1 - d) / 0.5)) - 0.05; }, 1, 17}},
        {"p_logistic", {[](double d) { return 1 / (1 + std::exp((d - 2) / 0.1)) - 0.05; }, 0, 5}},
        {"p_flat_tail", {[](double d) { return 2 * pnorm_lower(-d) - 1e-6; }, 0, 10}},
        {"p_cauchy_tail", {[](double d) { return 1 / (1 + d * d) - 0.05; }, 0, 100}},
        {"p_noisy", {[](double d) { return 2 * pnorm_lower(-d) + 1e-9 * std::sin(1e4 * d) - 0.05; }, 0, 4}},
        {"p_steep", {[](double d) { return pnorm_lower(-(d - 1) / 1e-3) - 0.05; }, 0, 2}},
        {"p_stretched", {[](double d) { return std::exp(-std::pow(d, 1.5)) - 0.05; }, 0, 10}},
        // pchisq((d - 0.3)^2 / 0.04, 1, lower.tail = FALSE) = erfc(sqrt(x / 2))
        {"p_chisq_lr", {[](double d) { return std::erfc(std::sqrt((d - 0.3) * (d - 0.3) / 0.04 / 2)) - 0.01; }, 0.3, 2.3}},
    };
    return m;
}

const std::map<std::string, Fun1>& min_funs() {
    static const std::map<std::string, Fun1> m = {
        {"quad", {[](double x) { return (x - 1.0 / 3) * (x - 1.0 / 3); }, 0, 1}},
        {"sin", {[](double x) { return std::sin(x); }, 0, 2 * M_PI}},
        {"multimodal", {[](double x) { return std::sin(5 * x) + x / 5; }, -3, 3}},
        // optimize()'s help-page example of a function it gets wrong: both must stop at the same wrong point.
        {"docex", {[](double x) { return x > -1 ? (x < 4 ? std::exp(-1 / std::fabs(x - 1)) : 10.0) : 10.0; }, -4, 20}},
        {"boundary", {[](double x) { return std::exp(x); }, 0, 1}},
        {"absval", {[](double x) { return std::fabs(x - 0.7); }, 0, 1}},
        {"quartic", {[](double x) { return std::pow(x - 0.2, 4); }, -1, 1}},
        {"logx", {[](double x) { return x - std::log(x); }, 0.01, 10}},
        {"infregion", {[](double x) { return x < 0.2 ? kInf : (x - 0.5) * (x - 0.5); }, 0, 1}},
        {"tiny", {[](double x) { return (x - 1 - 3e-9) * (x - 1 - 3e-9); }, 1, 1 + 1e-8}},
        {"wide", {[](double x) { return (x - 123.4) * (x - 123.4); }, -1e6, 1e6}},
    };
    return m;
}

// True roots: closed forms, or uniroot(f, interval, tol = 1e-15, maxiter = 10000)$root. The p(delta) cases in R:
//   p_normal = function(d) 2*pnorm(-abs((1-d)/0.5)) - 0.05; p_logistic = function(d) 1/(1+exp((d-2)/0.1)) - 0.05;
//   p_flat_tail = function(d) 2*pnorm(-d) - 1e-6; p_cauchy_tail = function(d) 1/(1+d^2) - 0.05;
//   p_noisy = function(d) 2*pnorm(-d) + 1e-9*sin(1e4*d) - 0.05; p_steep = function(d) pnorm(-(d-1)/1e-3) - 0.05;
//   p_stretched = function(d) exp(-d^1.5) - 0.05;
//   p_chisq_lr = function(d) pchisq((d-0.3)^2/0.04, 1, lower.tail=FALSE) - 0.01 (intervals as in root_funs()).
const std::map<std::string, double> kTrueRoots = {
    {"cubic", 2.0945514815423265}, {"sqrt2", 1.4142135623730951}, {"exp", 0.69314718055994531},
    {"log", 1.0}, {"cosx", 0.73908513321516067}, {"sinpi", 3.1415926535897931}, {"steep", 0.3},
    {"flat9", 0.5}, {"tangent", 1e-5}, {"step", 0.37}, {"pole", 0.5}, {"infregion", 0.3},
    {"tiny", 1.00000000003}, {"wide", 12345.678}, {"wideexp", 23.025850929940457},
    {"p_normal", 1.9799819922700272},
    {"p_normal_wide", 1.9799819922700272},
    {"p_logistic", 2.2944438979166439},
    {"p_flat_tail", 4.8916384756985902},
    {"p_cauchy_tail", 4.358898943540674},
    {"p_noisy", 1.9599639904130719},
    {"p_steep", 1.0016448536269515},
    {"p_stretched", 2.0781106375345568},
    {"p_chisq_lr", 0.81516586070978014},
};

struct RootRef { const char* name; double tol; double root; int iter; double estim_prec; };
struct MinRef { const char* name; double tol; double xmin; int iter; };

const RootRef kRootRefs[] = {
    {"cubic", 1e-04, 2.0945512665841388, 5, 5.0973519992947303e-05},
    {"cubic", 1e-06, 2.0945512665841388, 6, 5.000000009580674e-07},
    {"cubic", 1e-08, 2.0945514815361843, 7, 5.0000008577910648e-09},
    {"cubic", 1e-10, 2.0945514815361843, 7, 5.000089231543825e-11},
    {"cubic", 1e-12, 2.0945514815423265, 8, 5.0093262871087063e-13},
    {"sqrt2", 1e-04, 1.4142133199955025, 6, 5.0000000000549605e-05},
    {"sqrt2", 1e-06, 1.4142133199955025, 6, 5.000000007360228e-07},
    {"sqrt2", 1e-08, 1.4142135623731364, 7, 5.0000006357464599e-09},
    {"sqrt2", 1e-10, 1.4142135623731364, 7, 5.0000670270833325e-11},
    {"sqrt2", 1e-12, 1.4142135623731364, 7, 5.007105841059456e-13},
    {"exp", 1e-04, 0.69314680808842588, 8, 5.000000000032756e-05},
    {"exp", 1e-06, 0.69314730808842617, 8, 5.0000000029193359e-07},
    {"exp", 1e-08, 0.69314718056003777, 9, 5.0000003026795525e-09},
    {"exp", 1e-10, 0.69314718056003777, 9, 5.0000337203925938e-11},
    {"exp", 1e-12, 0.69314718056003777, 9, 5.0026649489609554e-13},
    {"log", 1e-04, 0.99999465494045203, 7, 5.0000000000438583e-05},
    {"log", 1e-06, 1.0000000106377172, 8, 5.0000000040295589e-07},
    {"log", 1e-08, 1.0000000000000284, 9, 5.000000413701855e-09},
    {"log", 1e-10, 1.0000000000000284, 9, 5.00004482262284e-11},
    {"log", 1e-12, 1.0000000000000284, 9, 5.0048853950102057e-13},
    {"cosx", 1e-04, 0.73909105828536981, 4, 5.000000000032756e-05},
    {"cosx", 1e-06, 0.73908512956477512, 5, 5.0000000029193359e-07},
    {"cosx", 1e-08, 0.73908513456477543, 5, 5.0000003026795525e-09},
    {"cosx", 1e-10, 0.7390851332151559, 6, 5.0000337203925938e-11},
    {"cosx", 1e-12, 0.7390851332151559, 6, 5.0037751719855805e-13},
    {"sinpi", 1e-04, 3.141596255589151, 3, 5.0000000001215739e-05},
    {"sinpi", 1e-06, 3.1415926554589646, 4, 5.0000000140215661e-07},
    {"sinpi", 1e-08, 3.1415926554589646, 4, 5.0000013018802747e-09},
    {"sinpi", 1e-10, 3.1415926535897931, 5, 5.00013364046481e-11},
    {"sinpi", 1e-12, 3.1415926535897931, 5, 5.0137671792072069e-13},
    {"steep", 1e-04, 0.29998784240214083, 14, 6.0450826886659925e-05},
    {"steep", 1e-06, 0.30000036700196914, 19, 9.3605905832072622e-07},
    {"steep", 1e-08, 0.30000000049640746, 22, 5.0000001361460988e-09},
    {"steep", 1e-10, 0.29999999999997778, 23, 5.0000115159321012e-11},
    {"steep", 1e-12, 0.29999999999997778, 23, 5.0015547259363302e-13},
    {"flat9", 1e-04, 0.50002103884195781, 25, 5.0000000000216538e-05},
    {"flat9", 1e-06, 0.50000013601221949, 41, 5.0000000018091129e-07},
    {"flat9", 1e-08, 0.49999999763870673, 56, 5.0000001916572501e-09},
    {"flat9", 1e-10, 0.50000000000264211, 68, 5.0000226181623475e-11},
    {"flat9", 1e-12, 0.49999999999982719, 75, 5.0021098374486428e-13},
    {"tangent", 1e-04, 0, 1, 5.0000000000000002e-05},
    {"tangent", 1e-06, 9.9164638177504096e-06, 37, 5.0000000000000368e-07},
    {"tangent", 1e-08, 9.9998998133374662e-06, 37, 7.3706809253213149e-09},
    {"tangent", 1e-10, 9.9999999635084628e-06, 39, 5.0000000005191833e-11},
    {"tangent", 1e-12, 9.9999999635084628e-06, 39, 5.0000000477836218e-13},
    {"step", 1e-04, 0.37005615234375, 14, 6.103515625e-05},
    {"step", 1e-06, 0.36999988555908203, 20, 9.5367431640625e-07},
    {"step", 1e-08, 0.36999999731779099, 27, 7.4505805969238281e-09},
    {"step", 1e-10, 0.37000000005355105, 34, 5.8207660913467407e-11},
    {"step", 1e-12, 0.36999999999989086, 40, 9.0949470177292824e-13},
    {"pole", 1e-04, 0.49993897094726564, 15, 6.1029052734362654e-05},
    {"pole", 1e-06, 0.49999904632663728, 21, 9.5367336272467185e-07},
    {"pole", 1e-08, 0.49999999254941951, 28, 7.4505804859015257e-09},
    {"pole", 1e-10, 0.49999999994179234, 35, 5.8207660913467407e-11},
    {"pole", 1e-12, 0.49999999999909051, 41, 9.0949470177292824e-13},
    {"infregion", 1e-04, 0.29995869140625026, 19, 5.0000000000105516e-05},
    {"infregion", 1e-06, 0.29999951971244859, 30, 7.7867412562326876e-07},
    {"infregion", 1e-08, 0.29999999471628525, 41, 5.4011609074144928e-09},
    {"infregion", 1e-10, 0.29999999995240578, 50, 5.7665205943635556e-11},
    {"infregion", 1e-12, 0.29999999999967564, 58, 5.0015547259363302e-13},
    {"tiny", 1e-04, 1.0000000001, 0, 2.000000165480742e-10},
    {"tiny", 1e-06, 1.0000000001, 0, 2.000000165480742e-10},
    {"tiny", 1e-08, 1.0000000001, 0, 2.000000165480742e-10},
    {"tiny", 1e-10, 1.00000000003, 2, 5.00004482262284e-11},
    {"tiny", 1e-12, 1.00000000003, 2, 5.0048853950102057e-13},
    {"wide", 1e-04, 12345.67799999984, 2, 5.0000006012851372e-05},
    {"wide", 1e-06, 12345.67799999984, 2, 5.0000562623608857e-07},
    {"wide", 1e-08, 12345.67799999984, 2, 5.005858838558197e-09},
    {"wide", 1e-10, 12345.678, 2, 987654.32200000004},
    {"wide", 1e-12, 12345.678, 2, 987654.32200000004},
    {"wideexp", 1e-04, 23.025847103890161, 16, 5.0000000008765255e-05},
    {"wideexp", 1e-06, 23.025850929291746, 17, 5.0000000939576239e-07},
    {"wideexp", 1e-08, 23.025850929291749, 17, 5.0000110718428914e-09},
    {"wideexp", 1e-10, 23.025850929940457, 18, 5.0011550456474652e-11},
    {"wideexp", 1e-12, 23.025850929940457, 18, 5.1159076974727213e-13},
    // p(delta)-shaped cases (R commands: same loop over the pf list in the comment of kTrueRoots)
    {"p_normal", 1e-04, 1.9799816718835663, 7, 5.0000000000771649e-05},
    {"p_normal", 1e-06, 1.9799821718835673, 7, 5.000000009580674e-07},
    {"p_normal", 1e-08, 1.9799819924779447, 8, 5.0000008577910648e-09},
    {"p_normal", 1e-10, 1.9799819922700272, 9, 5.000089231543825e-11},
    {"p_normal", 1e-12, 1.9799819922700272, 9, 5.0093262871087063e-13},
    {"p_normal_wide", 1e-04, 1.9799816681642193, 10, 5.0000000000771649e-05},
    {"p_normal_wide", 1e-06, 1.9799821681642202, 10, 5.000000009580674e-07},
    {"p_normal_wide", 1e-08, 1.9799819924815776, 11, 5.0000008577910648e-09},
    {"p_normal_wide", 1e-10, 1.9799819922700272, 12, 5.000089231543825e-11},
    {"p_normal_wide", 1e-12, 1.9799819922700272, 12, 5.0093262871087063e-13},
    {"p_logistic", 1e-04, 2.2944670696034124, 14, 5.0000000001215739e-05},
    {"p_logistic", 1e-06, 2.2944436500764183, 15, 5.000000009580674e-07},
    {"p_logistic", 1e-08, 2.2944438979470849, 16, 5.0000008577910648e-09},
    {"p_logistic", 1e-10, 2.294443897897084, 16, 5.000089231543825e-11},
    {"p_logistic", 1e-12, 2.2944438979166439, 17, 5.0093262871087063e-13},
    {"p_flat_tail", 1e-04, 4.8916424145431998, 15, 5.0000000002548006e-05},
    {"p_flat_tail", 1e-06, 4.8916384776588124, 16, 5.0000000229033503e-07},
    {"p_flat_tail", 1e-08, 4.8916384776588124, 16, 5.0000021900586944e-09},
    {"p_flat_tail", 1e-10, 4.8916384756985902, 17, 5.000178049385795e-11},
    {"p_flat_tail", 1e-12, 4.8916384756985902, 17, 5.0182080713057076e-13},
    {"p_cauchy_tail", 1e-04, 4.3589212354351012, 12, 5.0000000001659828e-05},
    {"p_cauchy_tail", 1e-06, 4.3588990215974537, 13, 5.0000000229033503e-07},
    {"p_cauchy_tail", 1e-08, 4.3588989435413676, 14, 5.0000021900586944e-09},
    {"p_cauchy_tail", 1e-10, 4.3588989435413676, 14, 5.000178049385795e-11},
    {"p_cauchy_tail", 1e-12, 4.358898943540674, 15, 5.0182080713057076e-13},
    {"p_noisy", 1e-04, 1.9599633478958194, 7, 5.0000000000771649e-05},
    {"p_noisy", 1e-06, 1.9599639908675506, 7, 6.4297173119065576e-07},
    {"p_noisy", 1e-08, 1.9599639908675506, 8, 5.0000008577910648e-09},
    {"p_noisy", 1e-10, 1.9599639904130719, 9, 5.000089231543825e-11},
    {"p_noisy", 1e-12, 1.9599639904130719, 9, 5.0093262871087063e-13},
    {"p_steep", 1e-04, 1.001643293837978, 19, 5.0000000000549605e-05},
    {"p_steep", 1e-06, 1.0016448175513752, 21, 5.0000000051397819e-07},
    {"p_steep", 1e-08, 1.0016448537846743, 22, 5.000000413701855e-09},
    {"p_steep", 1e-10, 1.0016448536269562, 23, 5.00004482262284e-11},
    {"p_steep", 1e-12, 1.0016448536269562, 23, 5.0048853950102057e-13},
    {"p_stretched", 1e-04, 2.0781116512753255, 11, 5.0000000000771649e-05},
    {"p_stretched", 1e-06, 2.0781106375331282, 12, 5.000000009580674e-07},
    {"p_stretched", 1e-08, 2.0781106375331282, 12, 5.0000008577910648e-09},
    {"p_stretched", 1e-10, 2.0781106375331282, 12, 5.000089231543825e-11},
    {"p_stretched", 1e-12, 2.0781106375345568, 13, 5.0093262871087063e-13},
    {"p_chisq_lr", 1e-04, 0.81517697367085296, 8, 5.000000000032756e-05},
    {"p_chisq_lr", 1e-06, 0.81516586083888143, 10, 5.0000000040295589e-07},
    {"p_chisq_lr", 1e-08, 0.81516586083888143, 10, 5.000000413701855e-09},
    {"p_chisq_lr", 1e-10, 0.81516586070978014, 11, 5.0000337203925938e-11},
    {"p_chisq_lr", 1e-12, 0.81516586070978014, 11, 5.0037751719855805e-13},
};

const MinRef kMinRefs[] = {
    {"quad", 1e-04, 0.33333333333333331, 5},
    {"quad", 1e-06, 0.33333333333333331, 5},
    {"quad", 1e-08, 0.33333333333333331, 5},
    {"quad", 1e-10, 0.33333333333333331, 5},
    {"quad", 1e-12, 0.33333333333333331, 5},
    {"sin", 1e-04, 4.7123910812000886, 8},
    {"sin", 1e-06, 4.7123889815323858, 9},
    {"sin", 1e-08, 4.7123889815323858, 9},
    {"sin", 1e-10, 4.7123889815323858, 9},
    {"sin", 1e-12, 4.7123889815323858, 9},
    {"multimodal", 1e-04, 0.93448711246965077, 10},
    {"multimodal", 1e-06, 0.93447566209508293, 11},
    {"multimodal", 1e-08, 0.93447566209508293, 12},
    {"multimodal", 1e-10, 0.93447566209508293, 12},
    {"multimodal", 1e-12, 0.93447566209508293, 12},
    {"docex", 1e-04, 19.999945355688926, 26},
    {"docex", 1e-06, 19.999998836828283, 34},
    {"docex", 1e-08, 19.999999582476892, 36},
    {"docex", 1e-10, 19.99999957917689, 36},
    {"docex", 1e-12, 19.999999579143893, 36},
    {"boundary", 1e-04, 6.6106961351896086e-05, 19},
    {"boundary", 1e-06, 5.3634455110394152e-07, 29},
    {"boundary", 1e-08, 3.7376859853623659e-09, 39},
    {"boundary", 1e-10, 5.7491763151787736e-11, 48},
    {"boundary", 1e-12, 4.2300630061629981e-13, 58},
    {"absval", 1e-04, 0.70000721028903445, 13},
    {"absval", 1e-06, 0.70000013323825649, 17},
    {"absval", 1e-08, 0.70000000493225856, 20},
    {"absval", 1e-10, 0.70000000493225856, 20},
    {"absval", 1e-12, 0.70000000493225856, 20},
    {"quartic", 1e-04, 0.20001376939969956, 20},
    {"quartic", 1e-06, 0.20000010948349939, 23},
    {"quartic", 1e-08, 0.20000000267374843, 25},
    {"quartic", 1e-10, 0.1999999999936404, 26},
    {"quartic", 1e-12, 0.1999999999936404, 26},
    {"logx", 1e-04, 1.0000109364762815, 12},
    {"logx", 1e-06, 0.99999999685493912, 13},
    {"logx", 1e-08, 0.99999999685493912, 14},
    {"logx", 1e-10, 1.0000000117894337, 14},
    {"logx", 1e-12, 1.0000000117564336, 14},
    {"infregion", 1e-04, 0.5, 5},
    {"infregion", 1e-06, 0.5, 5},
    {"infregion", 1e-08, 0.5, 5},
    {"infregion", 1e-10, 0.5, 5},
    {"infregion", 1e-12, 0.5, 5},
    {"tiny", 1e-04, 1.0000000038196601, 0},
    {"tiny", 1e-06, 1.0000000038196601, 0},
    {"tiny", 1e-08, 1.0000000038196601, 0},
    {"tiny", 1e-10, 1.0000000038196601, 0},
    {"tiny", 1e-12, 1.0000000038196601, 0},
    {"wide", 1e-04, 123.39999999999418, 5},
    {"wide", 1e-06, 123.39999999999418, 5},
    {"wide", 1e-08, 123.39999999999418, 5},
    {"wide", 1e-10, 123.39999999999418, 5},
    {"wide", 1e-12, 123.39999999999418, 5},
};

} // namespace

TEST_CASE("edi_brent_root agrees with uniroot() within tol", "[brent][root]") {
    int total_ours = 0, total_r = 0;
    double worst = 0.0;
    for (const auto& ref : kRootRefs) {
        const auto& fn = root_funs().at(ref.name);
        const auto res = edi_brent_root(fn.f, fn.a, fn.b, ref.tol, 1000);
        INFO(ref.name << " tol=" << ref.tol << " ours=" << res.root << " (" << res.iterations << " it) R=" << ref.root
             << " (" << ref.iter << " it)");
        REQUIRE(res.converged);
        REQUIRE(res.status == EDI_BRENT_CONVERGED);
        const double diff = std::fabs(res.root - ref.root);
        CHECK(diff <= ref.tol + 8 * kEps * std::fabs(ref.root));
        // the final bracket brackets a sign change and is no wider than the stopping rule allows
        CHECK((res.f_root == 0.0 || (res.f_root > 0) != (res.f_other > 0)));
        if (res.f_root != 0.0) CHECK(res.estim_prec <= ref.tol + 4 * kEps * std::fabs(res.root) * 1.0001);
        worst = std::max(worst, diff / ref.tol);
        total_ours += res.iterations;
        total_r += ref.iter;
        std::printf("root %-10s tol=%.0e  |diff|/tol=%.3f  iter ours=%d R=%d\n", ref.name, ref.tol, diff / ref.tol,
                    res.iterations, ref.iter);
    }
    std::printf("root: worst |diff|/tol = %.3f; total iterations ours=%d R=%d\n", worst, total_ours, total_r);
}

TEST_CASE("edi_brent_minimize reproduces optimize()", "[brent][minimize]") {
    int exact = 0, n = 0, iter_match = 0;
    for (const auto& ref : kMinRefs) {
        const auto& fn = min_funs().at(ref.name);
        const auto res = edi_brent_minimize(fn.f, fn.a, fn.b, ref.tol, 1000);
        INFO(ref.name << " tol=" << ref.tol << " ours=" << res.xmin << " R=" << ref.xmin);
        REQUIRE(res.converged);
        CHECK(std::fabs(res.xmin - ref.xmin) <= ref.tol);
        CHECK(res.iterations == ref.iter);
        exact += res.xmin == ref.xmin;
        iter_match += res.iterations == ref.iter;
        ++n;
    }
    std::printf("minimize: %d/%d xmin bit-identical to optimize(), %d/%d evaluation counts identical\n", exact, n,
                iter_match, n);
}

TEST_CASE("edi_brent_root endpoint roots, known endpoint values and bisection mode", "[brent][root]") {
    auto lin = [](double x) { return x; };
    auto r0 = edi_brent_root(lin, 0.0, 1.0);
    CHECK(r0.converged); CHECK(r0.root == 0.0); CHECK(r0.iterations == 0); CHECK(r0.estim_prec == 0.0);
    auto r1 = edi_brent_root([](double x) { return x - 1; }, 0.0, 1.0);
    CHECK(r1.converged); CHECK(r1.root == 1.0); CHECK(r1.iterations == 0);

    // Known f(a), f(b): no endpoint re-evaluation; reversed bracket order is fine.
    int calls = 0;
    auto counted = [&](double x) { ++calls; return std::cos(x) - x; };
    auto rk = edi_brent_root(counted, 1.0, 0.0, std::cos(1.0) - 1.0, 1.0, 1e-10, 1000);
    CHECK(rk.converged);
    CHECK(calls == rk.iterations);
    CHECK(std::fabs(rk.root - 0.7390851332151607) <= 1e-10);

    // Bisection-only: same answer within tol, more evaluations, bracket halves every step.
    auto rb = edi_brent_root([](double x) { return std::cos(x) - x; }, 0.0, 1.0, 1.0, std::cos(1.0) - 1.0, 1e-10, 1000, true);
    CHECK(rb.converged);
    CHECK(std::fabs(rb.root - rk.root) <= 1e-10);
    CHECK(rb.iterations > rk.iterations);
    CHECK(rb.iterations <= 35); // log2(1 / 1e-10) ~ 33.2
    std::printf("cos(x) - x, tol 1e-10: brent %d evaluations, bisection %d\n", rk.iterations, rb.iterations);
}

TEST_CASE("edi_brent_root failure modes report a status and never throw", "[brent][root]") {
    auto nosign = edi_brent_root([](double x) { return x * x + 1; }, -1.0, 1.0);
    CHECK_FALSE(nosign.converged); CHECK(nosign.status == EDI_BRENT_NO_SIGN_CHANGE);

    auto nanend = edi_brent_root([](double x) { return x > 0.9 ? kNaN : x - 0.5; }, 0.0, 1.0);
    CHECK(nanend.status == EDI_BRENT_NONFINITE);

    // NaN in the interior (R: "invalid function value in 'zeroin'"): stop, keep a finite bracket for the caller.
    auto naninner = edi_brent_root([](double x) { return (x > 0.3 && x < 0.7) ? kNaN : x - 0.5; }, 0.0, 1.0);
    CHECK_FALSE(naninner.converged); CHECK(naninner.status == EDI_BRENT_NONFINITE);
    CHECK(std::isfinite(naninner.root)); CHECK(std::isfinite(naninner.f_root));
    CHECK((naninner.f_root > 0) != (naninner.f_other > 0));

    // +-Inf is replaced by +-DBL_MAX, as uniroot() does (counted).
    auto infres = edi_brent_root(root_funs().at("infregion").f, 0.0, 1.0, 1e-8, 1000);
    CHECK(infres.converged); CHECK(infres.n_nonfinite_replaced > 0);

    // maxit: uniroot(function(x) x^3, c(-1, 2), tol = 1e-8, maxiter = 3) is not converged after 3 evaluations
    // (R reports root -0.1836134 with a warning).
    auto capped = edi_brent_root([](double x) { return x * x * x; }, -1.0, 2.0, 1e-8, 3);
    CHECK_FALSE(capped.converged); CHECK(capped.status == EDI_BRENT_MAXIT); CHECK(capped.iterations == 3);

    CHECK(edi_brent_root([](double x) { return x; }, -1.0, 1.0, 0.0).status == EDI_BRENT_BAD_INPUT);
    CHECK(edi_brent_root([](double x) { return x; }, -kInf, 1.0).status == EDI_BRENT_BAD_INPUT);
    CHECK(edi_brent_root([](double x) { return x; }, -1.0, 1.0, 1e-4, -1).status == EDI_BRENT_BAD_INPUT);
}

TEST_CASE("edi_brent_minimize failure modes, defaults and reversed interval", "[brent][minimize]") {
    // (R: "invalid function value in 'optimize'"). The first point, a + 0.382 (b - a), is finite here.
    auto nanres = edi_brent_minimize([](double x) { return (x > 0.5 && x < 0.6) ? kNaN : (x - 0.55) * (x - 0.55); }, 0.0, 1.0);
    CHECK_FALSE(nanres.converged); CHECK(nanres.status == EDI_BRENT_NONFINITE); CHECK(std::isfinite(nanres.fmin));

    auto capped = edi_brent_minimize(min_funs().at("boundary").f, 0.0, 1.0, 1e-12, 5);
    CHECK_FALSE(capped.converged); CHECK(capped.status == EDI_BRENT_MAXIT); CHECK(capped.iterations == 5);

    // Default tol is .Machine$double.eps^0.25, as in optimize(): optimize(function(x) (x - 1/3)^2, c(0, 1))
    auto def = edi_brent_minimize(min_funs().at("quad").f, 1.0, 0.0);
    CHECK(def.converged);
    CHECK(def.xmin == 0.33333333333333331);
    CHECK(std::fabs(edi_brent_default_tol() - 0.0001220703125) < 1e-16);

    CHECK(edi_brent_minimize([](double x) { return x; }, 0.0, 1.0, -1.0).status == EDI_BRENT_BAD_INPUT);
}

// ITP vs Brent on every root case x tol: both must land within tol of the true root. Prints the per-case
// evaluation counts and per-call time used for the default-method decision (owner rule 2026-12-14: ITP is the
// default only if it is never less accurate, never > 1 evaluation worse per case, no worse in total, and no slower).
TEST_CASE("edi_itp_root vs edi_brent_root: accuracy, evaluations, time", "[brent][itp][root]") {
    const double tols[] = {1e-4, 1e-6, 1e-8, 1e-10, 1e-12};
    int tot_b = 0, tot_i = 0, cells_worse = 0, cells_better = 0;
    double tot_tb = 0, tot_ti = 0;
    std::printf("%-14s %s\n", "case", "evals Brent/ITP at tol 1e-4 1e-6 1e-8 1e-10 1e-12 | sum | ns/call B/I");
    for (const auto& [name, fn] : root_funs()) {
        const double truth = kTrueRoots.at(name);
        int sb = 0, si = 0;
        std::string cells;
        double tb = 0, ti = 0;
        for (double tol : tols) {
            const auto rb = edi_brent_root(fn.f, fn.a, fn.b, tol, 1000);
            const auto ri = edi_itp_root(fn.f, fn.a, fn.b, tol, 1000);
            INFO(name << " tol=" << tol << " brent=" << rb.root << " itp=" << ri.root << " truth=" << truth);
            REQUIRE(rb.converged);
            REQUIRE(ri.converged);
            // "within tol" up to rounding: both stopping rules carry a few-ulp term in max(|a|, |b|)
            const double slack = tol + 16 * kEps * std::max({std::fabs(truth), std::fabs(fn.a), std::fabs(fn.b)});
            CHECK(std::fabs(rb.root - truth) <= slack);
            CHECK(std::fabs(ri.root - truth) <= slack);
            CHECK((ri.f_root == 0.0 || (ri.f_root > 0) != (ri.f_other > 0)));
            CHECK(std::fabs(ri.root - ri.bracket_other) <= tol + 16 * kEps * std::max(std::fabs(fn.a), std::fabs(fn.b)));
            sb += rb.iterations;
            si += ri.iterations;
            cells_worse += ri.iterations > rb.iterations + 1;
            cells_better += ri.iterations < rb.iterations;
            char buf[32];
            std::snprintf(buf, sizeof buf, " %3d/%-3d", rb.iterations, ri.iterations);
            cells += buf;
            const int reps = 2000;
            volatile double sink = 0;
            auto t0 = std::chrono::steady_clock::now();
            for (int k = 0; k < reps; ++k) sink = sink + edi_brent_root(fn.f, fn.a, fn.b, tol, 1000).root;
            auto t1 = std::chrono::steady_clock::now();
            for (int k = 0; k < reps; ++k) sink = sink + edi_itp_root(fn.f, fn.a, fn.b, tol, 1000).root;
            auto t2 = std::chrono::steady_clock::now();
            tb += std::chrono::duration<double, std::nano>(t1 - t0).count() / reps;
            ti += std::chrono::duration<double, std::nano>(t2 - t1).count() / reps;
        }
        tot_b += sb;
        tot_i += si;
        tot_tb += tb;
        tot_ti += ti;
        std::printf("%-14s%s | %3d/%-3d | %6.0f/%-6.0f\n", name.c_str(), cells.c_str(), sb, si, tb / 5, ti / 5);
    }
    std::printf("TOTAL evals Brent=%d ITP=%d; cells ITP >1 worse=%d, ITP better=%d; total ns Brent=%.0f ITP=%.0f\n",
                tot_b, tot_i, cells_worse, cells_better, tot_tb, tot_ti);
}

TEST_CASE("edi_root_1d dispatches to Brent (default), ITP and bisection", "[brent][itp][root]") {
    auto f = [](double x) { return std::cos(x) - x; };
    const double fa = 1.0, fb = std::cos(1.0) - 1.0;
    const auto d = edi_root_1d(f, 0.0, 1.0, fa, fb, 1e-10, 1000);
    const auto b = edi_brent_root(f, 0.0, 1.0, fa, fb, 1e-10, 1000);
    CHECK(d.root == b.root); CHECK(d.iterations == b.iterations);
    const auto i = edi_root_1d(f, 0.0, 1.0, fa, fb, 1e-10, 1000, EDI_ROOT_ITP);
    CHECK(i.iterations == edi_itp_root(f, 0.0, 1.0, fa, fb, 1e-10, 1000).iterations);
    const auto s = edi_root_1d(f, 0.0, 1.0, fa, fb, 1e-10, 1000, EDI_ROOT_BISECTION);
    CHECK(s.iterations == edi_brent_root(f, 0.0, 1.0, fa, fb, 1e-10, 1000, true).iterations);
    for (const auto& r : {d, i, s}) CHECK(std::fabs(r.root - 0.73908513321516067) <= 1e-10);
}

TEST_CASE("edi_itp_root edge cases mirror edi_brent_root", "[brent][itp][root]") {
    auto r0 = edi_itp_root([](double x) { return x; }, 0.0, 1.0);
    CHECK(r0.converged); CHECK(r0.root == 0.0); CHECK(r0.iterations == 0);
    auto nosign = edi_itp_root([](double x) { return x * x + 1; }, -1.0, 1.0);
    CHECK(nosign.status == EDI_BRENT_NO_SIGN_CHANGE);
    auto naninner = edi_itp_root([](double x) { return (x > 0.3 && x < 0.7) ? kNaN : x - 0.5; }, 0.0, 1.0);
    CHECK(naninner.status == EDI_BRENT_NONFINITE);
    CHECK(std::isfinite(naninner.root)); CHECK((naninner.f_root > 0) != (naninner.f_other > 0));
    auto capped = edi_itp_root([](double x) { return x * x * x; }, -1.0, 2.0, 1e-8, 3);
    CHECK(capped.status == EDI_BRENT_MAXIT); CHECK(capped.iterations == 3);
    CHECK(edi_itp_root([](double x) { return x; }, -1.0, 1.0, 0.0).status == EDI_BRENT_BAD_INPUT);
    // Reversed bracket with known endpoint values: no endpoint re-evaluation.
    int calls = 0;
    auto rk = edi_itp_root([&](double x) { ++calls; return std::cos(x) - x; }, 1.0, 0.0, std::cos(1.0) - 1.0, 1.0, 1e-10, 1000);
    CHECK(rk.converged); CHECK(calls == rk.iterations);
    CHECK(std::fabs(rk.root - 0.73908513321516067) <= 1e-10);
    // Minmax guarantee: never more than bisection's count + n0 (= 1) evaluations, even on the worst case here.
    const double n_half = std::ceil(std::log2(1.3 / 1e-12));
    CHECK(edi_itp_root(root_funs().at("flat9").f, 0.0, 1.3, 1e-12, 1000).iterations <= n_half + 1);
}

// Hidden (run with "[.itp_sensitivity]"): total evaluations over all cases x tols for other kappa1 / n0 choices.
TEST_CASE("ITP hyperparameter sensitivity", "[.itp_sensitivity]") {
    const double tols[] = {1e-4, 1e-6, 1e-8, 1e-10, 1e-12};
    int brent = 0;
    for (const auto& [name, fn] : root_funs())
        for (double tol : tols) brent += edi_brent_root(fn.f, fn.a, fn.b, tol, 1000).iterations;
    std::printf("Brent total %d\n", brent);
    for (double k1 : {-1.0, 0.01, 0.1, 1.0, 10.0}) for (double k2 : {1.5, 2.0, 2.5}) for (int n0 : {0, 1, 5}) {
        int tot = 0, worse = 0;
        for (const auto& [name, fn] : root_funs()) for (double tol : tols) {
            const double fa = fn.f(fn.a), fb = fn.f(fn.b);
            const int it = edi_itp_root(fn.f, fn.a, fn.b, fa, fb, tol, 1000, k1, k2, n0).iterations;
            const int bt = edi_brent_root(fn.f, fn.a, fn.b, fa, fb, tol, 1000).iterations;
            tot += it; worse += it > bt + 1;
        }
        std::printf("kappa1=%-6s kappa2=%.1f n0=%d: ITP total %d, cells >1 worse than Brent %d\n",
                    k1 < 0 ? "0.2/w" : std::to_string(k1).substr(0, 5).c_str(), k2, n0, tot, worse);
    }
}
