********************************************************************************
********************************************************************************
** The Signals We Give: Performance feedback, gender, and competition
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
Analysis: Generates Online Appendix Figures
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
********************************************************************************
**# APPENDIX FIGURES ***********************************************************
********************************************************************************
********************************************************************************

**# Figure B1(a): Proportion of advisors who send feedback that is vaguer than signal (by signal valence and treatment) [Main Experiment]

// Overall

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	local cond "if signalbottom==`x'"
	ci proportions sentvaguefeedback `cond'
	replace r_lb=r(lb) `cond'
	replace r_ub=r(ub) `cond'
}

* Generate stars
tab sentvaguefeedback signalbottom, exact
local pval_star = round(r(p_exact),.001)
global stars_pooled = "n.s."
if `pval_star'<0.10{
    global stars_pooled = "*"
}
if `pval_star'<0.05{
    global stars_pooled = "**"
}
if `pval_star'<0.01{
    global stars_pooled = "***"
}

* Generate Ns
foreach y in "bottom" "top" {
	qui count if signal`y'
	global N_`y'=r(N)
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=signalbottom+1
replace group1=2.5 if signalbottom

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+2
replace markery1=ly1+2
replace markerlab1="${stars_pooled}"
egen markerx1=mean(group)

* Plot
twoway (bar sentvaguefeedback group1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_top)" "' 				///
	2.5 `" "Negative" "({it:N} = $N_bottom)" "' 			///
	1.75 `" " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(0 40)) ylabel(0(10)40, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-pooled.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone
tab sentvaguefeedback signalbottom, exact

********************************************************************************
********************************************************************************

**# Figure B1(b) and B1(c): Proportion of advisors who send feedback that is vaguer than signal (by signal valence and treatment) [Main Experiment]

// Non-Instrumental Feedback, Instrumental Feedback

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		local cond "if signalbottom==`x' & treatinst==`y'"
		ci proportions sentvaguefeedback `cond'
		replace r_lb=r(lb) `cond'
		replace r_ub=r(ub) `cond'
	}
}

* Generate stars
tab sentvaguefeedback signalbottom if treatinst, exact
local pval_star = round(r(p_exact),.001)
global stars_ins = "n.s."
if `pval_star'<0.10{
    global stars_ins = "*"
}
if `pval_star'<0.05{
    global stars_ins = "**"
}
if `pval_star'<0.01{
    global stars_ins = "***"
}

tab sentvaguefeedback signalbottom if !treatinst, exact
local pval_star = round(r(p_exact),.001)
global stars_nonins = "n.s."
if `pval_star'<0.10{
    global stars_nonins = "*"
}
if `pval_star'<0.05{
    global stars_nonins = "**"
}
if `pval_star'<0.01{
    global stars_nonins = "***"
}

* Generate Ns
foreach t of numlist 0/1 {
	foreach y in "bottom" "top" {
		qui count if signal`y' & treatinst==`t'
		global N_`y'_`t'=r(N)
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom treatinst)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=signalbottom+1
replace group1=2.5 if signalbottom

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+2
replace markery1=ly1+2
replace markerlab1="${stars_nonins}" if !treatinst
replace markerlab1="${stars_ins}" if treatinst
egen markerx1=mean(group)

* Plot: (b) Non-Instrumental treatment
twoway (bar sentvaguefeedback group1 if !treatinst, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1 if !treatinst, lcolor(black)) ///
	(line ly1 group if !treatinst, lcolor(black)) ///
	(scatter markery1 markerx1 if !treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_top_0)" "' 				///
	2.5 `" "Negative" "({it:N} = $N_bottom_0)" "' 			///
	1.75 `" " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(0 40)) ylabel(0(10)40, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-non_ins.eps", replace

window manage close graph _all

* Plot: (c) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_top_1)" "' 				///
	2.5 `" "Negative" "({it:N} = $N_bottom_1)" "' 			///
	1.75 `" " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(0 40)) ylabel(0(10)40, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-ins.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone

tab sentvaguefeedback signalbottom if !treatinst, exact
tab sentvaguefeedback signalbottom if treatinst, exact

********************************************************************************
********************************************************************************

**# Figure B2(a): Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, and treatment), with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half) [Main Experiment]

// Overall

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop signalbottom
drop signaltop

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		local cond "if signalbottom_recode==`x' & signalprecise==`y'"
		ci proportions sentvaguefeedback `cond'
		replace r_lb=r(lb) `cond'
		replace r_ub=r(ub) `cond'
	}
}

* Generate stars
tab sentvaguefeedback signalbottom_recode if signalprecise, exact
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
tab sentvaguefeedback signalbottom_recode if signalvague, exact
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
	foreach y in "bottom_recode" "top_recode" {
		qui count if signal`x' & signal`y'
		global N_`x'_`y'=r(N)
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom_recode signalprecise)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if !signalbottom_recode & signalprecise
replace group1=2.5 if signalbottom_recode & signalprecise
replace group1=4.5 if !signalbottom_recode & !signalprecise
replace group1=6 if signalbottom_recode & !signalprecise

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
	1 `" "Positive" "({it:N} = $N_precise_top_recode)" "' 			///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom_recode)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top_recode)" "' 			///
	6 `" "Negative" "({it:N} = $N_vague_bottom_recode)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom_recode-by_signalprecise-pooled.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone
drop signalbottom
drop signaltop

tab sentvaguefeedback signalbottom_recode if signalprecise, exact
tab sentvaguefeedback signalbottom_recode if signalvague, exact

********************************************************************************
********************************************************************************

**# Figure B2(b) and B2(c): Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, and treatment), with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half) [Main Experiment]

// Non-Instrumental Feedback, Instrumental Feedback

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop signalbottom
drop signaltop

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom_recode==`x' & signalprecise==`y' & treatinst==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach x in precise vague {
	tab sentvaguefeedback signalbottom_recode if treatinst & signal`x', exact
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
	tab sentvaguefeedback signalbottom_recode if !treatinst & signal`x', exact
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
		foreach y in "bottom_recode" "top_recode" {
			qui count if signal`x' & signal`y' & treatinst==`t'
			global N_`x'_`y'_`t'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom_recode signalprecise signalvague treatinst)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if !signalbottom_recode & signalprecise
replace group1=2.5 if signalbottom_recode & signalprecise
replace group1=4.5 if !signalbottom_recode & !signalprecise
replace group1=6 if signalbottom_recode & !signalprecise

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
	1 `" "Positive" "({it:N} = $N_precise_top_recode_0)" "' 		///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom_recode_0)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top_recode_0)" "' 		///
	6 `" "Negative" "({it:N} = $N_vague_bottom_recode_0)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom_recode-by_signalprecise-non_ins.eps", replace

window manage close graph _all

* Plot: (c) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise==0, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise==1, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Positive" "({it:N} = $N_precise_top_recode_1)" "'		///
	2.5 `" "Negative" "({it:N} = $N_precise_bottom_recode_1)" "' 	///
	4.5 `" "Positive" "({it:N} = $N_vague_top_recode_1)" "'		///
	6 `" "Negative" "({it:N} = $N_vague_bottom_recode_1)" "' 		///
	1.75 `" " " " " "{bf:Precise}"   "' 					///
	5.25 `" " " " " "{bf:Vague}"   "' 						///
	3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 50)) ylabel(0(10)50, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom_recode-by_signalprecise-ins.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if signalnone
drop signalbottom
drop signaltop

tab sentvaguefeedback signalbottom_recode if !treatinst & signalprecise, exact
tab sentvaguefeedback signalbottom_recode if !treatinst & signalvague, exact
tab sentvaguefeedback signalbottom_recode if treatinst & signalprecise, exact
tab sentvaguefeedback signalbottom_recode if treatinst & signalvague, exact

********************************************************************************
********************************************************************************

**# Figure B3: Proportion of advisors sending feedback that is vaguer than received signal (by signal valence, signal precision, treatment, and advisee's gender), with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7
drop signaltop
drop signalbottom

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach y of numlist 0/1 {
			foreach z of numlist 0/1 {
				local cond "if signalprecise==`w' & signalbottom_recode==`x' & treatinst==`y' & workerfemale==`z'"
				ci proportions sentvaguefeedback `cond'
				replace r_lb=r(lb) `cond'
				replace r_ub=r(ub) `cond'
			}
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top_recode" "bottom_recode" {
		tab sentvaguefeedback workerfemale if treatinst & signal`x' & signal`y', exact
		local pval_star = round(r(p_exact),.001)
		global s_ins_`x'_`y' = "n.s."
		if `pval_star'<0.10{
			global s_ins_`x'_`y' = "*"
		}
		if `pval_star'<0.05{
			global s_ins_`x'_`y' = "**"
		}
		if `pval_star'<0.01{
			global s_ins_`x'_`y' = "***"
		}
	}
}
foreach x in "precise" "vague" {
	foreach y in "top_recode" "bottom_recode" {
		tab sentvaguefeedback workerfemale if !treatinst & signal`x' & signal`y', exact
		local pval_star = round(r(p_exact),.001)
		global s_nonins_`x'_`y' = "n.s."
		if `pval_star'<0.10{
			global s_nonins_`x'_`y' = "*"
		}
		if `pval_star'<0.05{
			global s_nonins_`x'_`y' = "**"
		}
		if `pval_star'<0.01{
			global s_nonins_`x'_`y' = "***"
		}
	}
}

* Generate Ns
foreach t of numlist 0/1 {
	foreach x in "precise" "vague" {
		foreach y in "bottom_recode" "top_recode" {
			foreach g in "female" "male" {
				qui count if signal`x' & signal`y' & worker`g' & treatinst==`t'
				global N_`x'_`y'_`g'_`t'=r(N)
			}
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom_recode signaltop_recode treatinst workerfemale)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if signalprecise & !workerfemale & !signalbottom_recode
replace group1=2 if signalprecise & workerfemale & !signalbottom_recode
replace group1=4 if signalprecise & !workerfemale & signalbottom_recode
replace group1=5 if signalprecise & workerfemale & signalbottom_recode
replace group1=7 if !signalprecise & !workerfemale & !signalbottom_recode
replace group1=8 if !signalprecise & workerfemale & !signalbottom_recode
replace group1=10 if !signalprecise & !workerfemale & signalbottom_recode
replace group1=11 if !signalprecise & workerfemale & signalbottom_recode

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+3
foreach x in "precise" "vague" {
	foreach y in "top_recode" "bottom_recode" {
		replace markerlab1="${s_ins_`x'_`y'}" if treatinst & signal`x' & signal`y'
		replace markerlab1="${s_nonins_`x'_`y'}" if !treatinst & signal`x' & signal`y'
	}
}
bys signalvague signalbottom_recode: egen markerx1=mean(group)

* Plot: (a) Non-Instrumental treatment
twoway (bar sentvaguefeedback group1 if !treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if !treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if !treatinst, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise & signaltop_recode, lcolor(black)) ///
	(line ly1 group if !treatinst & signalprecise & signalbottom_recode, lcolor(black)) ///
	(line ly1 group if !treatinst & signalvague & signaltop_recode, lcolor(black)) ///
	(line ly1 group if !treatinst & signalvague & signalbottom_recode, lcolor(black)) ///
	(scatter markery1 markerx1 if !treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_recode_male_0, $N_precise_top_recode_female_0)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_recode_male_0, $N_precise_bottom_recode_female_0)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_recode_male_0, $N_vague_top_recode_female_0)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_recode_male_0, $N_vague_bottom_recode_female_0)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom_recode-by_signalprecise-by_workergender-non_ins.eps", replace

window manage close graph _all

* Plot: (b) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise & signaltop_recode, lcolor(black)) ///
	(line ly1 group if treatinst & signalprecise & signalbottom_recode, lcolor(black)) ///
	(line ly1 group if treatinst & signalvague & signaltop_recode, lcolor(black)) ///
	(line ly1 group if treatinst & signalvague & signalbottom_recode, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_recode_male_1, $N_precise_top_recode_female_1)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_recode_male_1, $N_precise_bottom_recode_female_1)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_recode_male_1, $N_vague_top_recode_female_1)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_recode_male_1, $N_vague_bottom_recode_female_1)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom_recode-by_signalprecise-by_workergender-ins.eps", replace

window manage close graph _all

* Fisher's exact test by signal category
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7
drop signalbottom
drop signaltop

tab sentvaguefeedback workerfemale if !treatinst & signalvague & signalbottom_recode, exact
tab sentvaguefeedback workerfemale if !treatinst & signalvague & signaltop_recode, exact

tab sentvaguefeedback workerfemale if !treatinst & signalprecise & signalbottom_recode, exact
tab sentvaguefeedback workerfemale if !treatinst & signalprecise & signaltop_recode, exact

tab sentvaguefeedback workerfemale if treatinst & signalvague & signalbottom_recode, exact
tab sentvaguefeedback workerfemale if treatinst & signalvague & signaltop_recode, exact

tab sentvaguefeedback workerfemale if treatinst & signalprecise & signalbottom_recode, exact
tab sentvaguefeedback workerfemale if treatinst & signalprecise & signaltop_recode, exact

********************************************************************************
********************************************************************************

**# Figure B4: Proportion of advisors who send feedback that is vaguer than signal (by signal valence, advisee's gender, and treatment) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop if workergender==-1

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom==`x' & treatinst==`y' & workerfemale==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach y in "top" "bottom" {
	tab sentvaguefeedback workerfemale if treatinst & signal`y', exact
	local pval_star = round(r(p_exact),.001)
	global stars_ins_`y' = "n.s."
	if `pval_star'<0.10{
		global stars_ins_`y' = "*"
	}
	if `pval_star'<0.05{
		global stars_ins_`y' = "**"
	}
	if `pval_star'<0.01{
		global stars_ins_`y' = "***"
	}
}
foreach y in "top" "bottom" {
	tab sentvaguefeedback workerfemale if !treatinst & signal`y', exact
	local pval_star = round(r(p_exact),.001)
	global stars_nonins_`y' = "n.s."
	if `pval_star'<0.10{
		global stars_nonins_`y' = "*"
	}
	if `pval_star'<0.05{
		global stars_nonins_`y' = "**"
	}
	if `pval_star'<0.01{
		global stars_nonins_`y' = "***"
	}
}

* Generate Ns
foreach t of numlist 0/1 {
	foreach y in "bottom" "top" {
		foreach g in "female" "male" {
			qui count if signal`y' & worker`g' & treatinst==`t'
			global N_`y'_`g'_`t'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signaltop treatinst workerfemale)
foreach x of varlist sentvaguefeedback r_lb r_ub {
	replace `x'=`x'*100
}

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if !workerfemale & !signalbottom
replace group1=2 if workerfemale & !signalbottom
replace group1=4 if !workerfemale & signalbottom
replace group1=5 if workerfemale & signalbottom

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+4
replace markery1=ly1+3
foreach y in "top" "bottom" {
	replace markerlab1="${stars_ins_`y'}" if treatinst & signal`y'
	replace markerlab1="${stars_nonins_`y'}" if !treatinst & signal`y'
}
bys signalbottom: egen markerx1=mean(group)

* Plot: (a) Non-Instrumental treatment
twoway (bar sentvaguefeedback group1 if !treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if !treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if !treatinst, lcolor(black)) ///
	(line ly1 group if !treatinst & signaltop, lcolor(black)) ///
	(line ly1 group if !treatinst & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1 if !treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_top_male_0, $N_top_female_0)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_bottom_male_0, $N_bottom_female_0)" "' 	///
	3 `" " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 6)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_workergender-non_ins.eps", replace

window manage close graph _all

* Plot: (b) Instrumental treatment
twoway (bar sentvaguefeedback group1 if treatinst & !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if treatinst & workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1 if treatinst, lcolor(black)) ///
	(line ly1 group if treatinst & signaltop, lcolor(black)) ///
	(line ly1 group if treatinst & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1 if treatinst, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_top_male_1, $N_top_female_1)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_bottom_male_1, $N_bottom_female_1)" "' 	///
	3 `" " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 6)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_workergender-ins.eps", replace

window manage close graph _all

* Fisher's exact test of gender difference by treatment and signal category
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop if workergender==-1

foreach x of numlist 0/1 {
	disp("Signal Bottom = `x'")
	tab sentvaguefeedback workerfemale if !treatinst & signalbottom==`x', exact
}

foreach x of numlist 0/1 {
	disp("Signal Bottom = `x'")
	tab sentvaguefeedback workerfemale if treatinst & signalbottom==`x', exact
}

********************************************************************************
********************************************************************************

**# Figure B6: Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental (by signal valence and signal precision) [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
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
	yscale(range(0 60)) ylabel(0(10)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-sentvaguerfeedback-by_signalbottom-by_signalprecise.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B7: Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental, excluding those who fail comprehension check question (by signal valence and signal precision) [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalcat==7
keep if ctrl_errors_mgr_count_1==0
count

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
	yscale(range(0 60)) ylabel(0(10)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-sentvaguerfeedback-by_signalbottom-by_signalprecise-drop_ctrl_part2.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B8(a): Proportion of advisors sending no or vague feedback, given precise signals of performance (by signal valence and treatment)

// Main Experiment

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if signalvague

* Generate CIs
gen r_lb_full=.
gen r_ub_full=.
gen r_lb_partial=.
gen r_ub_partial=.

foreach i of numlist 0/1 {
	foreach s of numlist 0/1 {
		foreach x in "full" "partial" {
			local cond "if signaltop==`s' & treatinst==`i'"
			ci proportion obscurefeedback`x' `cond'
			replace r_lb_`x'=r(lb) `cond'
			replace r_ub_`x'=r(ub) `cond'
		}
	}
}

* Generate stars
foreach i of numlist 0/1 {
	foreach x in "full" "partial" {
		tab signaltop obscurefeedback`x' if treatinst==`i', exact
		local pval_star = round(r(p_exact),.001)
		global stars_`x'_`i' = "n.s."
		if `pval_star'<0.10{
			global stars_`x'_`i' = "*"
		}
		if `pval_star'<0.05{
			global stars_`x'_`i' = "**"
		}
		if `pval_star'<0.01{
			global stars_`x'_`i' = "***"
		}
	}
}

* Generate Ns
foreach i of numlist 0/1 {
	foreach s in "top" "bottom" {
		qui count if treatinst==`i' & signal`s'
		global N_`s'_`i'=r(N)
	}
}

* Collapse and reshapedata
collapse (mean) obscurefeedbackfull obscurefeedbackpartial r_lb_full r_ub_full r_lb_partial r_ub_partial, by(treatinst signaltop signalbottom)

local t=0
foreach x in "full" "partial" {
	foreach var in "obscurefeedback" "r_lb_" "r_ub_" {
		rename `var'`x' `var'`t'
	}
	local t=`t'+1
}
reshape long obscurefeedback r_lb_ r_ub_, i(treatinst signaltop) j(partial)
gen full=1-partial

* Setup plot (location of bars and stars)
gen group=.
replace group=(1-partial)+4*partial
replace group=group+(1-signaltop)
replace group=group+7 if treatinst
sort group

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.05
replace markery1=ly1+0.02
foreach i of numlist 0/1 {
	foreach x in "full" "partial" {
		replace markerlab1="${stars_`x'_`i'}" if signaltop & `x' & treatinst==`i'
	}
}
bys treatinst partial: egen markerx1=mean(group)

twoway (bar obscurefeedback group if signaltop, color(gs5)) ///
	(bar obscurefeedback group if !signaltop, color(gs10)) ///
	(rcap r_ub_ r_lb_ group, lcolor(black)) ///
	(line ly1 group if treatinst==0 & full, lcolor(black)) ///
	(line ly1 group if treatinst==0 & partial, lcolor(black)) ///
	(line ly1 group if treatinst==1 & full, lcolor(black)) ///
	(line ly1 group if treatinst==1 & partial, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	yscale(range(0 0.4)) ylabel(0(0.1)0.4, labsize(medlarge) angle(horizontal)) ///
	xscale(range(0 13)) ///
	xtitle(" ") ///
	xlabel( ///
	1.5 `" "No Feedback" "' 		///
	4.5 `" "Vague Feedback" "' 		///
	8.5 `" "No Feedback" "' 		///
	11.5 `" "Vague Feedback" "'		///
	3 `" " " " " "{bf:Non-Instrumental}" "[{it:N} = ${N_top_0} (Positive), ${N_bottom_0} (Negative)]" "' ///
	10 `" " " " " "{bf:Instrumental}" "[{it:N} = ${N_top_1} (Positive), ${N_bottom_1} (Negative)]" "' ///
	, noticks) ///
	legend(order(1 "Positive Signal" 2 "Negative Signal") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-partial_full_feedback-by_treatment.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B8(b): Proportion of advisors sending no or vague feedback, given precise signals of performance (by signal valence and treatment)

// Follow-up Experiment

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if signalvague

* Generate CIs
gen r_lb_full=.
gen r_ub_full=.
gen r_lb_partial=.
gen r_ub_partial=.

foreach s of numlist 0/1 {
	foreach x in "full" "partial" {
		local cond "if signaltop==`s'"
		ci proportion obscurefeedback`x' `cond'
		replace r_lb_`x'=r(lb) `cond'
		replace r_ub_`x'=r(ub) `cond'
	}
}

* Generate stars
foreach x in "full" "partial" {
	tab signaltop obscurefeedback`x', exact
	local pval_star = round(r(p_exact),.001)
	global stars_`x' = "n.s."
	if `pval_star'<0.10{
		global stars_`x' = "*"
	}
	if `pval_star'<0.05{
		global stars_`x' = "**"
	}
	if `pval_star'<0.01{
		global stars_`x' = "***"
	}
}

* Generate Ns
foreach s in "top" "bottom" {
	qui count if signal`s'
	global N_`s'=r(N)
}

* Collapse and reshapedata
collapse (mean) obscurefeedbackfull obscurefeedbackpartial r_lb_full r_ub_full r_lb_partial r_ub_partial, by(signaltop signalbottom)

local t=0
foreach x in "full" "partial" {
	foreach var in "obscurefeedback" "r_lb_" "r_ub_" {
		rename `var'`x' `var'`t'
	}
	local t=`t'+1
}
reshape long obscurefeedback r_lb_ r_ub_, i(signaltop) j(partial)
gen full=1-partial

* Setup plot (location of bars and stars)
gen group=.
replace group=(1-partial)+4*partial
replace group=group+(1-signaltop)
sort group

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.05
replace markery1=ly1+0.02
foreach x in "full" "partial" {
	replace markerlab1="${stars_`x'}" if signaltop & `x'
}
bys partial: egen markerx1=mean(group)

twoway (bar obscurefeedback group if signaltop, color(gs5)) ///
	(bar obscurefeedback group if !signaltop, color(gs10)) ///
	(rcap r_ub_ r_lb_ group, lcolor(black)) ///
	(line ly1 group if full, lcolor(black)) ///
	(line ly1 group if partial, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	yscale(range(0 0.4)) ylabel(0(0.1)0.4, labsize(medlarge) angle(horizontal)) ///
	xscale(range(0 6)) ///
	xtitle(" ") ///
	xlabel( ///
	1.5 `" "No Feedback" "' 		///
	4.5 `" "Vague Feedback" "' 		///
	3 `" " " " " "{bf:Non-Instrumental}" "[{it:N} = ${N_top} (Positive), ${N_bottom} (Negative)]" "' ///
	, noticks) ///
	legend(order(1 "Positive Signal" 2 "Negative Signal") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-partial_full_feedback.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B9(a): Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental, both overall and excluding those who fail comprehension check question (by signal valence, signal precision, and advisee's gender) [Follow-up Experiment]

// Overall

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if workergender==-1
drop if signalcat==7
count

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalprecise==`w' & signalbottom==`x' & workerfemale==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		tab sentvaguefeedback workerfemale if signal`x' & signal`y', exact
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
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach g in "female" "male" {
			qui count if signal`x' & signal`y' & worker`g'
			global N_`x'_`y'_`g'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom signaltop workerfemale)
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
		replace markerlab1="${stars_nonins_`x'_`y'}" if signal`x' & signal`y'
	}
}
bys signalvague signalbottom: egen markerx1=mean(group)

* Plot
twoway (bar sentvaguefeedback group1 if !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group if signalprecise & signaltop, lcolor(black)) ///
	(line ly1 group if signalprecise & signalbottom, lcolor(black)) ///
	(line ly1 group if signalvague & signaltop, lcolor(black)) ///
	(line ly1 group if signalvague & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_male, $N_precise_top_female)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_male, $N_precise_bottom_female)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_male, $N_vague_top_female)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_male, $N_vague_bottom_female)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_workergender-non_ins.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B9(b): Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental, both overall and excluding those who fail comprehension check question (by signal valence, signal precision, and advisee's gender) [Follow-up Experiment]

// Not failing treatment comprehension question

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if workergender==-1
drop if signalcat==7
tab ctrl_errors_mgr_count_1
keep if ctrl_errors_mgr_count_1==0
count

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalprecise==`w' & signalbottom==`x' & workerfemale==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		tab sentvaguefeedback workerfemale if signal`x' & signal`y', exact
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
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach g in "female" "male" {
			qui count if signal`x' & signal`y' & worker`g'
			global N_`x'_`y'_`g'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom signaltop workerfemale)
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
		replace markerlab1="${stars_nonins_`x'_`y'}" if signal`x' & signal`y'
	}
}
bys signalvague signalbottom: egen markerx1=mean(group)

* Plot
twoway (bar sentvaguefeedback group1 if !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group if signalprecise & signaltop, lcolor(black)) ///
	(line ly1 group if signalprecise & signalbottom, lcolor(black)) ///
	(line ly1 group if signalvague & signaltop, lcolor(black)) ///
	(line ly1 group if signalvague & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_male, $N_precise_top_female)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_male, $N_precise_bottom_female)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_male, $N_vague_top_female)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_male, $N_vague_bottom_female)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_workergender-non_ins-drop_ctrl_part2.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B10: Proportion of advisors sending feedback that is vaguer than received signal when feedback is non-instrumental, excluding those who fail comprehension check question (by signal valence, signal precision, and advisee's gender) [Main Experiment]

// Not failing treatment comprehension question

macro drop _all
use "Data/cleaned-main-manager", clear
drop if workergender==-1
drop if signalcat==7
drop if treatinst
tab ctrl_errors_mgr_count_1
keep if ctrl_errors_mgr_count_1==0
count

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach w of numlist 0/1 {
	foreach x of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalprecise==`w' & signalbottom==`x' & workerfemale==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach x in "precise" "vague" {
	foreach y in "top" "bottom" {
		tab sentvaguefeedback workerfemale if signal`x' & signal`y', exact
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
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach g in "female" "male" {
			qui count if signal`x' & signal`y' & worker`g'
			global N_`x'_`y'_`g'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalprecise signalvague signalbottom signaltop workerfemale)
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
		replace markerlab1="${stars_nonins_`x'_`y'}" if signal`x' & signal`y'
	}
}
bys signalvague signalbottom: egen markerx1=mean(group)

* Plot
twoway (bar sentvaguefeedback group1 if !workerfemale, fcolor(gs4) lcolor(gs4)) ///
	(bar sentvaguefeedback group1 if workerfemale, fcolor(gs12) lcolor(gs12)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group if signalprecise & signaltop, lcolor(black)) ///
	(line ly1 group if signalprecise & signalbottom, lcolor(black)) ///
	(line ly1 group if signalvague & signaltop, lcolor(black)) ///
	(line ly1 group if signalvague & signalbottom, lcolor(black)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1.5 `" "Positive" "({it:N} = $N_precise_top_male, $N_precise_top_female)" "' 			///
	4.5 `" "Negative" "({it:N} = $N_precise_bottom_male, $N_precise_bottom_female)" "' 	///
	7.5 `" "Positive" "({it:N} = $N_vague_top_male, $N_vague_top_female)" "' 			///
	10.5 `" "Negative" "({it:N} = $N_vague_bottom_male, $N_vague_bottom_female)" "' 		///
	3 `" " " " " "{bf:Precise}"   "' 					///
	9 `" " " " " "{bf:Vague}"   "' 						///
	5.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 12)) ///
	yscale(range(0 60)) ylabel(0(20)60, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
	legend(order(1 "Male advisee" 2 "Female advisee") rows(1) size(small)) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-by_workergender-non_ins-drop_ctrl_part2.eps", replace

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure B11(a): Advisors' beliefs about advisee's tournament choice and advisors' IAT scores [Main Experiment]

// Beliefs about Advisee's Baseline Tournament Choice

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	local cond "if workerfemale==`x'"
	ci proportions beliefworkercomp1 `cond'
	replace r_lb=r(lb) `cond'
	replace r_ub=r(ub) `cond'
}

* Generate stars
tab beliefworkercomp1 workerfemale, exact
local pval_star = round(r(p),.001)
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
	qui count if worker`g'
	global N_`g'=r(N)
}

* Collapse data
collapse (mean) beliefworkercomp1 r_lb r_ub, by(workerfemale)

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if workerfemale==0
replace group1=2.5 if workerfemale==1

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.05
replace markery1=ly1+0.05
replace markerlab1="${stars}"
egen markerx1=mean(group)

twoway (bar beliefworkercomp1 group1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group, lcolor(black) lpattern(solid)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Male Advisees" "({it:N} = $N_male)" "' 			///
	2.5 `" "Female Advisees" "({it:N} = $N_female)" "' 	///
	1.75 `" " " " " " " "Advisee's Gender""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(0 0.7)) ylabel(0(0.1)0.7, labsize(medlarge) angle(horizontal)) ///
	ytitle("Belief that advisee will enter tournament", size(medsmall)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-belief_comp1-by_workergender.eps", replace

window manage close graph _all

* Fisher's exact tests
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

tab beliefworkercomp1 workerfemale, exact
tab beliefworkercomp1 workerfemale if treatinst==0, exact
tab beliefworkercomp1 workerfemale if treatinst==1, exact

********************************************************************************
********************************************************************************

**# Figure B11(b): Advisors' beliefs about advisee's tournament choice and advisors' IAT scores [Main Experiment]

// IAT Scores

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if gender==-1

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	local cond "if female==`x'"
	ci means IAT_score `cond'
	replace r_lb=r(lb) `cond'
	replace r_ub=r(ub) `cond'
}

* Generate stars
ranksum IAT_score, by(female)
local pval_star = round(r(p),.001)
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
collapse (mean) IAT_score r_lb r_ub, by(female)

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if female==0
replace group1=2.5 if female==1

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
replace ly1=r(max)+0.05
replace markery1=ly1+0.05
replace markerlab1="${stars}"
egen markerx1=mean(group)

twoway (bar IAT_score group1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group, lcolor(black) lpattern(solid)) ///
	(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `" "Male Advisors" "({it:N} = $N_male)" "' 			///
	2.5 `" "Female Advisors" "({it:N} = $N_female)" "' 	///
	1.75 `" " " " " " " "Advisor's Gender""' 	///
	, labsize(medlarge) noticks) ///
	xscale(range(0 3.5)) ///
	yscale(range(0 0.4)) ylabel(0(0.1)0.4, labsize(medlarge) angle(horizontal)) ///
	ytitle("Advisor's IAT Score", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-iat-by_managergender.eps", replace

window manage close graph _all

* Fisher's exact tests
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if gender==-1

ranksum IAT_score, by(female)

********************************************************************************
********************************************************************************

**# Figure B12: Gender differences in envy motives [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if workergender==-1
drop if gender==-1

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach manager_f of numlist 0/1 {
	foreach worker_f of numlist 0/1 {
		local cond "if workerfemale==`worker_f' & female==`manager_f'"
		ci proportion fbk_comparison `cond'
		replace r_lb=r(lb) `cond'
		replace r_ub=r(ub) `cond'
	}
}

* Generate stars
foreach manager_f of numlist 0/1 {
	tab fbk_comparison workerfemale if female==`manager_f', exact
	local pval_star = round(r(p_exact),.001)
	global stars_`manager_f' = "n.s."
	if `pval_star'<0.10{
		global stars_`manager_f' = "*"
	}
	if `pval_star'<0.05{
		global stars_`manager_f' = "**"
	}
	if `pval_star'<0.01{
		global stars_`manager_f' = "***"
	}
}

* Generate Ns
foreach manager_f in "male" "female" {
	foreach worker_f in "male" "female" {
		qui count if worker`worker_f' & `manager_f'
		global N_`worker_f'_`manager_f' = r(N)
	}
}

* Collapse data
collapse (mean) fbk_comparison r_lb r_ub, by(workerfemale female)

* Setup plot (location of bars and stars)
gen group1=.
replace group1=1 if female==0 & workerfemale==0
replace group1=2.5 if female==0 & workerfemale==1
replace group1=4.5 if female==1 & workerfemale==0
replace group1=6 if female==1 & workerfemale==1

gen ly1=.
gen markery1=.
gen markerlab1=""
qui sum r_ub
foreach manager_f of numlist 0/1 {
	replace ly1=r(max)+0.02 if female==`manager_f'
	replace markery1=ly1+0.02 if female==`manager_f'
	replace markerlab1="${stars_`manager_f'}"
}
bys female: egen markerx1=mean(group)

* Plot
twoway (bar fbk_comparison group1, fcolor(gs6) lcolor(gs6)) ///
	(rcap r_lb r_ub group1, lcolor(black)) ///
	(line ly1 group if female==0, lcolor(black)) ///
	(line ly1 group if female==1, lcolor(black)) ///
	(scatter markery1 markerx1 if workerfemale==0, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
	, ///
	xtitle(" ") xlabel( ///
	1 `""Male Advisee" "({it:N} = $N_male_male)""' ///
	2.5 `""Female Advisee" "({it:N} = $N_female_male)""' ///
	4.5 `""Male Advisee" "({it:N} = $N_male_female)""' ///
	6 `""Female Advisee" "({it:N} = $N_female_female)""' ///
	1.75 `" " " " " " " "{bf:Male Advisor}"   "' ///
	5.25 `" " " " " " " "{bf:Female Advisor}"   "' ///
	, labsize(medsmall) noticks) ///
	xscale(range(0 7)) ///
	yscale(range(0 0.4)) ylabel(0(0.1)0.4, labsize(medlarge) angle(horizontal)) ///
	ytitle("% Advisors Indicating Envy Motive", size(medlarge)) ///
	legend(off) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-follow_up-envy-by_workergender-by_managergender.eps", replace

window manage close graph _all

* Fisher's exact tests
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if workergender==-1
drop if gender==-1

tab fbk_comparison female if workermale, exact
tab fbk_comparison female if workerfemale, exact

tab fbk_comparison workerfemale if male, exact
tab fbk_comparison workerfemale if female, exact

********************************************************************************
********************************************************************************

**# Figure B13: Advisors' beliefs about feedback decisions of other advisors [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone

* Plot: (a) Advisors observe a negative signal of "Rank 4"
twoway (hist belieffemalehideneg if !treatinst, percent start(-1.5) width(1) gap(20) fcolor(gs8) lcolor(none)) ///
	(hist belieffemalehideneg if treatinst, percent start(-1.5) width(1) gap(20) fcolor(none) lcolor(gs0)) ///
	, ///
	xtitle("") ///
	xlabel(-1 `""More likely to " "obscure from men""' 0 "No difference" 1 `""More likely to" "obscure from women""', noticks) ///
	xscale(range(-2 2)) ///
	yscale(range(0 70)) ylabel(0(20)70, labsize(medlarge) angle(horizontal)) ///
	ytitle("% advisors", size(medlarge)) ///
	legend(order(1 "Non-Instrumental Feedback" 2 "Instrumental Feedback")) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-belief_hide_neg_gender-by_treatinst.eps", replace

window manage close graph _all

* Plot: (b) Advisors observe a negative signal of "Rank 1"
twoway (hist belieffemalehidepos if !treatinst, percent start(-1.5) width(1) gap(20) fcolor(gs8) lcolor(none)) ///
	(hist belieffemalehidepos if treatinst, percent start(-1.5) width(1) gap(20) fcolor(none) lcolor(gs0)) ///
	, ///
	xtitle("") ///
	xlabel(-1 `""More likely to " "obscure from men""' 0 "No difference" 1 `""More likely to" "obscure from women""', noticks) ///
	xscale(range(-2 2)) ///
	yscale(range(0 70)) ylabel(0(20)70, labsize(medlarge) angle(horizontal)) ///
	ytitle("% advisors", size(medlarge)) ///
	legend(order(1 "Non-Instrumental Feedback" 2 "Instrumental Feedback")) ///
	graphregion(color(white)) bgcolor(white)
graph export "Figures/manager-main-belief_hide_pos_gender-by_treatinst.eps", replace

window manage close graph _all

* z-tests and KS tests
macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone

tab belieffemalehideneg, gen(belieffemalehideneg_)
tab belieffemalehidepos, gen(belieffemalehidepos_)

prtest belieffemalehideneg_1=belieffemalehideneg_3
prtest belieffemalehidepos_1=belieffemalehidepos_3

ksmirnov belieffemalehideneg, by(treatinst)
ksmirnov belieffemalehidepos, by(treatinst)

********************************************************************************
********************************************************************************

**# Figure B14: Proportion of advisees choosing to enter tournament, with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half)

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
drop managerfeedbackgood
drop managerfeedbackbad

replace managerfeedbacknone=1 if !treatinst
replace managerfeedbackgoodalt=0 if !treatinst
replace managerfeedbackbadalt=0 if !treatinst

* Generate CIs
gen r_lb_1=.
gen r_ub_1=.
gen r_lb_2=.
gen r_ub_2=.

* Generate CIs for Instrumental Feedback
foreach x of numlist 0/1 {
	foreach z of numlist 0/1 {
		foreach c of numlist 1/2 {
			local cond "if treatinst & managerfeedbackgoodalt==`x' & managerfeedbacknone==0 & female==`z'"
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
		signrank compchoice1=compchoice2 if `g' & treatinst & managerfeedback`s'alt, exact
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
		qui count if treatinst & managerfeedback`s'alt & `g'
		global N_`s'_`g'=r(N)
	}
}

* Collapse and reshape data
collapse (mean) compchoice1 compchoice2 r_lb_1 r_ub_1 r_lb_2 r_ub_2, by(treatinst managerfeedbackgoodalt managerfeedbackbadalt managerfeedbacknone male female)

gen tempid=_n
reshape long compchoice r_lb_ r_ub_, i(tempid) j(choicenum)

* Setup plot (location of bars and stars)
// choice1
gen group=.
replace group=1 if !treatinst
replace group=6 if treatinst & managerfeedbacknone
replace group=10 if treatinst & managerfeedbackgoodalt
replace group=14 if treatinst & managerfeedbackbadalt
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
		replace markerlab1="${stars_`s'_`g'}" if choicenum==1 & treatinst & managerfeedback`s'alt & `g'
	}
}
bys treatinst managerfeedbacknone managerfeedbackgoodalt managerfeedbackbadalt: egen markerx1=mean(group)

* Plot
foreach g in "male" "female" {
	twoway (bar compchoice group if choicenum==1, fcolor(gs6) lcolor(gs6)) ///
		(bar compchoice group if choicenum==2, fcolor(white) lcolor(black)) ///
		(rcap r_lb_ r_ub_ group, lcolor(black)) ///
		(line ly1 group if !treatinst, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbacknone, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbackgoodalt, lcolor(black)) ///
		(line ly1 group if treatinst & managerfeedbackbadalt, lcolor(black)) ///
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
	graph export "Figures/worker-main-comp1_2-by_signalvalence_recode-`g'.eps", replace
}

window manage close graph _all

* Signed-rank tests

use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited
drop managerfeedbackgood
drop managerfeedbackbad

// Instrumental feedback
signrank compchoice1=compchoice2 if female & treatinst & managerfeedbackbadalt, exact
signrank compchoice1=compchoice2 if male & treatinst & managerfeedbackbadalt, exact
ranksum compchoicechange if treatinst & managerfeedbackbadalt, by(female)

signrank compchoice1=compchoice2 if female & treatinst & managerfeedbackgoodalt, exact
signrank compchoice1=compchoice2 if male & treatinst & managerfeedbackgoodalt, exact
ranksum compchoicechange if treatinst & managerfeedbackgoodalt, by(female)

********************************************************************************
********************************************************************************

**# Figure C1(a): Proportion of high- and low-performing advisors sending feedback that is vaguer than received signal (by treatment, signal valence, and signal precision) [Main Experiment]

// Overall

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom==`x' & signalprecise==`y' & iq_score_high==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach z of numlist 0/1 {
	tab sentvaguefeedback signalbottom if signalprecise & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_precise_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_precise_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_precise_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_precise_`z' = "***"
	}
	tab sentvaguefeedback signalbottom if signalvague & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_vague_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_vague_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_vague_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_vague_`z' = "***"
	}
}

* Generate Ns
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach z of numlist 0/1 {
			qui count if signal`x' & signal`y' & iq_score_high==`z'
			global N_`x'_`y'_`z'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signalprecise iq_score_high)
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
foreach z of numlist 0/1 {
	replace ly1=r(max)+2 if iq_score_high==`z'
	replace markery1=ly1+2 if iq_score_high==`z'
	replace markerlab1="${stars_vague_`z'}" if !signalprecise & iq_score_high==`z'
	replace markerlab1="${stars_precise_`z'}" if signalprecise & iq_score_high==`z'
}
bys signalprecise: egen markerx1=mean(group)

* Plot
foreach z of numlist 0/1 {
	twoway (bar sentvaguefeedback group1, fcolor(gs6) lcolor(gs6)) ///
		(rcap r_lb r_ub group1, lcolor(black)) ///
		(line ly1 group if signalprecise==0, lcolor(black)) ///
		(line ly1 group if signalprecise==1, lcolor(black)) ///
		(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
		if iq_score_high==`z' ///
		, ///
		xtitle(" ") xlabel( ///
		1 `" "Positive" "({it:N} = ${N_precise_top_`z'})" "' 			///
		2.5 `" "Negative" "({it:N} = ${N_precise_bottom_`z'})" "' 	///
		4.5 `" "Positive" "({it:N} = ${N_vague_top_`z'})" "' 			///
		6 `" "Negative" "({it:N} = ${N_vague_bottom_`z'})" "' 		///
		1.75 `" " " " " "{bf:Precise}"   "' 					///
		5.25 `" " " " " "{bf:Vague}"   "' 						///
		3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
		, labsize(medlarge) noticks) ///
		xscale(range(0 7)) ///
		yscale(range(0 55)) ylabel(0(10)55, labsize(medlarge) angle(horizontal)) ///
		ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
		legend(off) ///
		graphregion(color(white)) bgcolor(white)
	graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-pooled-iq_score_high-`z'.eps", replace
}

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure C1(b) and C1(c): Proportion of high- and low-performing advisors sending feedback that is vaguer than received signal (by treatment, signal valence, and signal precision) [Main Experiment]

// Non-Instrumental Feedback

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
keep if !treatinst

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom==`x' & signalprecise==`y' & iq_score_high==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach z of numlist 0/1 {
	tab sentvaguefeedback signalbottom if signalprecise & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_precise_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_precise_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_precise_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_precise_`z' = "***"
	}
	tab sentvaguefeedback signalbottom if signalvague & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_vague_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_vague_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_vague_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_vague_`z' = "***"
	}
}

* Generate Ns
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach z of numlist 0/1 {
			qui count if signal`x' & signal`y' & iq_score_high==`z'
			global N_`x'_`y'_`z'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signalprecise iq_score_high)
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
foreach z of numlist 0/1 {
	replace ly1=r(max)+2 if iq_score_high==`z'
	replace markery1=ly1+2 if iq_score_high==`z'
	replace markerlab1="${stars_vague_`z'}" if !signalprecise & iq_score_high==`z'
	replace markerlab1="${stars_precise_`z'}" if signalprecise & iq_score_high==`z'
}
bys signalprecise: egen markerx1=mean(group)

* Plot
foreach z of numlist 0/1 {
	twoway (bar sentvaguefeedback group1, fcolor(gs6) lcolor(gs6)) ///
		(rcap r_lb r_ub group1, lcolor(black)) ///
		(line ly1 group if signalprecise==0, lcolor(black)) ///
		(line ly1 group if signalprecise==1, lcolor(black)) ///
		(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
		if iq_score_high==`z' ///
		, ///
		xtitle(" ") xlabel( ///
		1 `" "Positive" "({it:N} = ${N_precise_top_`z'})" "' 			///
		2.5 `" "Negative" "({it:N} = ${N_precise_bottom_`z'})" "' 	///
		4.5 `" "Positive" "({it:N} = ${N_vague_top_`z'})" "' 			///
		6 `" "Negative" "({it:N} = ${N_vague_bottom_`z'})" "' 		///
		1.75 `" " " " " "{bf:Precise}"   "' 					///
		5.25 `" " " " " "{bf:Vague}"   "' 						///
		3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
		, labsize(medlarge) noticks) ///
		xscale(range(0 7)) ///
		yscale(range(0 55)) ylabel(0(10)55, labsize(medlarge) angle(horizontal)) ///
		ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
		legend(off) ///
		graphregion(color(white)) bgcolor(white)
	graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-non_ins-iq_score_high-`z'.eps", replace
}

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure C1(d) and C1(e): Proportion of high- and low-performing advisors sending feedback that is vaguer than received signal (by treatment, signal valence, and signal precision) [Main Experiment]

// Instrumental Feedback

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
keep if treatinst

* Generate CIs
gen r_lb=.
gen r_ub=.

foreach x of numlist 0/1 {
	foreach y of numlist 0/1 {
		foreach z of numlist 0/1 {
			local cond "if signalbottom==`x' & signalprecise==`y' & iq_score_high==`z'"
			ci proportions sentvaguefeedback `cond'
			replace r_lb=r(lb) `cond'
			replace r_ub=r(ub) `cond'
		}
	}
}

* Generate stars
foreach z of numlist 0/1 {
	tab sentvaguefeedback signalbottom if signalprecise & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_precise_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_precise_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_precise_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_precise_`z' = "***"
	}
	tab sentvaguefeedback signalbottom if signalvague & iq_score_high==`z', exact
	local pval_star = round(r(p_exact),.001)
	global stars_vague_`z' = "n.s."
	if `pval_star'<0.10{
		global stars_vague_`z' = "*"
	}
	if `pval_star'<0.05{
		global stars_vague_`z' = "**"
	}
	if `pval_star'<0.01{
		global stars_vague_`z' = "***"
	}
}

* Generate Ns
foreach x in "precise" "vague" {
	foreach y in "bottom" "top" {
		foreach z of numlist 0/1 {
			qui count if signal`x' & signal`y' & iq_score_high==`z'
			global N_`x'_`y'_`z'=r(N)
		}
	}
}

* Collapse data
collapse (mean) sentvaguefeedback r_lb r_ub, by(signalbottom signalprecise iq_score_high)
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
foreach z of numlist 0/1 {
	replace ly1=r(max)+2 if iq_score_high==`z'
	replace markery1=ly1+2 if iq_score_high==`z'
	replace markerlab1="${stars_vague_`z'}" if !signalprecise & iq_score_high==`z'
	replace markerlab1="${stars_precise_`z'}" if signalprecise & iq_score_high==`z'
}
bys signalprecise: egen markerx1=mean(group)

* Plot
foreach z of numlist 0/1 {
	twoway (bar sentvaguefeedback group1, fcolor(gs6) lcolor(gs6)) ///
		(rcap r_lb r_ub group1, lcolor(black)) ///
		(line ly1 group if signalprecise==0, lcolor(black)) ///
		(line ly1 group if signalprecise==1, lcolor(black)) ///
		(scatter markery1 markerx1, mcolor(none) mlab(markerlab1) mlabcolor(black) mlabposition(0) mlabsize(medlarge)) ///
		if iq_score_high==`z' ///
		, ///
		xtitle(" ") xlabel( ///
		1 `" "Positive" "({it:N} = ${N_precise_top_`z'})" "' 			///
		2.5 `" "Negative" "({it:N} = ${N_precise_bottom_`z'})" "' 	///
		4.5 `" "Positive" "({it:N} = ${N_vague_top_`z'})" "' 			///
		6 `" "Negative" "({it:N} = ${N_vague_bottom_`z'})" "' 		///
		1.75 `" " " " " "{bf:Precise}"   "' 					///
		5.25 `" " " " " "{bf:Vague}"   "' 						///
		3.5 `" " " " " " " " " "Signal Received by Advisor""' 	///
		, labsize(medlarge) noticks) ///
		xscale(range(0 7)) ///
		yscale(range(0 55)) ylabel(0(10)55, labsize(medlarge) angle(horizontal)) ///
		ytitle("% Advisors Obscuring Feedback", size(medlarge)) ///
		legend(off) ///
		graphregion(color(white)) bgcolor(white)
	graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-ins-iq_score_high-`z'.eps", replace
}

window manage close graph _all

********************************************************************************
********************************************************************************

**# Figure C2: Proportion of advisors sending feedback that is vaguer than received signal, excluding those who fail comprehension check question (by signal valence and signal precision) [Main Experiment]

// Not failing treatment comprehension question

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
tab ctrl_errors_mgr_count_1
keep if ctrl_errors_mgr_count_1==0
count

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
graph export "Figures/manager-main-sentvaguerfeedback-by_signalbottom-by_signalprecise-drop_ctrl_part2.eps", replace

window manage close graph _all
