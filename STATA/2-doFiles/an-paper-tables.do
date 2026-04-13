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
********************************************************************************
**# MAIN TABLES ****************************************************************
********************************************************************************
********************************************************************************

**# Table 1: OLS regression results of advisors' feedback decisions (overall and by treatment) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 1.workerfemale 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.signalbottom ///
	1.signalprecise ///
	1.signalbottom#1.signalprecise ///
	1.treatinst ///
	1.signalbottom#1.treatinst ///
	1.signalprecise#1.treatinst ///
	1.signalbottom#1.signalprecise#1.treatinst ///
	_cons

global var_labels ///
	1.signalbottom "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.treatinst "Instrumental feedback" ///
	1.signalbottom#1.treatinst "Negative signal $\times$ Instrumental" ///
	1.signalprecise#1.treatinst "Precise signal $\times$ Instrumental" ///
	1.signalbottom#1.signalprecise#1.treatinst "\multirow{2}{*}{\shortstack[l]{Negative signal $\times$ Precise signal\\ \quad $\times$ Instrumental feedback}}" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Lincom program
capture program drop add_negprec
program define add_negprec
    lincom 1.signalbottom + 1.signalbottom#1.signalprecise
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  negprec_est "`est'`stars'", replace
    estadd scalar negprec_se = r(se), replace
end

* Pooled level regression
reg sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

reg sentvaguefeedback i.signalbottom##i.signalprecise##i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment
reg sentvaguefeedback i.signalbottom##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
reg sentvaguefeedback i.signalbottom##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
	global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-main-regression-sentvaguerfeedback-pooled_treatment-by_signalbottom-by_signalprecise-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		negprec_est negprec_se ///
		controls N r2 ///
		, ///
		fmt( ///
			%s %9.3f ///
			%s %9.0fc %9.3f ///
			) ///
		layout( ///
			@ (@) ///
			@ {@} @ ///
			) ///
		labels( ///
			"Negative signal" "\quad + Negative signal $\times$ Precise signal" ///
			"\hline Controls" "Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
        " & \multicolumn{3}{c}{Overall} & \multicolumn{2}{c}{Non-Instrumental} & \multicolumn{2}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot("") ///
	tex replace

********************************************************************************
********************************************************************************

**# Table 2: OLS regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.workerfemale ///
	1.signalbottom ///
	1.signalprecise ///
	1.workerfemale#1.signalbottom ///
	1.workerfemale#1.signalprecise ///
	1.signalbottom#1.signalprecise ///
	1.workerfemale#1.signalbottom#1.signalprecise ///
	_cons

global var_labels ///
	1.workerfemale "Female advisee" ///
	1.signalbottom "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.workerfemale#1.signalbottom "Female advisee $\times$ Negative signal" ///
	1.workerfemale#1.signalprecise "Female advisee $\times$ Precise signal" ///
	1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.workerfemale#1.signalbottom#1.signalprecise "\multirow{2}{*}{\shortstack[l]{Female advisee \\ \quad $\times$ Negative signal $\times$ Precise signal}}" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Lincom programs
capture program drop add_posvague
program define add_posvague
    lincom 1.workerfemale
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  posvague_est "`est'`stars'", replace
    estadd scalar posvague_se = r(se), replace
end

capture program drop add_negvague
program define add_negvague
    lincom 1.workerfemale + 1.workerfemale#1.signalbottom
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  negvague_est "`est'`stars'", replace
    estadd scalar negvague_se = r(se), replace
end

capture program drop add_posprec
program define add_posprec
    lincom 1.workerfemale + 1.workerfemale#1.signalprecise
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  posprec_est "`est'`stars'", replace
    estadd scalar posprec_se = r(se), replace
end

capture program drop add_negprec
program define add_negprec
    lincom 1.workerfemale + 1.workerfemale#1.signalbottom + 1.workerfemale#1.signalprecise + 1.workerfemale#1.signalbottom#1.signalprecise
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  negprec_est "`est'`stars'", replace
    estadd scalar negprec_se = r(se), replace
end

* Non-Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
	global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		posvague_est posvague_se ///
		negvague_est negvague_se ///
		posprec_est posprec_se ///
		negprec_est negprec_se ///
		controls N r2, ///
		fmt( ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.0fc %9.3f ///
			) ///
		layout( ///
			@ (@) ///
			@ (@) ///
			@ (@) ///
			@ (@) ///
			@ {@} @ ///
			) ///
		labels( ///
			"Positive Vague" " " ///
			"Negative Vague" " " ///
			"Positive Precise" " " ///
			"Negative Precise" " " ///
			"\hline Controls" "Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline" ///
        " & \multicolumn{2}{c}{Non-Instrumental} & \multicolumn{2}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		" & \\" ///
		"\multicolumn{5}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table 3: OLS regression results of advisees' tournament entry decisions

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited

* Define good/bad/no/non-instrumental feedback
gen feedbackgood= (managerfeedbackcat==1 | managerfeedbackcat==2 | managerfeedbackcat==5) & treatinst
gen feedbackbad= (managerfeedbackcat==3 | managerfeedbackcat==4 | managerfeedbackcat==6) & treatinst
gen feedbacknone = managerfeedbackcat==7 & treatinst
gen feedbacknoninst = !treatinst

* Define controls
global controls_wkr_owndemo "age i.educ_coarse"
global controls_wkr_beliefs "posterior_exp_rank"
global controls_wkr_perf "iq_score"

* Formatting of variables in output table
global var_drop "age 2.educ_coarse 3.educ_coarse 4.educ_coarse posterior_exp_rank iq_score"

global var_order ///
	1.feedbackgood ///
	1.feedbackbad ///
	1.feedbacknone ///
	1.female ///
	1.female#1.feedbackgood ///
	1.female#1.feedbackbad ///
	1.female#1.feedbacknone ///
	_cons

global var_labels ///
	1.feedbackgood "Positive instrumental feedback" ///
	1.feedbackbad "Negative instrumental feedback" ///
	1.feedbacknone "No instrumental feedback" ///
	1.female "Female advisee" ///
	1.female#1.feedbackgood "Female advisee $\times$ Positive instrumental feedback" ///
	1.female#1.feedbackbad "Female advisee $\times$ Negative instrumental feedback" ///
	1.female#1.feedbacknone "Female advisee $\times$ No instrumental feedback" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

reg compchoicechange i.feedbackgood i.feedbackbad i.feedbacknone i.female, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"

reg compchoicechange i.female##i.feedbackgood i.female##i.feedbackbad i.female##i.feedbacknone i.female, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"

reg compchoicechange i.female##i.feedbackgood i.female##i.feedbackbad i.female##i.feedbacknone i.female $controls_wkr_owndemo $controls_wkr_beliefs $controls_wkr_perf, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
	global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/worker-main-regression-compchoicechange-by_feedbackvalence-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		controls N r2, ///
		fmt( ///
			%s %9.0fc %9.3f ///
			) ///
		layout( ///
			@ {@} @ ///
		) ///
		labels( ///
			"\hline Controls" "Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisee revises decision toward tournament entry} \\" ///
		) ///
	prefoot("") ///
	tex replace
