"""Recalculate the numerical results in the semiconductor device coursework."""

from math import isclose, log, sqrt


def midpoint(supply, threshold_n, threshold_p, beta_n, beta_p):
    ratio = sqrt(beta_n / beta_p)
    return (supply - threshold_p + ratio * threshold_n) / (1 + ratio)


def bisect(residual, lower, upper):
    lower_value = residual(lower)
    if lower_value * residual(upper) > 0:
        raise ValueError("The interval does not bracket a crossing")
    for _ in range(60):
        test = (lower + upper) / 2
        if lower_value * residual(test) > 0:
            lower = test
        else:
            upper = test
    return (lower + upper) / 2


def edge_time(capacitance, beta, supply, threshold):
    """Integrate the piecewise square-law discharge of the reflected load."""
    drive = supply - threshold
    low, high = 0.1 * supply, 0.9 * supply
    saturation = 2 * (high - drive) / drive
    linear = log(2 * drive / low - 1)
    return capacitance * (saturation + linear) / (beta * drive)


def main():
    charge = 1.6e-19
    acceptors, donors, intrinsic = 5e15, 1e20, 1.45e10
    epsilon_si = 1.04e-12
    built_in = (1.38e-23 * 300 / charge) * log(acceptors * donors / intrinsic**2)
    depletion_factor = (2 * epsilon_si / charge) * (1 / acceptors + 1 / donors)
    depletion_4v = sqrt(depletion_factor * (built_in + 4))
    depletion_zero = sqrt(depletion_factor * built_in)
    diode_area = 100e-8
    density_p, density_n = intrinsic**2 / donors, intrinsic**2 / acceptors
    diffusion_current = charge * 10e-8 * (
        10 * density_p / 5e-4 + 20 * density_n / 1e-3
    )
    dielectric = 3.9 * 8.854e-12
    oxide = dielectric / 8e-9
    mobility = 450e-4
    beta_long = mobility * oxide * 10
    overdrive_long = sqrt(2 * 0.1 / beta_long)
    gate_resistive = 0.7 + 1 / (1000 * beta_long)
    beta_short = mobility * 8.6e-3 * 2 / 0.18
    overdrive_short = sqrt(2 * 100e-6 / beta_short)
    linear_root = overdrive_short - sqrt(overdrive_short**2 - 2 * 50e-6 / beta_short)
    small_signal_current = [
        0.5 * beta_short * (voltage - 0.5)**2 for voltage in (0.69, 0.70, 0.71)
    ]

    # Intersect each piecewise current equation with the dVout/dVin = -1 condition.
    beta_n, beta_p = 1.1, 0.8
    supply, threshold = 3.3, 0.7
    trip = midpoint(supply, threshold, threshold, beta_n, beta_p)

    def low_threshold_residual(gate):
        overdrive_n, overdrive_p = gate - threshold, supply - gate - threshold
        drain_p = (overdrive_p - (beta_n / beta_p) * overdrive_n) / 2
        return 0.5 * beta_n * overdrive_n**2 - beta_p * (
            overdrive_p * drain_p - 0.5 * drain_p**2
        )

    def high_threshold_residual(gate):
        overdrive_n, overdrive_p = gate - threshold, supply - gate - threshold
        drain_n = (overdrive_n - (beta_p / beta_n) * overdrive_p) / 2
        return beta_n * (overdrive_n * drain_n - 0.5 * drain_n**2) - (
            0.5 * beta_p * overdrive_p**2
        )

    low_threshold = bisect(low_threshold_residual, threshold, trip)
    high_threshold = bisect(high_threshold_residual, trip, supply - threshold)
    total_load = (30.98 + 3 * (12.65 + 17.71) + 5.755) * 1e-15
    fall = edge_time(total_load, 250e-6, 5, 0.7)
    rise = edge_time(total_load, 770e-6, 5, 0.8)
    setup_slack = 15 + sum((2, 5, 2)) - 4 - sum((2, 11, 2, 9, 2))
    hold_slack = sum((1, 9, 1, 6, 1)) - sum((3, 9, 3)) - 2
    checks = (
        ("Built-in potential (V)", built_in, 0.9161, 0.00005),
        ("p-side depletion at -4 V (um)", depletion_4v * 1e4 * donors / (acceptors + donors), 1.1305, 0.00005),
        ("n-side depletion at -4 V (um)", depletion_4v * 1e4 * acceptors / (acceptors + donors), 5.65e-5, 5e-8),
        ("Total depletion width at -4 V (um)", depletion_4v * 1e4, 1.1306, 0.00005),
        ("Zero-bias capacitance (fF)", epsilon_si * diode_area / depletion_zero * 1e15, 21.31, 0.005),
        ("Reverse-bias capacitance (fF)", epsilon_si * diode_area / depletion_4v * 1e15, 9.20, 0.005),
        ("Diffusion saturation current (A)", diffusion_current, 1.346e-17, 5e-21),
        ("Gate oxide capacitance (fF/um^2)", oxide * 1e3, 4.316, 0.0005),
        ("NMOS transconductance coefficient (uA/V^2)", mobility * oxide * 1e6, 194.2, 0.05),
        ("NMOS 100 mA overdrive (V)", overdrive_long, 10.147, 0.0005),
        ("NMOS 100 mA gate bias (V)", 0.7 + overdrive_long, 10.847, 0.0005),
        ("NMOS 1 kohm gate bias (V)", gate_resistive, 1.215, 0.0005),
        ("0.18 um NMOS 100 uA saturation boundary (V)", overdrive_short, 0.2157, 0.00005),
        ("0.18 um NMOS 50 uA linear drain bias (V)", linear_root, 0.0632, 0.00005),
        ("0.18 um NMOS gate bias at saturation boundary (V)", 0.5 + overdrive_short, 0.7157, 0.00005),
        ("0.18 um NMOS current at 0.69 V (uA)", small_signal_current[0] * 1e6, 77.615, 0.0005),
        ("0.18 um NMOS current at 0.70 V (uA)", small_signal_current[1] * 1e6, 86.000, 0.0005),
        ("0.18 um NMOS current at 0.71 V (uA)", small_signal_current[2] * 1e6, 94.815, 0.0005),
        ("Inverter switching voltage (V)", trip, 1.575, 0.0005),
        ("Inverter VIL (V)", low_threshold, 1.314, 0.0005),
        ("Inverter VIH (V)", high_threshold, 1.788, 0.0005),
        ("Balanced inverter switching voltage (V)", midpoint(supply, threshold, threshold, 1.1, 1.1), 1.650, 0.0005),
        ("NAND2 tied-input estimate (V)", midpoint(supply, threshold, threshold, 0.55 / 2, 0.40 * 2), 1.898, 0.0005),
        ("NOR2 tied-input estimate (V)", midpoint(supply, threshold, threshold, 0.55 * 2, 0.40 / 2), 1.268, 0.0005),
        ("5 V inverter midpoint by table column (V)", midpoint(5, 0.7, 0.8, 250, 770), 2.930, 0.0005),
        ("5 V inverter midpoint by coefficient subscripts (V)", midpoint(5, 0.7, 0.8, 550, 350), 2.253, 0.0005),
        ("Total load with fanout of three (fF)", total_load * 1e15, 127.815, 0.0005),
        ("90-to-10 percent fall (ps)", fall * 1e12, 342.2, 0.05),
        ("10-to-90 percent rise (ps)", rise * 1e12, 114.7, 0.05),
        ("Reciprocal of both edge intervals (GHz)", 1e-9 / (fall + rise), 2.19, 0.005),
        ("Setup slack (ns)", setup_slack, -6, 0),
        ("Hold slack (ns)", hold_slack, 1, 0),
    )
    for label, actual, expected, precision in checks:
        if not isclose(actual, expected, rel_tol=0, abs_tol=precision):
            raise ValueError(f"{label}: expected {expected}, calculated {actual}")
    print(f"PASS: {len(checks)} checks against the report's rounded results.")


if __name__ == "__main__":
    main()
