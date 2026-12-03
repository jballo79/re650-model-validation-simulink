function curve = royal_enfield_torque_curve()
%ROYAL_ENFIELD_TORQUE_CURVE Provisional two-point full-throttle approximation.
%   This is NOT a measured torque curve for the user's 2021 motorcycle.
%   A 2022 donor dyno trend is normalized and anchored to a manufacturer
%   engine rating. Linear interpolation and endpoint clipping are assumptions.
%
%   Donor: Cycle World, Michael Gilbert, 2022-07-13:
%   https://www.cycleworld.com/story/bikes/royal-enfield-int650-dyno-test-2022/
%   Text reports about 34 lb-ft at 2500 rpm and 37.35 lb-ft at 5100 rpm.
%   These are rear-wheel-dyno results, not a measured crankshaft torque map.
%
%   Engine anchor: official UK Royal Enfield technical sheet:
%   https://www.royalenfield.com/content/dam/open-pdf/royal-enfield-interceptor_650-techincal-specifications-uk-english.pdf
%   Rated peak: 52.3 Nm at 5150 rpm; exact 2021 applicability unconfirmed.

curve.donorRpm = [2500, 5100];
curve.donorTorque_lbft = [34, 37.35];
curve.referencePeakTorque_Nm = 52.3;
curve.referencePeakRpm = 5150;

% Keep only the dimensionless donor low-rpm / peak torque ratio.
% This does not convert or use raw rear-wheel torque as crankshaft torque.
curve.rpm = [curve.donorRpm(1), curve.referencePeakRpm];
curve.engineTorque_Nm = curve.referencePeakTorque_Nm ...
    * curve.donorTorque_lbft / curve.donorTorque_lbft(end);

% The donor peak position is moved from 5100 to the rated 5150 rpm.
% The line between these sparse points is a modeling choice, not measured data.
curve.minimumRpm = curve.rpm(1);
curve.maximumRpm = curve.rpm(end);
curve.status = 'Provisional donor trend normalized to engine reference';
curve.torqueBasis = 'Approximate engine-side net torque; apply drive efficiency once';
curve.interpolation = 'Linear';
curve.outsideRange = 'Hold nearest endpoint; no validated extrapolation';
end
