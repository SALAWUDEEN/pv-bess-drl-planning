function c = cyc_class(mpc)
%CYC_CLASS  Load classes 1-2-3 assigned in turn to the load buses, by bus number.
c = zeros(1, size(mpc.bus, 1));
k = find(mpc.bus(:, 3) > 0);
c(k) = mod((0:numel(k) - 1), 3) + 1;
end
