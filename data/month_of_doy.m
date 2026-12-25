function m = month_of_doy(doy)
%MONTH_OF_DOY  Month (1-12) of a day of year (non-leap year).
edges = cumsum([0 31 28 31 30 31 30 31 31 30 31 30 31]);
m = discretize(doy, edges + 0.5);
end
