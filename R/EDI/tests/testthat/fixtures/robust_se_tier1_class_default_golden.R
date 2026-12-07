# Golden for test-robust-se-tier1-class-default-unchanged.R (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md
# TODO-2 / TODO-3): the tier-1 classes' class-default Wald outputs captured BEFORE edi_wald(se = , df = ) gained the
# HC / CR values (R/package_tests/robust_se_df_goldens/capture_tier1_class_default_golden.R, 2026-12-06).
# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.
robust_se_tier1_class_default_golden = 
list(meta = list(captured = "2026-12-06 11:35 EST", git_head = "18bd9adf", 
    R = "R Under development (unstable) (2026-10-13 r90668)"), 
    cases = list(InferenceContinOLS__unit = list(status = "ok", 
        estimate = -0x1.27fa1b837978bp-1, old_ci = c(-0x1.24d6fa1d472b2p+1, 
        0x1.21b3d8b714ddap+0), old_pval0 = 0x1.fd8144d0c479p-2, 
        old_pval3 = 0x1.38201607592fcp-2, se = 0x1.b008737fad64fp-1, 
        ci = c(-0x1.24d6fa1d472b2p+1, 0x1.21b3d8b714ddap+0), 
        ci10 = c(-0x1.0036db11d3eb7p+1, 0x1.b0e735405cbc7p-1), 
        pval0 = 0x1.fd8144d0c479p-2, pval3 = 0x1.38201607592fcp-2, 
        pval_greater = 0x1.809faecbcee1cp-1, df = 0x1.28p+5, 
        cluster_robust_se_applied = FALSE), InferenceContinOLS__cluster = list(
        status = "ok", estimate = 0x1.0c06db802f5d2p+0, old_ci = c(-0x1.7ff4a62866384p-2, 
        0x1.3c0570453c242p+1), old_pval0 = 0x1.9b22d98435b82p-4, 
        old_pval3 = 0x1.88769bc008a73p-3, se = 0x1.c564a7bfc3b86p-2, 
        ci = c(-0x1.7ff4a62866384p-2, 0x1.3c0570453c242p+1), 
        ci10 = c(-0x1.e5407c51704p-10, 0x1.0c43838fb98b2p+1), 
        pval0 = 0x1.9b22d98435b82p-4, pval3 = 0x1.88769bc008a73p-3, 
        pval_greater = 0x1.9b22d98435b82p-5, df = 0x1.79f23b0d812fcp+1, 
        cluster_robust_se_applied = TRUE), InferenceContinOLS__pair = list(
        status = "ok", estimate = 0x1.1ffe931876188p-2, old_ci = c(-0x1.843e43257d31cp-3, 
        0x1.810e23e1d564fp-1), old_pval0 = 0x1.c74ce168cd7c1p-3, 
        old_pval3 = 0x1.ddee17cc5461p-1, se = 0x1.c4621cc7200bdp-3, 
        ci = c(-0x1.843e43257d31cp-3, 0x1.810e23e1d564fp-1), 
        ci10 = c(-0x1.b21f9e80a17p-4, 0x1.564286e88a468p-1), 
        pval0 = 0x1.c74ce168cd7c1p-3, pval3 = 0x1.ddee17cc5461p-1, 
        pval_greater = 0x1.c74ce168cd7c1p-4, df = 0x1.e000000000002p+3, 
        cluster_robust_se_applied = TRUE), InferenceContinOLS__kk14 = list(
        status = "ok", estimate = 0x1.50fda485c5e8p-1, old_ci = c(0x1.a9261ef394c6ep-3, 
        0x1.1bd8e0a7534f2p+0), old_pval0 = 0x1.522564c2d5a9ap-8, 
        old_pval3 = 0x1.dc5ca35f6796cp-4, se = 0x1.c9e388f03d4bp-3, 
        ci = c(0x1.a9261ef394c6ep-3, 0x1.1bd8e0a7534f2p+0), ci10 = c(0x1.214d65aa4c0c3p-2, 
        0x1.08aa4b1b32e4fp+0), pval0 = 0x1.522564c2d5a9ap-8, 
        pval3 = 0x1.dc5ca35f6796cp-4, pval_greater = 0x1.522564c2d5a9ap-9, 
        df = 0x1.6p+5, cluster_robust_se_applied = FALSE), InferenceContinLin__unit = list(
        status = "ok", estimate = -0x1.9166f4d35fe82p-2, old_ci = c(-0x1.28de0c3109328p+1, 
        0x1.89089df86270ep+0), old_pval0 = 0x1.5d662ffb57665p-1, 
        old_pval3 = 0x1.e28414b478ae2p-2, se = 0x1.e68cb540d0c4dp-1, 
        ci = c(-0x1.28de0c3109328p+1, 0x1.89089df86270ep+0), 
        ci10 = c(-0x1.ff12244d200d8p+0, 0x1.365ea9e370196p+0), 
        pval0 = 0x1.5d662ffb57665p-1, pval3 = 0x1.e28414b478ae2p-2, 
        pval_greater = 0x1.514ce802544cep-1, df = 0x1.2p+5, cluster_robust_se_applied = FALSE), 
        InferenceContinLin__cluster = list(status = "ok", estimate = 0x1.0867b781c782cp+0, 
            old_ci = c(-0x1.006671c042d74p-1, 0x1.488153f1d8389p+1
            ), old_pval0 = 0x1.a88f6fd8471f8p-4, old_pval3 = 0x1.74f723708288cp-3, 
            se = 0x1.7d837322aa0b4p-2, ci = c(-0x1.006671c042d74p-1, 
            0x1.488153f1d8389p+1), ci10 = c(-0x1.5d1c536238cp-6, 
            0x1.0b21f0288bf44p+1), pval0 = 0x1.a88f6fd8471f8p-4, 
            pval3 = 0x1.74f723708288cp-3, pval_greater = 0x1.a88f6fd8471f8p-5, 
            df = 0x1.0c7fdc685c618p+1, cluster_robust_se_applied = TRUE), 
        InferenceContinLin__pair = list(status = "ok", estimate = 0x1.1ffe931876187p-2, 
            old_ci = c(-0x1.a3f03c28ce59ep-3, 0x1.88faa222a9aeep-1
            ), old_pval0 = 0x1.e18043a5a0d5fp-3, old_pval3 = 0x1.ded589f9a7834p-1, 
            se = 0x1.d02751f44f2cap-3, ci = c(-0x1.a3f03c28ce59ep-3, 
            0x1.88faa222a9aeep-1), ci10 = c(-0x1.e39320b9f67e8p-4, 
            0x1.5c70f72fb4e84p-1), pval0 = 0x1.e18043a5a0d5fp-3, 
            pval3 = 0x1.ded589f9a7834p-1, pval_greater = 0x1.e18043a5a0d5fp-4, 
            df = 0x1.be029b5add42ep+3, cluster_robust_se_applied = TRUE), 
        InferenceContinLin__kk14 = list(status = "ok", estimate = 0x1.50481e0bdc0f9p-1, 
            old_ci = c(0x1.b01def2aa85b4p-3, 0x1.1a44602687042p+0
            ), old_pval0 = 0x1.3ecad0b5a3767p-8, old_pval3 = 0x1.d1f860b408185p-4, 
            se = 0x1.c46a2c37ac689p-3, ci = c(0x1.b01def2aa85b4p-3, 
            0x1.1a44602687042p+0), ci10 = c(0x1.2417e910b45cdp-2, 
            0x1.074223c7aef86p+0), pval0 = 0x1.3ecad0b5a3767p-8, 
            pval3 = 0x1.d1f860b408185p-4, pval_greater = 0x1.3ecad0b5a3767p-9, 
            df = 0x1.5p+5, cluster_robust_se_applied = FALSE), 
        InferenceIncidRiskDiff__unit = list(status = "ok", estimate = 0x1.6cb34b2cfe06cp-3, 
            old_ci = c(-0x1.c4ae55e710558p-4, 0x1.dddee0a6c21c2p-2
            ), old_pval0 = 0x1.cfe5d848f656bp-3, old_pval3 = 0x1.a16f3cec47cdcp-2, 
            se = 0x1.2d8e97be041f6p-3, ci = c(-0x1.c4ae55e710558p-4, 
            0x1.dddee0a6c21c2p-2), ci10 = c(-0x1.06a22ee8034b4p-4, 
            0x1.ae5bd6e6fed99p-2), pval0 = 0x1.cfe5d848f656bp-3, 
            pval3 = 0x1.a16f3cec47cdcp-2, pval_greater = 0x1.cfe5d848f656bp-4, 
            df = NA_real_, cluster_robust_se_applied = FALSE), 
        InferenceIncidRiskDiff__cluster = list(status = "ok", 
            estimate = 0x1.97c2f28fa373bp-5, old_ci = c(-0x1.0cc4bfb5f452fp-2, 
            0x1.72b57c59dd2fdp-2), old_pval0 = 0x1.8268ab700cdc9p-1, 
            old_pval3 = 0x1.dc34e6f667ac3p-4, se = 0x1.46451fb6d8348p-3, 
            ci = c(-0x1.0cc4bfb5f452fp-2, 0x1.72b57c59dd2fdp-2
            ), ci10 = c(-0x1.b2b9ddb7ca671p-3, 0x1.3f4dab7fce107p-2
            ), pval0 = 0x1.8268ab700cdc9p-1, pval3 = 0x1.dc34e6f667ac3p-4, 
            pval_greater = 0x1.8268ab700cdc9p-2, df = NA_real_, 
            cluster_robust_se_applied = FALSE), InferenceIncidRiskDiff__kk14 = list(
            status = "ok", estimate = 0x1.97dd79dadf5efp-3, old_ci = c(-0x1.20f92befcc35ep-4, 
            0x1.e01bc4d6d26c6p-2), old_pval0 = 0x1.2ebd43b3c7bep-3, 
            old_pval3 = 0x1.dac430550458bp-2, se = 0x1.19d13c1a0958p-3, 
            ci = c(-0x1.20f92befcc35ep-4, 0x1.e01bc4d6d26c6p-2
            ), ci10 = c(-0x1.bd77002d570ap-6, 0x1.b3b4e9ddb4cf9p-2
            ), pval0 = 0x1.2ebd43b3c7bep-3, pval3 = 0x1.dac430550458bp-2, 
            pval_greater = 0x1.2ebd43b3c7bep-4, df = NA_real_, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleAverageDiff__unit = list(
            status = "ok", estimate = -0x1.15b870ada07p-1, old_ci = c(-0x1.4e8047d83b9abp+1, 
            0x1.87481f02d6c56p+0), old_pval0 = 0x1.2d08d2e88ed5ep-1, 
            old_pval3 = 0x1.9ca00b2dc08p-2, se = 0x1.f6fddb3d25647p-1, 
            ci = c(-0x1.4e8047d83b9abp+1, 0x1.87481f02d6c56p+0
            ), ci10 = c(-0x1.20094cef3cb5cp+1, 0x1.2a5a2930d8fb7p+0
            ), pval0 = 0x1.2d08d2e88ed5ep-1, pval3 = 0x1.9ca00b2dc08p-2, 
            pval_greater = 0x1.697b968bb8951p-1, df = 0x1.13300d3b68f15p+4, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleAverageDiff__cluster = list(
            status = "ok", estimate = 0x1.214646289553bp+0, old_ci = c(0x1.87c4818d343dp-3, 
            0x1.08c9fe0fc20fep+1), old_pval0 = 0x1.5f012b3a836d8p-6, 
            old_pval3 = 0x1.44151dee0ee5ap-4, se = 0x1.c41af0c0fed15p-2, 
            ci = c(0x1.87c4818d343dp-3, 0x1.08c9fe0fc20fep+1), 
            ci10 = c(0x1.6e0a1c1c707aep-2, 0x1.e70a054a0e88ap+0
            ), pval0 = 0x1.5f012b3a836d8p-6, pval3 = 0x1.44151dee0ee5ap-4, 
            pval_greater = 0x1.5f012b3a836d8p-7, df = 0x1.ee5142648d20bp+3, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleAverageDiff__pair = list(
            status = "ok", estimate = 0x1.1ffe93187618ap-2, old_ci = c(-0x1.00dc3d0e48eap-1, 
            0x1.106d68135f815p+0), old_pval0 = 0x1.e01d59cad13ep-2, 
            old_pval3 = 0x1.ec2ffb7d342a6p-1, se = 0x1.888d4a287400dp-2, 
            ci = c(-0x1.00dc3d0e48eap-1, 0x1.106d68135f815p+0
            ), ci10 = c(-0x1.7a478434095dcp-2, 0x1.dd2255327ac78p-1
            ), pval0 = 0x1.e01d59cad13ep-2, pval3 = 0x1.ec2ffb7d342a6p-1, 
            pval_greater = 0x1.e01d59cad13ep-3, df = 0x1.dfc19498cf73cp+4, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleAverageDiff__kk14 = list(
            status = "ok", estimate = 0x1.5fff7e6471a6bp-1, old_ci = c(0x1.7cc485df6eb7cp-3, 
            0x1.3066eda883cfcp+0), old_pval0 = 0x1.0fc5ac8b17fa8p-7, 
            old_pval3 = 0x1.03a44073413ddp-3, se = 0x1.fe4fab0425effp-3, 
            ci = c(0x1.7cc485df6eb7cp-3, 0x1.3066eda883cfcp+0
            ), ci10 = c(0x1.13ab70cebc77p-2, 0x1.1b14a230c288fp+0
            ), pval0 = 0x1.0fc5ac8b17fa8p-7, pval3 = 0x1.03a44073413ddp-3, 
            pval_greater = 0x1.0fc5ac8b17fa8p-8, df = 0x1.6fb7d92609061p+5, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleMeanDiffPooledVar__unit = list(
            status = "ok", estimate = -0x1.15b870ada07p-1, old_ci = c(-0x1.1cce3fec5fde6p+1, 
            0x1.23e40f2b1f4cdp+0), old_pval0 = 0x1.092fdfeeed7ep-1, 
            old_pval3 = 0x1.44d3fc41352a3p-2, se = 0x1.f6fddb3d25647p-1, 
            ci = c(-0x1.1cce3fec5fde6p+1, 0x1.23e40f2b1f4cdp+0
            ), ci10 = c(-0x1.f1991945c4193p+0, 0x1.b7c1513047526p-1
            ), pval0 = 0x1.092fdfeeed7ep-1, pval3 = 0x1.44d3fc41352a3p-2, 
            pval_greater = 0x1.7b6810088941p-1, df = 0x1.13300d3b68f15p+4, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleMeanDiffPooledVar__cluster = list(
            status = "ok", estimate = 0x1.214646289553bp+0, old_ci = c(0x1.98c49af972e74p-2, 
            0x1.dc5b6592cded9p+0), old_pval0 = 0x1.b74a7197bd20cp-9, 
            old_pval3 = 0x1.bbc404a6c1d2cp-6, se = 0x1.c41af0c0fed15p-2, 
            ci = c(0x1.98c49af972e74p-2, 0x1.dc5b6592cded9p+0
            ), ci10 = c(0x1.0aefeae62336p-1, 0x1.bd1496de190c6p+0
            ), pval0 = 0x1.b74a7197bd20cp-9, pval3 = 0x1.bbc404a6c1d2cp-6, 
            pval_greater = 0x1.b74a7197bd20cp-10, df = 0x1.ee5142648d20bp+3, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleMeanDiffPooledVar__pair = list(
            status = "ok", estimate = 0x1.1ffe93187618ap-2, old_ci = c(-0x1.00da0d2ded5dep-1, 
            0x1.106c502331bb4p+0), old_pval0 = 0x1.e01c98dfa9738p-2, 
            old_pval3 = 0x1.ec2ff5fbf139ap-1, se = 0x1.888d4a287400dp-2, 
            ci = c(-0x1.00da0d2ded5dep-1, 0x1.106c502331bb4p+0
            ), ci10 = c(-0x1.7a44c15e65722p-2, 0x1.dd20f3c7a8d1bp-1
            ), pval0 = 0x1.e01c98dfa9738p-2, pval3 = 0x1.ec2ff5fbf139ap-1, 
            pval_greater = 0x1.e01c98dfa9738p-3, df = 0x1.dfc19498cf73cp+4, 
            cluster_robust_se_applied = FALSE), InferenceAllSimpleMeanDiffPooledVar__kk14 = list(
            status = "ok", estimate = 0x1.5fff7e6471a6bp-1, old_ci = c(0x1.77dbf3c433fc8p-3, 
            0x1.3103ffebeb272p+0), old_pval0 = 0x1.193abba7163fep-7, 
            old_pval3 = 0x1.0745b0c9d371cp-3, se = 0x1.fe4fab0425effp-3, 
            ci = c(0x1.77dbf3c433fc8p-3, 0x1.3103ffebeb272p+0
            ), ci10 = c(0x1.119ef07b5c792p-2, 0x1.1b97c2459a886p+0
            ), pval0 = 0x1.193abba7163fep-7, pval3 = 0x1.0745b0c9d371cp-3, 
            pval_greater = 0x1.193abba7163fep-8, df = 0x1.6fb7d92609061p+5, 
            cluster_robust_se_applied = FALSE)))
