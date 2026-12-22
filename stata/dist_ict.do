* Beyond Infrastructure: The Role of Digital Readiness in Shaping International ICT Trade

* 1. Panel

import delimited "data/processed/dist_ict_final.csv", clear varnames(1) asdouble
keep if inrange(year, 2008, 2024)


encode country_i, gen(exp)
encode country_j, gen(imp)
egen exp_year = group(exp year)
egen imp_year = group(imp year)
egen dyad = group(exp imp)
xtset dyad year

* Trade values in thousands of USD
gen double ex_services_ict_ths = ex_services_ict * 1000
gen double lgdp_i = ln(gdp_i)
gen double lgdp_j = ln(gdp_j)
gen double infra_dist2 = infra_dist_norm^2

sum ex_goods_ict ex_services_ict_ths infra_dist_norm ready_dist lgdp_i lgdp_j
save "data/processed/digital_distance.dta", replace
capture mkdir "outputs"
capture mkdir "outputs/tables"
capture mkdir "outputs/figures"

cd "outputs/tables"
* Descriptive statistics (Table A.2)

label variable ex_goods_ict         "ICT goods exports"
label variable ex_services_ict_ths  "ICT services exports"
label variable ready_dist           "Digital readiness distance"
label variable infra_dist_norm      "Infrastructure distance"
label variable infra_dist2          "Infrastructure distance squared"
label variable lgdp_i               "Exporter GDP, log"
label variable lgdp_j               "Importer GDP, log"
label variable ftri_i_overall       "Exporter FTRI"
label variable ftri_j_overall       "Importer FTRI"
label variable infra_i_norm         "Exporter infrastructure index"
label variable infra_j_norm         "Importer infrastructure index"

asdoc tabstat ex_goods_ict ex_services_ict_ths ///
    ready_dist infra_dist_norm infra_dist2 ///
    lgdp_i lgdp_j ftri_i_overall ftri_j_overall ///
    infra_i_norm infra_j_norm, ///
    stat(N mean sd min p25 median p75 max) ///
    columns(statistics) dec(3) label ///
    save(TableA2.doc) replace
cd "../.."


* 2. Figures

gen double ln_ex_goods_ict = ln(ex_goods_ict + 1)
gen double ln_ex_services_ict_ths = ln(ex_services_ict_ths + 1)

*  Figure 1. Infrastructure distance
twoway (scatter ex_goods_ict infra_dist_norm, mcolor(gs10%30) ) ///
    (lfit ex_goods_ict infra_dist_norm, lcolor(black)), ///
    xtitle("Infra Distance") ytitle("Goods ICT") legend(off) name(g1, replace)

twoway (scatter ln_ex_goods_ict infra_dist_norm, mcolor(gs10%30) msize(small)) ///
    (qfit ln_ex_goods_ict infra_dist_norm, lcolor(black)), ///
    xtitle("Infra Distance") ytitle("ln(ICT goods + 1)") legend(off) name(g2, replace)

twoway (scatter ex_services_ict_ths infra_dist_norm, mcolor(gs10%30) msize(small)) ///
    (lfit ex_services_ict_ths infra_dist_norm, lcolor(black)), ///
    xtitle("Infra Distance") ytitle("Services ICT") legend(off) name(g3, replace)

twoway (scatter ln_ex_services_ict_ths infra_dist_norm, mcolor(gs10%30) msize(small)) ///
    (qfit ln_ex_services_ict_ths infra_dist_norm, lcolor(gray)), ///
    xtitle("Infra Distance") ytitle("ln(ICT services + 1)") legend(off) name(g4, replace)

graph combine g1 g2 g3 g4, cols(2) graphregion(color(white))
graph export "outputs/figures/figure1.png", width(3600) replace

* Figure 2. Readiness distance

twoway (scatter ex_goods_ict ready_dist, mcolor(gs10%30) msize(small)) ///
    (lfit ex_goods_ict ready_dist, lcolor(black)), ///
    xtitle("Readiness Distance") ytitle("Goods ICT") legend(off) name(g5, replace)

twoway (scatter ex_services_ict_ths ready_dist, mcolor(gs10%30) msize(small)) ///
    (lfit ex_services_ict_ths ready_dist, lcolor(black)), ///
    xtitle("Readiness Distance") ytitle("Services ICT") legend(off) name(g6, replace)

graph combine g5 g6, cols(2) xsize(8) ysize(3) graphregion(color(white))
graph export "outputs/figures/figure2.png", width(3600) replace

* 3. Table 1. Quadratic specification

cd "outputs/tables"

* Full MRT
asdoc ppmlhdfe ex_goods_ict L.infra_dist_norm L.infra_dist2 L.ready_dist, ///
    absorb(exp_year imp_year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table1) replace
scalar bg = _b[L.infra_dist_norm]
scalar qg = _b[L.infra_dist2]
nlcom -_b[L.infra_dist_norm]/(2*_b[L.infra_dist2])

asdoc ppmlhdfe ex_services_ict_ths L.infra_dist_norm L.infra_dist2 L.ready_dist, ///
    absorb(exp_year imp_year dyad) cluster(dyad) nest cnames(ICT Services) save(Table1)
scalar bs = _b[L.infra_dist_norm]
scalar qs = _b[L.infra_dist2]
nlcom -_b[L.infra_dist_norm]/(2*_b[L.infra_dist2])

* Partial MRT
asdoc ppmlhdfe ex_goods_ict L.infra_dist_norm L.infra_dist2 L.ready_dist L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table1)
gen byte sample_goods = e(sample)

asdoc ppmlhdfe ex_services_ict_ths L.infra_dist_norm L.infra_dist2 L.ready_dist L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Services) save(Table1)
gen byte sample_services = e(sample)


* 4. Table 2. Linear specification

* Full MRT
asdoc ppmlhdfe ex_goods_ict L.infra_dist_norm L.ready_dist, ///
    absorb(exp_year imp_year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table2) replace

asdoc ppmlhdfe ex_services_ict_ths L.infra_dist_norm L.ready_dist, ///
    absorb(exp_year imp_year dyad) cluster(dyad) nest cnames(ICT Services) save(Table2)

* Partial MRT
asdoc ppmlhdfe ex_goods_ict L.infra_dist_norm L.ready_dist L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table2)

asdoc ppmlhdfe ex_services_ict_ths L.infra_dist_norm L.ready_dist L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Services) save(Table2)

	
* 5. Tables 3 and 4. Exact percentage changes for a 0.1 increase
* Coefficients from Table 1, columns 1 and 2. No increase is feasible at x = 1.

* ICT goods
preserve
clear
set obs 9
gen double x = (_n + 1)/10
gen double slope = bg + 2*qg*x
gen double pct_change = 100*(exp(0.1*slope + 0.01*qg) - 1) if x <= 0.9
asdoc list x slope pct_change, noobs dec(4) save(Table3) replace
restore

* ICT services. The third row is the estimated turning point.
preserve
clear
input double x
0.05
0.10
.
0.20
0.30
0.40
0.50
0.70
1.00
end
replace x = -bs/(2*qs) in 3
gen double slope = bs + 2*qs*x
gen double pct_change = 100*(exp(0.1*slope + 0.01*qs) - 1) if inrange(x,0,0.9)
asdoc list x slope pct_change, noobs dec(4) save(Table4) replace
restore


* 6. Table 5. Directional robustness checks

gen double ready_diff_signed = ftri_i_overall - ftri_j_overall
gen double infra_diff_signed = infra_i_norm - infra_j_norm

* Preserve missing values on both sides of each gap
gen double ready_adv_exp = max(ready_diff_signed, 0) if !missing(ready_diff_signed)
gen double ready_disadv_exp = max(-ready_diff_signed, 0) if !missing(ready_diff_signed)
gen double infra_adv_exp = max(infra_diff_signed, 0) if !missing(infra_diff_signed)
gen double infra_disadv_exp = max(-infra_diff_signed, 0) if !missing(infra_diff_signed)

gen double infra_adv_exp2 = infra_adv_exp^2
gen double infra_disadv_exp2 = infra_disadv_exp^2

* Compare estimation samples with Table 1, columns 3 and 4
* Each count reports the number of differing observations.

* Linear
asdoc ppmlhdfe ex_goods_ict L.infra_adv_exp L.infra_disadv_exp ///
    L.ready_adv_exp L.ready_disadv_exp L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table5) replace
count if e(sample) != sample_goods
test L.infra_adv_exp = L.infra_disadv_exp
test L.ready_adv_exp = L.ready_disadv_exp

asdoc ppmlhdfe ex_services_ict_ths L.infra_adv_exp L.infra_disadv_exp ///
    L.ready_adv_exp L.ready_disadv_exp L.lgdp_i L.lgdp_j, ///
    absorb(year dyad) cluster(dyad) nest cnames(ICT Services) save(Table5)
count if e(sample) != sample_services
test L.infra_adv_exp = L.infra_disadv_exp
test L.ready_adv_exp = L.ready_disadv_exp

* Quadratic
asdoc ppmlhdfe ex_goods_ict L.infra_adv_exp L.infra_adv_exp2 ///
    L.infra_disadv_exp L.infra_disadv_exp2 L.ready_adv_exp L.ready_disadv_exp ///
    L.lgdp_i L.lgdp_j, absorb(year dyad) cluster(dyad) nest cnames(ICT Goods) save(Table5)
count if e(sample) != sample_goods
test L.ready_adv_exp = L.ready_disadv_exp

asdoc ppmlhdfe ex_services_ict_ths L.infra_adv_exp L.infra_adv_exp2 ///
    L.infra_disadv_exp L.infra_disadv_exp2 L.ready_adv_exp L.ready_disadv_exp ///
    L.lgdp_i L.lgdp_j, absorb(year dyad) cluster(dyad) nest cnames(ICT Services) save(Table5)
count if e(sample) != sample_services
test L.ready_adv_exp = L.ready_disadv_exp
cd "../.."
