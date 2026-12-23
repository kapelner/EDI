"""Compare installed Python fixed-node fits with the R baseline from TODO-177."""
import csv
from pathlib import Path
import sys

import edi_kernels
import numpy as np


def main(directory):
    with (directory / "fits.csv").open(newline="") as handle:
        for row in csv.DictReader(handle):
            family = row["family"]
            layout = row["layout"]
            data = np.genfromtxt(directory / f"{layout}.csv", delimiter=",", names=True)
            group = data["group"].astype(np.int32)
            ordinal = family.startswith("ordinal")
            age = data["x"]
            x = np.asfortranarray(age[:, None] if ordinal else np.column_stack((np.ones(len(age)), age)))
            y = data["ordinal" if ordinal else family]
            fit = getattr(edi_kernels, f"fast_{family}")
            opts = {"n_gh": 80, "fixed_idx": [int(row["fixed_idx"])], "fixed_values": [float(row["fixed_value"])]}
            if ordinal:
                actual = fit(x, y.astype(np.int32), group, 3, 0, **opts)
            elif family == "weibull_frailty":
                actual = fit(x, y, data["dead"], group, **opts)
            else:
                actual = fit(x, y, group, 1, **opts)
            params = actual.get("params")
            if params is None:
                params = np.r_[actual["b"], actual["log_sigma"]]
            expected = np.fromstring(row["params"], sep=" ")
            expected_nll = float(row["nll"])
            errors = [np.max(np.abs(params - expected)), abs(actual["neg_loglik"] - expected_nll)]
            print(f"{layout:10} {family:22} parameter gap {errors[0]:.3g}  NLL gap {errors[1]:.3g}")
            if not actual["converged"] or not np.all(np.isfinite(errors)) or errors[0] > 1e-4 or errors[1] > 1e-6:
                raise AssertionError((layout, family, errors, actual["converged"]))


if __name__ == "__main__":
    main(Path(sys.argv[1]))
