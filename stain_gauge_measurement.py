# =====================================================
#STRAIN GAUGE OUTPUT SIMULATION FOR BODY WEIGHT
# Wheatstone Bridge + Amplifier
# Outputs the theoretical amplified voltage for a given body weight
# Author: Suraj | Date: 2025-10-09
# ===================================================

# -----------------------------
# PARAMETERS
# -----------------------------
W = 75;               # Body weight (kg)
g = 9.81;             # Gravity (m/s^2)
A = 30e-4;            # Standing area 30 cm² = 30*10^-4 m²
E = 2e11;             # Young's modulus (Pa)
R_nom = 350;          # Strain gauge nominal resistance (Ohm)
GF = 2;               # Gauge factor
Vexc = 5;             # Excitation voltage (V)
G_amp = 1000;         # amplifier gain
# -----------------------------
# THEORETICAL CALCULATIONS
# -----------------------------
F = W * g;                           # Applied force
strain = F / (A * E);                # Strain (dimensionless)
deltaR = GF * R_nom * strain;        # Resistance change
Vbridge = (deltaR / (4*R_nom)) * Vexc;  # Bridge output voltage
Vout_amp =  G_amp * Vbridge;      # Amplified output voltage
# -----------------------------
print(f'Applied Strain: {strain:.12f}')
print(f'Delta R: {deltaR:.6f} Ohm')
print(f'Bridge Output Voltage: {Vbridge:.6f} V')
print(f'Amplified Output Voltage: {Vout_amp:.6f} V')
