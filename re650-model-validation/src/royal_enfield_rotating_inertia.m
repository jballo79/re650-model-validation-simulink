function rotating = royal_enfield_rotating_inertia()
%ROYAL_ENFIELD_ROTATING_INERTIA Lumped rotational acceleration-load assumption.
%   The equivalent mass is a vehicle-coordinate parameter for fixed third
%   gear and locked clutch, not extra physical vehicle mass or measured data.
%   Verified Interceptor wheel/engine moments of inertia were not obtained.
%   20 kg is a demonstration choice, not a calibrated or sourced bike value.
%
%   General equivalent-mass method: Chalmers Vehicle Dynamics Compendium,
%   section Longitudinal Dynamics, equation 3.10 in the indexed edition:
%   https://research.chalmers.se/publication/513850/file/513850_AdditionalFile_6d6b2921.pdf
%   The ideal kinematic relation is m_rot = sum(J_i*(omega_i/v)^2).
%   We do not infer individual component inertias from this lumped value.

rotating.equivalentMass_kg = 20;
rotating.exploratoryMasses_kg = [0, 20, 40];
rotating.status = 'Unmeasured demonstration assumption for fixed third gear';
rotating.scope = 'Combined rotational acceleration load at vehicle coordinate';
rotating.rangeMeaning = 'Exploratory cases, not confidence or physical bounds';
end
