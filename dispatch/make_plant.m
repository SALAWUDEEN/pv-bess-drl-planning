function plant = make_plant(design, p)
%MAKE_PLANT  PV-BESS plant from a design (bus, PV MWp, BESS MW, BESS MWh).
plant.bus   = design.bus;
plant.Ppv   = max(design.Ppv, 0);
plant.Pbess = max(design.Pbess, 0);
plant.Ebess = max(design.Ebess, 0);
if plant.Pbess < 0.5 || plant.Ebess < 0.5
    plant.Pbess = 0;  plant.Ebess = 0;
end
plant.hasBess  = plant.Pbess > 0;
plant.has      = plant.Ppv >= 0.5 || plant.hasBess;
plant.Scap     = p.bess.invOversize * (plant.Ppv + plant.Pbess);
plant.cdeg     = deg_cost_rate(p);
plant.degAware = p.bess.degAware;
plant.voltCtrl = p.bess.voltControl;
plant.vset     = p.bess.vset;
end
