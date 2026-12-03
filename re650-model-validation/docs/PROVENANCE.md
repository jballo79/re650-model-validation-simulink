# Provenance and redistribution

This standalone collection contains a physical acceleration model, MATLAB helpers, and three real-vehicle recording sessions. Models retain their original numerical parameters and structure. Packaging changes make paths local, add guarded entry points and tests, and connect the existing comparison and diagnostic scripts to the bundled data.

`models/examples/` preserves earlier teaching stages. The `docs/step*.md` documents and `docs/specs/` are historical design explanations, not current accuracy-validation evidence. Current evidence is described in [VALIDATION.md](VALIDATION.md).

Torque donor and manufacturer reference URLs are preserved with the numerical assumptions in `src/royal_enfield_torque_curve.m`. The dimensional rotating-inertia explanation and its reference are in `docs/re650-acceleration.md`. These citations do not make the provisional model manufacturer-validated. The external source documents themselves are not bundled.

`data/recordings/` contains original decoded responses, raw CAN frames and session metadata, not synthetic examples. Review all metadata and vehicle information before making a repository public. No redistribution license has been selected for this project; select one deliberately before publishing. MATLAB and Simulink are separate proprietary products and require the user's own licenses.
