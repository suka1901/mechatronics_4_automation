
import numpy as np
import matplotlib.pyplot as plt

# Theoretical validation of unknown resistance in a Wheatstone bridge

def wheatstone_bridge(R1, R2, R3, V_source):
    """
    Function to validate the unknown resistance (Rx) theoretically 
    using Wheatstone bridge balance condition.
    
    Parameters:
        R1, R2, R3 : Known resistances (in ohms)
        V_source   : Supply voltage (in volts)
    """
    
    # Calculate the theoretical unknown resistance when bridge is balanced
    Rx = (R3 * R2) / R1
    
    print("----- Wheatstone Bridge Theoretical Validation -----")
    print(f"Known Resistances: R1 = {R1} Ω, R2 = {R2} Ω, R3 = {R3} Ω")
    print(f"Calculated Unknown Resistance (Rx): {Rx:.2f} Ω")
    
    # When balanced, potential difference across voltmeter (Vbd) ≈ 0
    # Let's check voltage division for confirmation
    V_AB = V_source * (R2 / (R1 + R2))
    V_AD = V_source * (Rx / (R3 + Rx))
    V_BD = abs(V_AB - V_AD)
    
    print(f"\nSupply Voltage: {V_source} V")
    print(f"Voltage at node B: {V_AB:.4f} V")
    print(f"Voltage at node D: {V_AD:.4f} V")
    print(f"Potential difference across voltagemeter (V_BD): {V_BD:.6f} V")
    
    if V_BD < 1e-6:
        print("\n Bridge is balanced. Rx is validated theoretically.")
    else:
        print("\n Bridge is not perfectly balanced. Adjust Rx for exact balance.")

# test values:
R1 = 300     # Ω
R2 = 350     # Ω
R3 = 300     # Ω
V_source = 10  # V

wheatstone_bridge(R1, R2, R3, V_source)

# Test parameters in V and ohms
Vs = 10.0      # supply voltage in V
R1 = 100.0     # ohm
R2 = 150.0     # ohm
R3 = 200.0     # ohm
Rg = 10.0      # voltagemeter internal resistance in ohm (finite)


def solve_nodes(Vs, R1, R2, R3, Rx, Rv):
    """
    Solves for node voltages VB and VD, and calculates Vbd (VB - VD)
    and voltmeter current Iv for a Wheatstone bridge with finite Rv.
    """
    g1 = 1.0 / R1
    g2 = 1.0 / R2
    g3 = 1.0 / R3
    gx = 1.0 / Rx
    gv = 0.0 if Rv == np.inf else 1.0 / Rv

    A = np.array([[g1 + g2 + gv,    -gv],
                  [   -gv,        g3 + gx + gv]])
    b = np.array([Vs * g1, Vs * g3])

    VB, VD = np.linalg.solve(A, b)
    Vbd = VB - VD
    Iv = 0.0 if Rv == np.inf else Vbd * gv
    return VB, VD, Vbd, Iv

# Balanced Rx for reference
Rx_bal = (R3 * R2) / R1
print(f"Balanced Rx (theoretical) = {Rx_bal:.3f} Ω")

# Range of Rx values to simulate (unbalanced conditions)
Rx_vals = np.linspace(Rx_bal * 0.5, Rx_bal * 1.5, 501)

# Different voltmeter internal resistances (ideal → realistic)
Rv_list = [np.inf, 10, 50]  # Ω

# --- Plot V_BD vs Rx for each Rv ---
plt.figure(figsize=(9,5))

for Rv in Rv_list:
    Vbd_vals = []
    for rx in Rx_vals:
        _, _, Vbd, _ = solve_nodes(Vs, R1, R2, R3, rx, Rv)
        Vbd_vals.append(Vbd)
    
    label = 'Ideal (Rv=∞)' if Rv == np.inf else f'Rv={Rv:.0f} Ω'
    plt.plot(Rx_vals, Vbd_vals, label=label)

# Add vertical line for balanced Rx
plt.axvline(Rx_bal, color='k', linestyle='--', linewidth=0.8)

# Annotate resistor values directly on the plot
text = f"R₁ = {R1:.0f} Ω,  R₂ = {R2:.0f} Ω,  R₃ = {R3:.0f} Ω"
plt.text(Rx_vals.mean(), np.max(Vbd_vals)*0.9, text,
         ha='center', fontsize=10, bbox=dict(facecolor='gray', alpha=0.7))

# Labels and aesthetics
plt.title("Wheatstone Bridge Voltage Across Voltmeter vs Rₓ\n")
plt.xlabel("Rₓ (Ω)")
plt.ylabel("Measured Voltage V_B - V_D (V)")
plt.legend()
plt.grid(True)
plt.tight_layout()
plt.show()


