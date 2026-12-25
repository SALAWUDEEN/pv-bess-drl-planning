function a = crf(r, n)
%CRF  Capital recovery factor r(1+r)^n / ((1+r)^n - 1).
a = r * (1 + r)^n / ((1 + r)^n - 1);
end
