********************************************************************************
********************************************************************************
** The Signals We Give: Performance feedback, gender, and competition
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
Analysis: Generates Main Text Figures
*/
********************************************************************************

********** CHANGE DIRECTORY HERE **********

// Root folder is your corresponding Dropbox/STATA folder.
// Directory will be used throughout rest of file, so subsequent paths do not need to be updated.

global path "..."

********************************************************************************

********** PREAMBLE **********

cd "$path"
drop _all
macro drop _all
set more off
set seed 12345

cap mkdir "Figures"
cap mkdir "Tables"

set scheme s2color

********************************************************************************
**# MAIN FIGURES ***************************************************************
********************************************************************************

**# Figure 2(a): Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, and treatment) [Main Experiment]

// Overall

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		local cond "if signalbottom==`x' & signalprecise==`y'"
		ci proportions sentvaguefeedback `cond'
		replace r_lb=r(lb) `cond'
		replace r_ub=r(ub) `cond'
	}
}

* Generate stars
tab sentvaguefeedback signalbottom if signalprecise, exact
local pval_star = round(r(p_exact),.001)
global stars_precise = "n.s."
if `pval_star'<0.10{
	global stars_precise = "*"
}
if `pval_star'<0.05{
	global stars_precise = "**"
}
if `pval_star'<0.01{
	global stars_precise = "***"
}
tab sentvaguefeedback signalbottom if signalvague, exact
local pval_star = round(r(p_exact),.001)
global stars_vague = "n.s."
if `pval_star'<0.10{
	global stars_vague = "*"
}
if `pval_star'<0.05{
	global stars_vague = "**"
}
if `pval_star'<0.01{
	global stars_vague = "***"
}

* Generate Ns
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		qui count if signal`x' & signal`y'
		global N_`x'_`y'=r(N)
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signalprecise)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if !signalbottom & signalprecise
replace group1=2.5 if signalbottom & signalprecise
replace group1=4.5 if !signalbottom & !signalprecise
replace group1=6 if signalbottom & !signalprecise

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+2
replace markerlab1="${stars_vague}" if !signalprecise
replace markerlab1="${stars_precise}" if signalprecise
bys signalprecise: egen markerx1=mean(group)

* Plot
twoway (bar sentvaguefeedback group1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group if signalprecise==0, lcolor(black)) ///
	(line ly1 group if signalprecise==1, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_precise_top)" "' 			///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top)" "' 			///
	6 `" "Negative" "({it:N} = $N_vague_bottom)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-pooled.eps", replace

window manage close graph _all

* Tabulation by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone

tab sentvaguefeedback
tab sentvaguefeedback if signalprecise & signaltop
tab sentvaguefeedback if signalvague & signaltop
tab sentvaguefeedback if signalprecise & signalbottom
tab sentvaguefeedback if signalvague & signalbottom

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone

tab sentvaguefeedback signalbottom if signalprecise, exact
tab sentvaguefeedback signalbottom if signalvague, exact

********************************************************************************
********************************************************************************

**# Figure 2(b) and 2(c): Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, and treatment) [Main Experiment]

// Non-Instrumental Feedback, Instrumental Feedback

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom==`x' & signalprecise==`y' & treatinst==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach x in precise vague {
	tab sentvaguefeedback signalbottom if treatinst & signal`x', exact
	local pval_star = round(r(p_exact),.001)
	global stars_ins_`x' = "n.s."
	if `pval_star'<0.10{
		global stars_ins_`x' = "*"
	}
	if `pval_star'<0.05{
		global stars_ins_`x' = "**"
	}
	if `pval_star'<0.01{
		global stars_ins_`x' = "***"
	}
}
foreach x in precise vague {
	tab sentvaguefeedback signalbottom if !treatinst & signal`x', exact
	local pval_star = round(r(p_exact),.001)
	global stars_nonins_`x' = "n.s."
	if `pval_star'<0.10{
		global stars_nonins_`x' = "*"
	}
	if `pval_star'<0.05{
		global stars_nonins_`x' = "**"
	}
	if `pval_star'<0.01{
		global stars_nonins_`x' = "***"
	}
}

* Generate Ns
foreach t of numlist 0/1 {
	foreach x in "precise" "vague" {
		foreach y in "bottom" "top" {
			qui count if signal`x' & signal`y' & treatinst==`t'
			global N_`x'_`y'_`t'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signalprecise signalvague treatinst)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if !signalbottom & signalprecise
replace group1=2.5 if signalbottom & signalprecise
replace group1=4.5 if !signalbottom & !signalprecise
replace group1=6 if signalbottom & !signalprecise

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+2
foreach x in precise vague {
	replace markerlab1="${stars_ins_`x'}" if treatinst & signal`x'
	replace markerlab1="${stars_nonins_`x'}" if !treatinst & signal`x'
}
bys signalprecise: egen markerx1=mean(group)

* Plot: (b) Non-Instrumental treatment
twoway (bar sentvaguefeedback group1 if !treatinst, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1 if !treatinst, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise==0, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise==1, lcolor(black)) ///
	(scatter markery1 markerx1 if !treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_precise_top_0)" "' 		///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom_0)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top_0)" "' 		///
	6 `" "Negative" "({it:N} = $N_vague_bottom_0)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-non_ins.eps", replace

window manage close graph _all

* Plot: (c) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise==0, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise==1, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_precise_top_1)" "'		///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom_1)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top_1)" "'		///
	6 `" "Negative" "({it:N} = $N_vague_bottom_1)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-ins.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone

tab sentvaguefeedback treatinst if !signalbottom & signalprecise, exact
tab sentvaguefeedback treatinst if signalbottom & signalprecise, exact
tab sentvaguefeedback treatinst if !signalbottom & signalvague, exact
tab sentvaguefeedback treatinst if signalbottom & signalvague, exact

tab sentvaguefeedback signalbottom if !treatinst & signalvague, exact
tab sentvaguefeedback signalbottom if !treatinst & signalprecise, exact
tab sentvaguefeedback signalbottom if treatinst & signalprecise, exact
tab sentvaguefeedback signalbottom if treatinst & signalvague, exact

********************************************************************************
********************************************************************************

**# Figure 3: Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, treatment, and advisee's gender) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach y of numlist 0/1 {
			foreach z of numlist 0/1 {
				local cond "if signalprecise==`w' & signalbottom==`x' & treatinst==`y' & workerfemale==`z'"
				ci proportions sentvaguefeedback `cond'
				replace r_lb=r(lb) `cond'
				replace r_ub=r(ub) `cond'
			}
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		tab sentvaguefeedback workerfemale if treatinst & signal`x' & signal`y', exact
		local pval_star = round(r(p_exact),.001)
		global stars_ins_`x'_`y' = "n.s."
		if `pval_star'<0.10{
			global stars_ins_`x'_`y' = "*"
		}
		if `pval_star'<0.05{
			global stars_ins_`x'_`y' = "**"
		}
		if `pval_star'<0.01{
			global stars_ins_`x'_`y' = "***"
		}
	}
}
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		tab sentvaguefeedback workerfemale if !treatinst & signal`x' & signal`y', exact
		local pval_star = round(r(p_exact),.001)
		global stars_nonins_`x'_`y' = "n.s."
		if `pval_star'<0.10{
			global stars_nonins_`x'_`y' = "*"
		}
		if `pval_star'<0.05{
			global stars_nonins_`x'_`y' = "**"
		}
		if `pval_star'<0.01{
			global stars_nonins_`x'_`y' = "***"
		}
	}
}

* Generate Ns
foreach t of numlist 0/1 {
	foreach x in "precise" "vague" {
		foreach y in "bottom" "top" {
			foreach g in "female" "male" {
				qui count if signal`x' & signal`y' & worker`g' & treatinst==`t'
				global N_`x'_`y'_`g'_`t'=r(N)
			}
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom signaltop treatinst workerfemale)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if signalprecise & !workerfemale & !signalbottom
replace group1=2 if signalprecise & workerfemale & !signalbottom
replace group1=4 if signalprecise & !workerfemale & signalbottom
replace group1=5 if signalprecise & workerfemale & signalbottom
replace group1=7 if !signalprecise & !workerfemale & !signalbottom
replace group1=8 if !signalprecise & workerfemale & !signalbottom
replace group1=10 if !signalprecise & !workerfemale & signalbottom
replace group1=11 if !signalprecise & workerfemale & signalbottom

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+3
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		replace markerlab1="${stars_ins_`x'_`y'}" if treatinst & signal`x' & signal`y'
		replace markerlab1="${stars_nonins_`x'_`y'}" if !treatinst & signal`x' & signal`y'
	}
}
bys signalvague signalbottom: egen markerx1=mean(group)

* Plot: (a) Non-Instrumental treatment
twoway (bar sentvaguefeedback group1 if !treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if !treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if !treatinst, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise & signaltop, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise & signalbottom, lcolor(black)) ///
	(line ly1 group if !treatinst & signalvague & signaltop, lcolor(black)) ///
	(line ly1 group if !treatinst & signalvague & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1 if !treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_male_0, $N_precise_top_female_0)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_male_0, $N_precise_bottom_female_0)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_male_0, $N_vague_top_female_0)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_male_0, $N_vague_bottom_female_0)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_workergender-non_ins.eps", replace

window manage close graph _all

* Plot: (b) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise & signaltop, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise & signalbottom, lcolor(black)) ///
	(line ly1 group if treatinst & signalvague & signaltop, lcolor(black)) ///
	(line ly1 group if treatinst & signalvague & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_male_1, $N_precise_top_female_1)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_male_1, $N_precise_bottom_female_1)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_male_1, $N_vague_top_female_1)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_male_1, $N_vague_bottom_female_1)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_workergender-ins.eps", replace

window manage close graph _all

* Tabulation by signal category
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7

tab sentvaguefeedback if !treatinst & signalvague & signalbottom & workerfemale
tab sentvaguefeedback if !treatinst & signalvague & signalbottom & workermale
tab sentvaguefeedback if !treatinst & signalvague & signaltop & workerfemale
tab sentvaguefeedback if !treatinst & signalvague & signaltop & workermale

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7

tab sentvaguefeedback workerfemale if !treatinst & signalvague & signalbottom, exact
tab sentvaguefeedback workerfemale if !treatinst & signalvague & signaltop, exact

tab sentvaguefeedback workerfemale if !treatinst & signalprecise & signalbottom, exact
tab sentvaguefeedback workerfemale if !treatinst & signalprecise & signaltop, exact

tab sentvaguefeedback workerfemale if treatinst & signalprecise & signalbottom, exact
tab sentvaguefeedback workerfemale if treatinst & signalprecise & signaltop, exact

tab sentvaguefeedback workerfemale if treatinst & signalvague & signalbottom, exact
tab sentvaguefeedback workerfemale if treatinst & signalvague & signaltop, exact


********************************************************************************
********************************************************************************

**# Figure 4: Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental (by advisor's second-order belief) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop if workergender==-1

* Compute median second-order beliefs
sum beliefworker_exp_prior_rank, detail
local HO_median=r(p50)
gen HO_abovemedian= beliefworker_exp_prior_rank<=`HO_median'

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach y of numlist 0/1 {
			foreach z of numlist 0/1 {
				foreach a of numlist 0/1 {
					local cond "if signalprecise==`w' & signalbottom==`x' & treatinst==`y' & workerfemale==`z' & HO_abovemedian==`a'"
					ci proportions sentvaguefeedback `cond'
					replace r_lb=r(lb) `cond'
					replace r_ub=r(ub) `cond'
				}
			}
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		foreach z of numlist 0/1 {
			tab sentvaguefeedback workerfemale if treatinst & signal`x' & signal`y' & HO_abovemedian==`z', exact
			local pval_star = round(r(p_exact),.001)
			global stars_ins_`x'_`y'_`z' = "n.s."
			if `pval_star'<0.10{
				global stars_ins_`x'_`y'_`z' = "*"
			}
			if `pval_star'<0.05{
				global stars_ins_`x'_`y'_`z' = "**"
			}
			if `pval_star'<0.01{
				global stars_ins_`x'_`y'_`z' = "***"
			}
		}
	}
}
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		foreach z of numlist 0/1 {
			tab sentvaguefeedback workerfemale if !treatinst & signal`x' & signal`y' & HO_abovemedian==`z', exact
			local pval_star = round(r(p_exact),.001)
			global stars_nonins_`x'_`y'_`z' = "n.s."
			if `pval_star'<0.10{
				global stars_nonins_`x'_`y'_`z' = "*"
			}
			if `pval_star'<0.05{
				global stars_nonins_`x'_`y'_`z' = "**"
			}
			if `pval_star'<0.01{
				global stars_nonins_`x'_`y'_`z' = "***"
			}
		}
	}
}

* Generate Ns
foreach z of numlist 0/1 {
	foreach t of numlist 0/1 {
		foreach x in "precise" "vague" {
			foreach y in "bottom" "top" {
				foreach g in "female" "male" {
					qui count if !treatinst & signal`x' & signal`y' & worker`g' & HO_abovemedian==`z'
					global N_`x'_`y'_`g'_`t'_`z'=r(N)
				}
			}
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom signaltop treatinst workerfemale HO_abovemedian)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if signalprecise & !workerfemale & !signalbottom
replace group1=2 if signalprecise & workerfemale & !signalbottom
replace group1=4 if signalprecise & !workerfemale & signalbottom
replace group1=5 if signalprecise & workerfemale & signalbottom
replace group1=7 if !signalprecise & !workerfemale & !signalbottom
replace group1=8 if !signalprecise & workerfemale & !signalbottom
replace group1=10 if !signalprecise & !workerfemale & signalbottom
replace group1=11 if !signalprecise & workerfemale & signalbottom

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+4
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		foreach z of numlist 0/1 {
			replace markerlab1="${stars_ins_`x'_`y'_`z'}" if treatinst & signal`x' & signal`y' & HO_abovemedian==`z'
			replace markerlab1="${stars_nonins_`x'_`y'_`z'}" if !treatinst & signal`x' & signal`y' & HO_abovemedian==`z'
		}
	}
}
bys signalvague signalbottom: egen markerx1=mean(group)

* (a) and (b): Non-Instrumental treatment (above-median = 1, below-median = 0)
foreach x of numlist 1 0 {
	twoway (bar sentvaguefeedback group1 if !treatinst & !workerfemale & HO_abovemedian==`x', fcolor(gs4) lcolor(gs4)) ///
		(bar sentvaguefeedback group1 if !treatinst & workerfemale & HO_abovemedian==`x', fcolor(gs12) lcolor(gs12)) ///
		(rcap r_lb r_ub group1 if !treatinst & HO_abovemedian==`x', lcolor(black)) ///
		(line ly1 group if !treatinst & HO_abovemedian==`x' & signalprecise & signaltop, lcolor(black)) ///
		(line ly1 group if !treatinst & HO_abovemedian==`x' & signalprecise & signalbottom, lcolor(black)) ///
		(line ly1 group if !treatinst & HO_abovemedian==`x' & signalvague & signaltop, lcolor(black)) ///
		(line ly1 group if !treatinst & HO_abovemedian==`x' & signalvague & signalbottom, lcolor(black)) ///
		(scatter markery1 markerx1 if !treatinst & HO_abovemedian==`x', mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
		, ///
		xtitle(" ") xlabel( ///
		1.5 `" "Positive" "({it:N} = ${N_precise_top_male_0_`x'}, ${N_precise_top_female_0_`x'})" "' 			///
		4.5 `" "Negative" "({it:N} = ${N_precise_bottom_male_0_`x'}, ${N_precise_bottom_female_0_`x'})" "' 	///
		7.5 `" "Positive" "({it:N} = ${N_vague_top_male_0_`x'}, ${N_vague_top_female_0_`x'})" "' 			///
		10.5 `" "Negative" "({it:N} = ${N_vague_bottom_male_0_`x'}, ${N_vague_bottom_female_0_`x'})" "' 		///
		3 `" " " " " "{bf:Precise}"   "' 					///
		9 `" " " " " "{bf:Vague}"   "' 						///
		5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
		, noticks) ///
		xscale(range(0 12)) ///
		yscale(range(0 100)) ylabel(0(20)100, labsize(medlarge) angle(horizontal)) ///
		ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
		legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
		graphregion(color(white)) bgcolor(white)
	graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_HOmedian-non_ins-abovemedianHO_`x'.eps", replace
}

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7

sum beliefworker_exp_prior_rank, detail
local HO_median=r(p50)
gen HO_abovemedian= beliefworker_exp_prior_rank<=`HO_median'

drop if treatinst

tab sentvaguefeedback workerfemale if HO_abovemedian & signalvague & signalbottom, exact
tab sentvaguefeedback workerfemale if !HO_abovemedian & signalvague & signalbottom, exact

********************************************************************************
********************************************************************************

**# Figure 5: Proportion of advisees choosing to enter tournament

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited

replace managerfeedbacknone=1 if !treatinst
replace managerfeedbackgood=0 if !treatinst
replace managerfeedbackbad=0 if !treatinst

* Generate CIs
gen r_lb_1=.
gen r_ub_1=.
gen r_lb_2=.
gen r_ub_2=.

* Generate CIs for Instrumental Feedback
foreach x of numlist 0/1 {
	foreach z of numlist 0/1 {
		foreach c of numlist 1/2 {
			local cond "if treatinst & managerfeedbackgood==`x' & managerfeedbacknone==0 & female==`z'"
			ci proportions compchoice`c' `cond'
			replace r_lb_`c'=r(lb) `cond'
			replace r_ub_`c'=r(ub) `cond'
		}
	}
}

* Generate CIs for Instrumental No Feedback
foreach z of numlist 0/1 {
	foreach c of numlist 1/2 {
		local cond "if treatinst & managerfeedbacknone==1 & female==`z'"
		ci proportions compchoice`c' `cond'
		replace r_lb_`c'=r(lb) `cond'
		replace r_ub_`c'=r(ub) `cond'
	}
}

* Generate CIs for Non-Instrumental Feedback
foreach z of numlist 0/1 {
	foreach c of numlist 1/2 {
		local cond "if !treatinst & female==`z'"
		ci proportions compchoice`c' `cond'
		replace r_lb_`c'=r(lb) `cond'
		replace r_ub_`c'=r(ub) `cond'
	}
}

* Generate stars
foreach g in "male" "female" {
	global stars_nonins_`g' = "n.s."
	signrank compchoice1=compchoice2 if `g' & !treatinst, exact
	local pval_star = round(r(p_exact),.001)
	if `pval_star'<0.10{
		global stars_nonins_`g' = "*"
	}
	if `pval_star'<0.05{
		global stars_nonins_`g' = "**"
	}
	if `pval_star'<0.01{
		global stars_nonins_`g' = "***"
	}
	
	global stars_none_`g' = "n.s."
	signrank compchoice1=compchoice2 if `g' & treatinst & managerfeedbacknone, exact
	local pval_star = round(r(p_exact),.001)
	if `pval_star'<0.10{
		global stars_none_`g' = "*"
	}
	if `pval_star'<0.05{
		global stars_none_`g' = "**"
	}
	if `pval_star'<0.01{
		global stars_none_`g' = "***"
	}
	
	foreach s in "good" "bad" {
		global stars_`s'_`g' = "n.s."
		signrank compchoice1=compchoice2 if `g' & treatinst & managerfeedback`s', exact
		local pval_star = round(r(p_exact),.001)
		if `pval_star'<0.10{
			global stars_`s'_`g' = "*"
		}
		if `pval_star'<0.05{
			global stars_`s'_`g' = "**"
		}
		if `pval_star'<0.01{
			global stars_`s'_`g' = "***"
		}
	}
}

* Generate Ns
foreach g in "male" "female" {
	qui count if !treatinst & `g'
	global N_nonins_`g'=r(N)
	qui count if treatinst & managerfeedbacknone & `g'
	global N_none_`g'=r(N)
	foreach s in "good" "bad" {
		qui count if treatinst & managerfeedback`s' & `g'
		global N_`s'_`g'=r(N)
	}
}

* Collapse and reshape data
collapse (mean) compchoice1 compchoice2 r_lb_1 r_ub_1 r_lb_2 r_ub_2, by(treatinst managerfeedbackgood managerfeedbackbad managerfeedbacknone male female)

gen tempid=_n
reshape long compchoice r_lb_ r_ub_, i(tempid) j(choicenum)

* Setup plot (location of bars and stars)
// choice1
gen group=.
replace group=1 if !treatinst
replace group=6 if treatinst & managerfeedbacknone
replace group=10 if treatinst & managerfeedbackgood
replace group=14 if treatinst & managerfeedbackbad
// choice2
replace group=group+1 if choicenum==2

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.1
replace markery1=ly1+0.05
foreach g in "male" "female" {
	replace markerlab1="${stars_nonins_`g'}" if choicenum==1 & !treatinst & `g'
	replace markerlab1="${stars_none_`g'}" if choicenum==1 & treatinst & managerfeedbacknone & `g'
	foreach s in "good" "bad" {
		replace markerlab1="${stars_`s'_`g'}" if choicenum==1 & treatinst & managerfeedback`s' & `g'
	}
}
bys treatinst managerfeedbacknone managerfeedbackgood managerfeedbackbad: egen markerx1=mean(group)

* Plot
foreach g in "male" "female" {
	twoway (bar compchoice group if choicenum==1, fcolor(gs6) lcolor(gs6)) ///
		(bar compchoice group if choicenum==2, fcolor(white) lcolor(black)) ///
		(rcap r_lb_ r_ub_ group, lcolor(black)) ///
		(line ly1 group if !treatinst, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbacknone, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbackgood, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbackbad, lcolor(black)) ///
		(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
		if `g', ///
		xtitle(" ") xlabel( ///
			1.5 `" "Non-" "Instrumental" "Feedback" "({it:N} = ${N_nonins_`g'})" "'	///
			6.5 `" "No" "Feedback" "({it:N} = ${N_none_`g'})" "'			///
			10.5 `" "Positive" "Feedback" "({it:N} = ${N_good_`g'})" "'	///
			14.5 `" "Negative" "Feedback" "({it:N} = ${N_bad_`g'})" "'	///
			10.5 `" " " " " " " " " "Instrumental Feedback" "'				///
			, labsize(medsmall) noticks) ///
		xscale(range(0 16)) ///
		yscale(range(0 1)) ylabel(0(.2)1, labsize(medlarge) angle(horizontal)) ///
		ytitle("Proportion of Advisees Competing", size(medlarge)) ///
		legend(order(1 "Baseline / Initial Decision" 2 "Revised Decision")) ///
		graphregion(color(white)) bgcolor(white) scheme(s2color)
	graph export "Figures/worker-main-comp1_2-by_signalvalence-`g'.eps", replace
}

window manage close graph _all

* Signed-rank tests

use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited

gen managerfeedbackcat_coarse=.
replace managerfeedbackcat_coarse=1 if managerfeedbackcat==7
replace managerfeedbackcat_coarse=2 if managerfeedbackcat==6
replace managerfeedbackcat_coarse=3 if managerfeedbackcat==5
replace managerfeedbackcat_coarse=4 if managerfeedbackcat==3 | managerfeedbackcat==4
replace managerfeedbackcat_coarse=5 if managerfeedbackcat==1 | managerfeedbackcat==2

gen compchoicechange_binary=.
replace compchoicechange_binary=1 if compchoicechange!=0
replace compchoicechange_binary=0 if compchoicechange==0

// Non-instrumental feedback
tab compchoicechange_binary managerfeedbackcat_coarse if !treatinst, exact

// Instrumental feedback
signrank compchoice1=compchoice2 if female & treatinst & managerfeedbacknone, exact
signrank compchoice1=compchoice2 if male & treatinst & managerfeedbacknone, exact

signrank compchoice1=compchoice2 if female & treatinst & managerfeedbackbad, exact
signrank compchoice1=compchoice2 if male & treatinst & managerfeedbackbad, exact
signrank compchoice1=compchoice2 if female & treatinst & managerfeedbackgood, exact
signrank compchoice1=compchoice2 if male & treatinst & managerfeedbackgood, exact

********************************************************************************
********************************************************************************

**# Figure 6(a): Advisees' decisions and earnings in the instrumental treatment

// Gender Competition Gap

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
keep if treatinst==1

* Generate CIs
gen r_lb_1=.
gen r_ub_1=.
gen r_lb_2=.
gen r_ub_2=.

foreach z of numlist 0/1 {
	foreach c of numlist 1/2 {
		local cond "if female==`z'"
		ci proportions compchoice`c' `cond'
		replace r_lb_`c'=r(lb) `cond'
		replace r_ub_`c'=r(ub) `cond'
	}
}

* Generate stars
foreach c of numlist 1/2 {
	tab female compchoice`c', exact
	local pval_star = round(r(p_exact),.001)
	global stars_`c' = "n.s."
	if `pval_star'<0.10{
		global stars_`c' = "*"
	}
	if `pval_star'<0.05{
		global stars_`c' = "**"
	}
	if `pval_star'<0.01{
		global stars_`c' = "***"
	}
}

* Generate Ns
foreach g in "male" "female" {
	qui count if `g'
	global N_`g'=r(N)
}

* Collapse and reshape data
collapse (mean) compchoice1 compchoice2 r_lb_1 r_ub_1 r_lb_2 r_ub_2, by(treatinst male female)
reshape long compchoice r_lb_ r_ub_, i(female) j(choicenum)

* Setup plot (location of bars and stars)
gen group=.
replace group=1 if !female
replace group=2 if female
replace group=group+3 if choicenum==2

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.1
replace markery1=ly1+0.05
foreach c of numlist 1/2 {
	replace markerlab1="${stars_`c'}" if male & choicenum==`c'
}
bys choicenum: egen markerx1=mean(group)

* Plot
twoway (bar compchoice group if !female, fcolor(gs6) lcolor(gs6)) ///
	(bar compchoice group if female, fcolor(white) lcolor(black)) ///
	(rcap r_lb_ r_ub_ group, lcolor(black)) ///
	(line ly1 group if choicenum==1, lcolor(black)) ///
	(line ly1 group if choicenum==2, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel(1.5 `" "Baseline / Initial Decision" "' 4.5 `" "Revised Decision" "', noticks) ///
	xscale(range(0 6)) ///
	yscale(range(0 1)) ylabel(0(.2)1, labsize(medlarge) angle(horizontal)) ///
	ytitle("Proportion of Advisees Competing", size(medlarge)) ///
	legend(order(1 "Male Advisees ({it:N} = $N_male)" 2 "Female Advisees ({it:N} = $N_female)")) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/worker-main-comp1_2-inst-by_gender.eps", replace

window manage close graph _all

* Fisher's exact test
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
keep if treatinst

tab female compchoice1, exact
tab female compchoice2, exact

********************************************************************************
********************************************************************************

**# Figure 6(b): Advisees' decisions and earnings in the instrumental treatment

// Change in Advisees' Earnings

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
keep if treatinst

* Generate CIs
gen r_lb=.
gen r_ub=.
foreach g of numlist 0/1 {
	local cond "if female==`g'"
	ci means payoffimprove `cond'
	replace r_lb=r(lb) `cond'
	replace r_ub=r(ub) `cond'
}

* Generate stars
ranksum payoffimprove, by(female) exact
local pval_star = round(r(p_exact),.001)
global stars = "n.s."
if `pval_star'<0.10{
	global stars = "*"
}
if `pval_star'<0.05{
	global stars = "**"
}
if `pval_star'<0.01{
	global stars = "***"
}

* Generate Ns
foreach g in "male" "female" {
	qui count if `g'
	global N_`g'=r(N)
}

* Collapse data
collapse (mean) payoffimprove r_lb r_ub, by(female male)

* Setup plot (location of bars and stars)
gen group=.
replace group=1 if female==0
replace group=2.5 if female==1

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.08
replace markery1=ly1+0.02
replace markerlab1="${stars}" if female
egen markerx1=mean(group)

* Plot
twoway (bar payoffimprove group if female==0, fcolor(gs6) lcolor(gs6)) ///
	(bar payoffimprove group if female==1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group, lcolor(black)) ///
	(line ly1 group, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Male Advisees" "({it:N} = $N_male)" "' 		///
	2.5 `" "Female Advisees" "({it:N} = $N_female)" "' 	///
	, noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(-0.2 0.4)) ylabel(-0.2(0.2)0.4, labsize(medlarge) angle(horizontal)) ///
	ytitle("Improvement in Advisees' Payoffs", size(medlarge)) ///
	legend(off) ///
	yline(0, lwidth(medthick) lcolor(maroon)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/worker-main-comp1_2-net_earnings-inst-by_gender.eps", replace

window manage close graph _all

* Wilcoxon tests
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
keep if treatinst

signrank payoffimprove=0 if male
signrank payoffimprove=0 if female
ranksum payoffimprove, by(female)
