function g = squash(F)
%SQUASH  Compress large penalised costs so that one bad design cannot dominate learning.
g = F;  k = F > 1;  g(k) = 1 + log10(F(k));
end
