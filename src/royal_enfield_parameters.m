function p = royal_enfield_parameters()
%ROYAL_ENFIELD_PARAMETERS Draft parameters for the first acceleration model.
%   p = royal_enfield_parameters() returns a structure of values with units
%   in their names. It does not simulate the motorcycle or load real data.
%   Source details and uncertainties are in docs/specs/plant-models/re650/.
%   All assumed values are starting choices, not measurements of this bike.

% User's intended recording: third gear, clutch engaged, full throttle.
p.initialSpeed_kmh = 40;
p.targetSpeed_kmh = 80;
p.extraMass_kg = 85;                % User estimate: rider, gear and luggage.

% Manufacturer reference values; exact 2021 market variant unconfirmed.
% Source: official UK technical sheet linked in re650-system-architecture.md.
p.bikeMass_kg = 217;                % Provisional kerb mass; fuel is included.
p.primaryRatio = 2.051;
p.thirdGearRatio = 1.429;
p.finalDriveRatio = 2.533;
p.rearTyreWidth_mm = 130;
p.rearTyreAspectRatio = 0.70;
p.rearRimDiameter_in = 18;

% Derived values: calculation does not make the reference values measured.
p.totalMass_kg = p.bikeMass_kg + p.extraMass_kg;
p.totalRatio = p.primaryRatio * p.thirdGearRatio * p.finalDriveRatio;
p.nominalRearRadius_m = p.rearRimDiameter_in * 0.0254 / 2 ...
    + p.rearTyreWidth_mm * p.rearTyreAspectRatio / 1000;
% Geometric tyre radius is only an initial proxy for effective rolling radius.
p.rollingRadius_m = p.nominalRearRadius_m;
p.initialSpeed_mps = p.initialSpeed_kmh / 3.6;
p.targetSpeed_mps = p.targetSpeed_kmh / 3.6;

% Assumptions for a teaching model, NOT published Interceptor specifications.
p.engineTorque_Nm = 45;             % Constant engine-side torque placeholder.
p.driveEfficiency = 0.90;           % Combined gearbox/chain efficiency.
p.dragArea_m2 = 0.60;               % Cd times frontal area, bike plus rider.
p.rollingCoefficient = 0.015;       % Simplified tyre rolling resistance.
p.airDensity_kgpm3 = 1.225;         % Assumed environment, not today's weather.
p.gravity_mps2 = 9.81;              % Rounded conventional gravity.
p.roadGrade_rad = 0;               % Flat-road scenario assumption.
p.headwind_mps = 0;                 % Still-air scenario assumption.

% Diagnostic prediction from locked driveline and no tyre slip.
p.rpmAt40 = p.initialSpeed_mps / p.rollingRadius_m ...
    * p.totalRatio * 60 / (2 * pi);
p.rpmAt80 = p.targetSpeed_mps / p.rollingRadius_m ...
    * p.totalRatio * 60 / (2 * pi);
end
