function c = tariff_of_hour(hod, p)
%TARIFF_OF_HOUR  Time-of-use energy price (US$/MWh) for hour(s) of day 0..23.
c = p.econ.tariffBands(2) * ones(size(hod));
c(ismember(hod, p.econ.offPeakHours)) = p.econ.tariffBands(1);
c(ismember(hod, p.econ.peakHours))    = p.econ.tariffBands(3);
end
