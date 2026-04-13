********************************************************************************
********************************************************************************
** The Signals We Give: Performance feedback, gender, and competition
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
Analysis: Generates Online Appendix Tables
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
**# APPENDIX TABLES ************************************************************
********************************************************************************
********************************************************************************

**# Table B1: Number of advisors assigned to each treatment

macro drop _all

* Main Experiment
use "Data/cleaned-main-manager", clear
drop if signalnone

* Define the 4 signal cells
local cond_PP "signalprecise & signaltop"      // Precise, Positive
local cond_PN "signalprecise & signalbottom"   // Precise, Negative
local cond_VP "signalvague   & signaltop"      // Vague, Positive
local cond_VN "signalvague   & signalbottom"   // Vague, Negative

* Get counts for a given condition and treatment
foreach T of numlist 0 1 {
    foreach R in PP PN VP VN {
		local cnd "cond_`R'"
        quietly count if treatinst==`T' & workermale & ``cnd''
        local m_`T'_`R'_m = r(N)
        quietly count if treatinst==`T' & workerfemale & ``cnd''
        local m_`T'_`R'_f = r(N)
        quietly count if treatinst==`T' & workernonbinary & ``cnd''
        local m_`T'_`R'_nb = r(N)
        quietly count if treatinst==`T' & ``cnd''
        local m_`T'_`R'_tot = r(N)
    }

    * Treatment totals (all signals)
    quietly count if treatinst==`T' & workermale
    local m_`T'_Tot_m = r(N)
    quietly count if treatinst==`T' & workerfemale
    local m_`T'_Tot_f = r(N)
    quietly count if treatinst==`T' & workernonbinary
    local m_`T'_Tot_nb = r(N)
    quietly count if treatinst==`T'
    local m_`T'_Tot_tot = r(N)
}

* Follow-up Experiment
use "Data/cleaned-follow_up-manager", clear
drop if signalnone

foreach R in PP PN VP VN {
	local cnd "cond_`R'"
    quietly count if workermale & ``cnd''
    local fu_`R'_m = r(N)
    quietly count if workerfemale & ``cnd''
    local fu_`R'_f = r(N)
    quietly count if workernonbinary & ``cnd''
    local fu_`R'_nb = r(N)
    quietly count if ``cnd''
    local fu_`R'_tot = r(N)
}

quietly count if workermale
local fu_Tot_m = r(N)
quietly count if workerfemale
local fu_Tot_f = r(N)
quietly count if workernonbinary
local fu_Tot_nb = r(N)
quietly count
local fu_Tot_tot = r(N)

* Output table
tempname fh
file open `fh' using "Tables/experiment_numobs.tex", write replace

file write `fh' ///
"\begin{tabular}{l|*{4}{c}|*{4}{c}|*{4}{c}}" _n ///
"\hline\hline" _n ///
"\multirow{3}{*}{Signal Received} & \multicolumn{8}{c|}{Main Experiment} & \multicolumn{4}{c}{\multirow{2}{*}{Follow-up Experiment}} \\" _n ///
" \cline{2-9}" _n ///
" & \multicolumn{4}{c|}{Non-Instrumental} & \multicolumn{4}{c|}{Instrumental} &  \\" _n ///
" \cline{2-5}\cline{6-9}\cline{10-13}" _n ///
" & \multicolumn{1}{c}{Male} & \multicolumn{1}{c}{Female} & \multicolumn{1}{c}{NB} & \multicolumn{1}{c|}{Total} & \multicolumn{1}{c}{Male} & \multicolumn{1}{c}{Female} & \multicolumn{1}{c}{NB} & \multicolumn{1}{c|}{Total} & \multicolumn{1}{c}{Male} & \multicolumn{1}{c}{Female} & \multicolumn{1}{c}{NB} & \multicolumn{1}{c}{Total} \\" _n ///
"\hline" _n

* Row 1: Precise, Positive
file write `fh' ///
"\textbf{Precise, Positive} & `m_0_PP_m' & `m_0_PP_f' & `m_0_PP_nb' & `m_0_PP_tot' & `m_1_PP_m' & `m_1_PP_f' & `m_1_PP_nb' & `m_1_PP_tot' & `fu_PP_m' & `fu_PP_f' & `fu_PP_nb' & `fu_PP_tot' \\" _n ///
"(Rank 1 / Rank 2) & & & & & & & & & & & & \\" _n

* Row 2: Precise, Negative
file write `fh' ///
"\textbf{Precise, Negative} & `m_0_PN_m' & `m_0_PN_f' & `m_0_PN_nb' & `m_0_PN_tot' & `m_1_PN_m' & `m_1_PN_f' & `m_1_PN_nb' & `m_1_PN_tot' & `fu_PN_m' & `fu_PN_f' & `fu_PN_nb' & `fu_PN_tot' \\" _n ///
"(Rank 3 / Rank 4) & & & & & & & & & & & & \\" _n

* Row 3: Vague, Positive
file write `fh' ///
"\textbf{Vague, Positive} & `m_0_VP_m' & `m_0_VP_f' & `m_0_VP_nb' & `m_0_VP_tot' & `m_1_VP_m' & `m_1_VP_f' & `m_1_VP_nb' & `m_1_VP_tot' & `fu_VP_m' & `fu_VP_f' & `fu_VP_nb' & `fu_VP_tot' \\" _n ///
"(Top Half) & & & & & & & & & & & & \\" _n

* Row 4: Vague, Negative
file write `fh' ///
"\textbf{Vague, Negative} & `m_0_VN_m' & `m_0_VN_f' & `m_0_VN_nb' & `m_0_VN_tot' & `m_1_VN_m' & `m_1_VN_f' & `m_1_VN_nb' & `m_1_VN_tot' & `fu_VN_m' & `fu_VN_f' & `fu_VN_nb' & `fu_VN_tot' \\" _n ///
"(Bottom Half) & & & & & & & & & & & & \\" _n

* Totals
file write `fh' ///
	"\hline" _n ///
	"Total & " ///
    %9.0fc (`m_0_Tot_m') " & " %9.0fc (`m_0_Tot_f') " & " %9.0fc (`m_0_Tot_nb') " & " %9.0fc (`m_0_Tot_tot') " & " ///
    %9.0fc (`m_1_Tot_m') " & " %9.0fc (`m_1_Tot_f') " & " %9.0fc (`m_1_Tot_nb') " & " %9.0fc (`m_1_Tot_tot') " & " ///
    %9.0fc (`fu_Tot_m')  " & " %9.0fc (`fu_Tot_f')  " & " %9.0fc (`fu_Tot_nb')  " & " %9.0fc (`fu_Tot_tot')  " \\" _n ///
"\hline\hline" _n ///
"\end{tabular}"

file close `fh'

********************************************************************************
********************************************************************************

**# Table B2: OLS regression results for attrition by advisees [Main Experiment]

macro drop _all

use "Data/cleaned-main-worker", clear

* Formatting of variables in output table
global var_drop ""

global var_order ///
	iq_attempt ///
	iq_score ///
	prior_exp_rank ///
	1.male ///
	1.male#c.iq_score ///
	1.nonbinary ///
	age ///
	1.ethnicity_black ///
	1.ethnicity_hispanic ///
	2.educ_coarse ///
	3.educ_coarse ///
	4.educ_coarse ///
	2.income ///
	3.income ///
	4.income ///
	5.income ///
	6.income ///
	0.social_liberal ///
	1.social_liberal ///
	3.social_liberal ///
	4.social_liberal ///
	1.party_political ///
	2.party_political ///
	_cons

global var_labels ///
	iq_attempt "Raven's matrices task attempts" ///
	iq_score "Raven's matrices task score" ///
	prior_exp_rank "Prior belief about own expected rank" ///
	1.male "Male" ///
	1.male#c.iq_score "Male $\times$ Raven's matrices task score" ///
	1.nonbinary "Nonbinary" ///
	age "Age" ///
	1.ethnicity_black "Black/ African American" ///
	1.ethnicity_hispanic "Hispanic/ Latino" ///
	2.educ_coarse "College" ///
	3.educ_coarse "Bachelor" ///
	4.educ_coarse "Masters or above" ///
	2.income "Income = \\\$20k-\\\$39k" ///
	3.income "Income = \\\$40k-\\\$59k" ///
	4.income "Income = \\\$60k-\\\$79k" ///
	5.income "Income = \\\$80k-\\\$99k" ///
	6.income "Income $>$ \\\$100k" ///
	0.social_liberal "Strong conservative" ///
	1.social_liberal "Moderate conservative" ///
	3.social_liberal "Moderate liberal" ///
	4.social_liberal "Strong liberal" ///
	1.party_political "Democrat" ///
	2.party_political "Republican" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

reg attrited iq_attempt iq_score age i.male i.nonbinary i.ethnicity_black i.ethnicity_hispanic i.educ_coarse i.income ib2.social_liberal ib3.party_political prior_exp_rank, vce(robust)
global n_reg=$n_reg+1
eststo

reg attrited iq_attempt i.male##c.iq_score age i.nonbinary i.ethnicity_black i.ethnicity_hispanic i.educ_coarse i.income ib2.social_liberal ib3.party_political prior_exp_rank, vce(robust)
global n_reg=$n_reg+1
eststo

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
	global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/worker-main-regression-attrition-ols.tex" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		N r2, ///
		fmt(%9.0fc %9.3f) ///
		layout({@} @) ///
		labels( ///
			"\hline Observations" "\(R^{2}\)" ///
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
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisee does not return for Phase 3} \\" ///
		) ///
	prefoot("") ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B3: OLS regression results of advisors' feedback decisions (overall and by treatment), with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop signalbottom
drop signaltop

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 1.workerfemale 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.signalbottom_recode ///
	1.signalprecise ///
	1.signalbottom_recode#1.signalprecise ///
	1.treatinst ///
	1.signalbottom_recode#1.treatinst ///
	1.signalprecise#1.treatinst ///
	1.signalbottom_recode#1.signalprecise#1.treatinst ///
	_cons

global var_labels ///
	1.signalbottom_recode "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.signalbottom_recode#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.treatinst "Instrumental feedback" ///
	1.signalbottom_recode#1.treatinst "Negative signal $\times$ Instrumental" ///
	1.signalprecise#1.treatinst "Precise signal $\times$ Instrumental" ///
	1.signalbottom_recode#1.signalprecise#1.treatinst "\multirow{2}{*}{\shortstack[l]{Negative signal $\times$ Precise signal\\ \quad $\times$ Instrumental feedback}}" ///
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
reg sentvaguefeedback i.signalbottom_recode##i.signalprecise i.treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom_recode##i.signalprecise i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

reg sentvaguefeedback i.signalbottom_recode##i.signalprecise##i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment
reg sentvaguefeedback i.signalbottom_recode##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom_recode##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
reg sentvaguefeedback i.signalbottom_recode##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom_recode##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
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

* Output table
esttab using "Tables/manager-main-regression-sentvaguerfeedback-pooled_treatment-by_signalbottom_recode-by_signalprecise-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		negprec_est negprec_se ///
		controls N r2, ///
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
		"\cline{2-8}" ///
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

**# Table B4: OLS regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender), with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1
drop signalbottom
drop signaltop

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.workerfemale ///
	1.signalbottom_recode ///
	1.signalprecise ///
	1.workerfemale#1.signalbottom_recode ///
	1.workerfemale#1.signalprecise ///
	1.signalbottom_recode#1.signalprecise ///
	1.workerfemale#1.signalbottom_recode#1.signalprecise ///
	_cons

global var_labels ///
	1.workerfemale "Female advisee" ///
	1.signalbottom_recode "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.workerfemale#1.signalbottom_recode "Female advisee $\times$ Negative signal" ///
	1.workerfemale#1.signalprecise "Female advisee $\times$ Precise signal" ///
	1.signalbottom_recode#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.workerfemale#1.signalbottom_recode#1.signalprecise "\multirow{2}{*}{\shortstack[l]{Female advisee \\ \quad $\times$ Negative signal $\times$ Precise signal}}" ///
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
    lincom 1.workerfemale + 1.workerfemale#1.signalbottom_recode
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
    lincom 1.workerfemale + 1.workerfemale#1.signalbottom_recode + 1.workerfemale#1.signalprecise + 1.workerfemale#1.signalbottom_recode#1.signalprecise
    local est  = trim(string(r(estimate), "%9.3f"))
    local stars = cond(r(p)<0.01,"\sym{***}", ///
                 cond(r(p)<0.05,"\sym{**}",  ///
                 cond(r(p)<0.10,"\sym{*}","")))
    estadd local  negprec_est "`est'`stars'", replace
    estadd scalar negprec_se = r(se), replace
end

* Non-Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom_recode##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.workerfemale##i.signalbottom_recode##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom_recode##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.workerfemale##i.signalbottom_recode##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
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

* Output table
esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom_recode-by_signalprecise-ols" ///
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
		controls N r2 ///
		, ///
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
        "\hline\hline" ///
        " & \multicolumn{2}{c}{Non-Instrumental} & \multicolumn{2}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		"& \\" ///
		"\multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B5: Probit regression results of advisors' feedback decisions (overall and by treatment) [Main Experiment]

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
probit sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

probit sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

probit sentvaguefeedback i.signalbottom##i.signalprecise##i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment
probit sentvaguefeedback i.signalbottom##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

probit sentvaguefeedback i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
probit sentvaguefeedback i.signalbottom##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

probit sentvaguefeedback i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-pooled_treatment-by_signalbottom-by_signalprecise-probit" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		negprec_est negprec_se ///
		controls N ///
		, ///
		fmt( ///
			%s %9.3f ///
			%s %9.0fc ///
			) ///
		layout( ///
			@ (@) ///
			@ {@} ///
			) ///
		labels( ///
			"Negative signal" "\quad + Negative signal $\times$ Precise signal" ///
			"\hline Controls" "Observations" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles eqlabels(none) ///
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

**# Table B6: Probit regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender) [Main Experiment]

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
probit sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

probit sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment
probit sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "N"

probit sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-probit" ///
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
		controls N, ///
		fmt( ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.3f ///
			%s %9.0fc ///
			) ///
		layout( ///
			@ (@) ///
			@ (@) ///
			@ (@) ///
			@ (@) ///
			@ {@} ///
			) ///
		labels( ///
			"Positive Vague" " " ///
			"Negative Vague" " " ///
			"Positive Precise" " " ///
			"Negative Precise" " " ///
			"\hline Controls" "Observations" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles eqlabels(none) ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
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
		" \multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B7: OLS regression results of advisors' feedback decisions (by treatment and advisor's gender, interacting with advisee's gender) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1
drop if gender==-1

* Define controls
global controls_mgr_owndemo "age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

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

* Male advisors, Non-Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if male & !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Male advisors, Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if male & treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Female advisors, Non-Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if female & !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Female advisors, Instrumental treatment
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if female & treatinst, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-by_managergender-ols" ///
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
        "\hline\hline" ///
        " & \multicolumn{2}{c}{Male Advisors} & \multicolumn{2}{c}{Female Advisors} \\" ///
		"\cline{2-$end_col}" ///
		" & \multicolumn{1}{c}{Non-Instrumental} & \multicolumn{1}{c}{Instrumental} & \multicolumn{1}{c}{Non-Instrumental} & \multicolumn{1}{c}{Instrumental} \\" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		" & \\" ///
		" \multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace
	
********************************************************************************
********************************************************************************

**# Table B8: Proportion of advisors stating a given reason for sending / obscuring positive signals of performance [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if signalbottom

* Reason variables (0/1)
global reasons_list ///
    fbk_transparent fbk_discretion fbk_duty fbk_resp_averse fbk_regret ///
    fbk_ego fbk_motivation fbk_emotions fbk_self_image fbk_comparison ///
    fbk_instrumentality fbk_ambiguity fbk_random fbk_mistake fbk_other

* Labels
label var fbk_transparent      "\textbf{Preference for transparency}"
label var fbk_discretion       "\textbf{Preference for discretion}"
label var fbk_duty             "\textbf{Sense of duty}"
label var fbk_resp_averse      "\textbf{Responsibility aversion}"
label var fbk_regret           "\textbf{Regret aversion}"
label var fbk_ego              "\textbf{Concern for advisee's ego}"
label var fbk_motivation       "\textbf{Concern for advisee's motivation}"
label var fbk_emotions         "\textbf{Concern for advisee's feelings}"
label var fbk_self_image       "\textbf{Image concerns}"
label var fbk_comparison       "\textbf{Comparison with advisee's performance}"
label var fbk_instrumentality  "\textbf{Usefulness of feedback}"
label var fbk_ambiguity        "\textbf{Ambiguity in signal of performance}"
label var fbk_random           "\textbf{Random}"
label var fbk_mistake          "\textbf{Mistake}"
label var fbk_other            "\textbf{Other}"

* define descriptions in locals (or a lookup)
local desc_fbk_transparent		"\multicolumn{8}{l}{\footnotesize(I preferred to be \emph{transparent/honest}.)}"
local desc_fbk_discretion		"\multicolumn{8}{l}{\footnotesize(I preferred to be \emph{discreet/ambiguous}.)}"
local desc_fbk_duty  			"\multicolumn{8}{l}{\footnotesize(It was \emph{my duty} to provide my worker with performance information.)}"
local desc_fbk_resp_averse		"\multicolumn{8}{l}{\footnotesize(I \emph{did not want to be responsible} for providing my worker with performance information.)}"
local desc_fbk_regret			"\multicolumn{8}{l}{\footnotesize(I \emph{did not want my worker to regret} their choice of payment.)}"
local desc_fbk_ego				"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{ego and self-esteem}.)}"
local desc_fbk_motivation		"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{motivation to improve}.)}"
local desc_fbk_emotions			"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{emotions and feelings}.)}"
local desc_fbk_self_image		"\multicolumn{8}{l}{\footnotesize(I cared about my worker's \emph{opinion of me}.)}"
local desc_fbk_comparison		"\multicolumn{8}{l}{\footnotesize(I \emph{compared} my worker's performance \emph{to my own}.)}"
local desc_fbk_instrumentality	"\multicolumn{8}{l}{\footnotesize(I considered the \emph{usefulness} of the message to my worker.)}"
local desc_fbk_ambiguity		"\multicolumn{8}{l}{\footnotesize(I was \emph{uncertain about my worker's ability} based on the information I received.)}"
local desc_fbk_random			"\multicolumn{8}{l}{\footnotesize(I chose \emph{randomly} / I \emph{did not care}.)}"
local desc_fbk_mistake			"\multicolumn{8}{l}{\footnotesize(I made a \emph{mistake}.)}"
local desc_fbk_other			"\multicolumn{8}{l}{\footnotesize(Other: please explain.)}"

* Define "precise vs vague" indicator
local precise_cond "signalvague==0"
local vague_cond   "signalvague==1"

* Pre-compute Ns for the Observations row
quietly count if sentvaguefeedback==0 & `precise_cond'
local N_send_precise = r(N)
quietly count if sentvaguefeedback==0 & `vague_cond'
local N_send_vague   = r(N)
quietly count if sentvaguefeedback==0
local N_send_total   = r(N)

quietly count if sentvaguefeedback==1 & `precise_cond'
local N_obs_precise  = r(N)
quietly count if sentvaguefeedback==1 & `vague_cond'
local N_obs_vague    = r(N)
quietly count if sentvaguefeedback==1
local N_obs_total    = r(N)

* Output table
global header " "
forvalues j = 1/6 {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}
global header `"$header & \multicolumn{1}{c}{(3) versus (6)} \\"'

tempname fh
file open `fh' using "Tables/manager-follow_up-reasons-positive_signals.tex", write replace

file write `fh' ///
"\begin{tabular}{l*{7}{S[table-format=-1.4]}}" _n ///
"\hline\hline" _n ///
" & \multicolumn{3}{c}{Choose to send feedback} & \multicolumn{3}{c}{Choose to obscure feedback} & \multicolumn{1}{c}{Fisher's exact} \\ " ///
" \cline{2-7} " _n ///
" & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{p-values} \\ " _n ///
"$header" _n ///
"\hline\hline" _n

* Loop over reasons, compute proportions + Fisher p-value (total send vs total obscure)
foreach reason of global reasons_list {

    local rowlbl : variable label `reason'
	local desc_name "desc_`reason'"

    quietly summarize `reason' if sentvaguefeedback==0 & `precise_cond', meanonly
    local sp = r(mean)
    quietly summarize `reason' if sentvaguefeedback==0 & `vague_cond', meanonly
    local sv = r(mean)
    quietly summarize `reason' if sentvaguefeedback==0, meanonly
    local st = r(mean)

    quietly summarize `reason' if sentvaguefeedback==1 & `precise_cond', meanonly
    local op = r(mean)
    quietly summarize `reason' if sentvaguefeedback==1 & `vague_cond', meanonly
    local ov = r(mean)
    quietly summarize `reason' if sentvaguefeedback==1, meanonly
    local ot = r(mean)

    quietly tab `reason' sentvaguefeedback, exact
    local p = r(p_exact)

    local pstars = cond(`p'<0.01,"\sym{***}", cond(`p'<0.05,"\sym{**}", cond(`p'<0.10,"\sym{*}","")))
    local pdisp  = cond(`p'<0.001,"< 0.001", string(`p',"%5.3f"))

    file write `fh' ///
    "`rowlbl' & " ///
    %6.3f (`sp') " & " %6.3f (`sv') " & " %6.3f (`st') " & " ///
    %6.3f (`op') " & " %6.3f (`ov') " & " %6.3f (`ot') " & " ///
    "`pdisp'`pstars' \\" _n ///
	"``desc_name'' \\" _n ///
	"[0.5em]" _n
}

* Observations row + footer
file write `fh' ///
"\hline" _n ///
"Observations & {`N_send_precise'} & {`N_send_vague'} & {`N_send_total'} & {`N_obs_precise'} & {`N_obs_vague'} & {`N_obs_total'} & \\" _n ///
"\hline\hline" _n ///
"\end{tabular}" ///

file close `fh'

********************************************************************************
********************************************************************************

**# Table B9: OLS regression results of advisors' feedback decisions against different motives given positive signals of performance [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if signalbottom

* Define list of reasons
global reasons_list "fbk_transparent fbk_discretion fbk_duty fbk_resp_averse fbk_regret fbk_ego fbk_motivation fbk_emotions fbk_self_image fbk_comparison fbk_instrumentality fbk_ambiguity fbk_random fbk_mistake fbk_other"

global reasons_list_factor "i.fbk_transparent i.fbk_discretion i.fbk_duty i.fbk_resp_averse i.fbk_regret i.fbk_ego i.fbk_motivation i.fbk_emotions i.fbk_self_image i.fbk_comparison i.fbk_instrumentality i.fbk_ambiguity i.fbk_random i.fbk_mistake i.fbk_other"

* Formatting of variables in output table
global var_drop ""

global var_order ///
	1.fbk_transparent ///
	1.fbk_discretion ///
	1.fbk_duty ///
	1.fbk_resp_averse ///
	1.fbk_regret ///
	1.fbk_ego ///
	1.fbk_motivation ///
	1.fbk_emotions ///
	1.fbk_self_image ///
	1.fbk_comparison ///
	1.fbk_instrumentality ///
	1.fbk_ambiguity ///
	1.fbk_random ///
	1.fbk_mistake ///
	1.fbk_other ///
	_cons

global var_labels ///
	1.fbk_transparent "Transparency" ///
	1.fbk_discretion "Discretion" ///
	1.fbk_duty "Sense of duty" ///
	1.fbk_resp_averse "Responsibility aversion" ///
	1.fbk_regret "Regret aversion" ///
	1.fbk_ego "Concern for advisee's ego" ///
	1.fbk_motivation "Concern for advisee's motivation" ///
	1.fbk_emotions "Concern for advisee's emotions" ///
	1.fbk_self_image "Image concerns" ///
	1.fbk_comparison "Comparison with advisee" ///
	1.fbk_instrumentality "Usefulness of feedback" ///
	1.fbk_ambiguity "Ambiguity in signal" ///
	1.fbk_random "Random" ///
	1.fbk_mistake "Mistake" ///
	1.fbk_other "Other" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

foreach x in $reasons_list_factor {
	reg sentvaguefeedback i.`x' if signalbottom==0, vce(robust)
	eststo
	global n_reg=$n_reg+1
}
reg sentvaguefeedback $reasons_list_factor, vce(robust)
eststo
global n_reg=$n_reg+1

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-follow_up-regression-sentvaguerfeedback-reasons-positive_signals-ols.tex" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		N r2, ///
		fmt( ///
			%9.0fc %9.3f ///
			) ///
		layout( ///
			{@} @ ///
			) ///
		labels( ///
			"\hline Observations" "\(R^{2}\)" ///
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
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot("") ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B10: Dominance analysis of advisors' feedback decisions against different motives given positive signals of performance [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if signalbottom

* Define list of reasons
global reasons_list "fbk_transparent fbk_discretion fbk_duty fbk_resp_averse fbk_regret fbk_ego fbk_motivation fbk_emotions fbk_self_image fbk_comparison fbk_instrumentality fbk_ambiguity fbk_random fbk_mistake fbk_other"

* Formatting of variables in output table
global var_drop ""

* Label variables
label var fbk_transparent "Transparency"
label var fbk_discretion "Discretion"
label var fbk_duty "Sense of duty"
label var fbk_resp_averse "Responsibility aversion"
label var fbk_regret "Regret aversion"
label var fbk_ego "Concern for advisee's ego"
label var fbk_motivation "Concern for advisee's motivation"
label var fbk_emotions "Concern for advisee's emotions"
label var fbk_self_image "Image concerns"
label var fbk_comparison "Comparison with advisee"
label var fbk_instrumentality "Usefulness of feedback"
label var fbk_ambiguity "Ambiguity in signal"
label var fbk_random "Random"
label var fbk_mistake "Mistake"
label var fbk_other "Other"

* Dominance analysis
domin sentvaguefeedback $reasons_list

* Build label lookup while variables still exist
foreach v of global reasons_list {
    local lab_`v' : variable label `v'
}

* Esttab output shows 2 columns: (1) Dominance Statistic, (2) Ranking
matrix M = e(b)'   // transpose so rows=variables, cols=stats
local rn : rownames M
local n  : word count `rn'

local Ndom = e(N)

preserve
clear
set obs `n'

* variable name and label
gen str32 vname = ""
gen strL  vlabel = ""

forvalues i = 1/`n' {
    local v : word `i' of `rn'
    replace vname  = "`v'" in `i'
    replace vlabel = "`lab_`v''" in `i'
}

* bring in numeric columns from M with predictable names
svmat double M, names(M)

rename M1 domstat

* if domin supplies rank as second column, use it; otherwise compute it
capture confirm variable M2
if _rc==0 {
    rename M2 rank
    * If domin's rank is reversed, flip it so 1 = highest dominance.
    * A safe check: if higher domstat tends to have larger rank, flip.
    quietly corr domstat rank
    if r(rho) > 0 {
        replace rank = `n' - rank + 1
    }
}
else {
    * rank from domstat: 1 = largest
    gsort -domstat
    gen rank = _n
    sort vname   // temporary; we sort properly below
}

* ---- Sort for display: by rank (then by name to break ties deterministically)
sort rank vname

* ---- Write LaTeX (siunitx S columns)
tempname fh
file open `fh' using "Tables/manager-follow_up-dominance-sentvaguerfeedback-reasons-positive_signals.tex", write replace

file write `fh' ///
"\begin{tabular}{l*{2}{S[table-format=-1.4]}}" _n ///
"\hline\hline" _n ///
" & \multicolumn{1}{c}{Dominance Statistic} & \multicolumn{1}{c}{Ranking} \\" _n ///
" & \multicolumn{1}{c}{(1)} & \multicolumn{1}{c}{(2)} \\" _n ///
"\hline" _n ///
"\multicolumn{3}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" _n

forvalues i=1/`=_N' {
    file write `fh' ///
    "`=vlabel[`i']' & " ///
    %6.3f (domstat[`i']) " & " ///
    %3.0f (rank[`i'])    " \\" _n
}

* Observations row (N used by domin model)
file write `fh' ///
"\hline" _n ///
"Observations & {`Ndom'} & \\" _n ///
"\hline\hline" _n ///
"\end{tabular}" _n ///

file close `fh'
restore

********************************************************************************
********************************************************************************

**# Table B11: OLS regression results of advisors' feedback decisions against signal valence, signal precision, and ambiguity in signal as a motive for feedback choice [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone

* Formatting of variables in output table
global var_drop ""

global var_order ///
	1.fbk_ambiguity ///
	1.signalbottom ///
	1.fbk_ambiguity#1.signalbottom ///
	1.signalvague ///
	1.fbk_ambiguity#1.signalvague ///
	1.signalbottom#1.signalvague ///
	1.fbk_ambiguity#1.signalbottom#1.signalvague ///
	_cons

global var_labels ///
	1.fbk_ambiguity "Ambiguity in signal" ///
	1.signalbottom "Negative signal" ///
	1.fbk_ambiguity#1.signalbottom "Ambiguity in signal $\times$ Negative signal" ///
	1.signalvague "Vague signal" ///
	1.fbk_ambiguity#1.signalvague "Ambiguity in signal $\times$ Vague signal" ///
	1.signalbottom#1.signalvague "Negative signal $\times$ Vague signal" ///
	1.fbk_ambiguity#1.signalbottom#1.signalvague "Ambiguity in signal $\times$ Negative signal $\times$ Vague signal" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Precise signal
reg sentvaguefeedback i.fbk_ambiguity i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_ambiguity##i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

* Vague signal
reg sentvaguefeedback i.fbk_ambiguity i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_ambiguity##i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Pooled regression
reg sentvaguefeedback i.fbk_ambiguity##i.signalbottom##i.signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-follow_up-regression-sentvaguerfeedback-fbk_ambiguity-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		N r2, ///
		fmt( ///
			%9.0fc %9.3f ///
			) ///
		layout( ///
			{@} @ ///
			) ///
		labels( ///
			"\hline Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
        " & \multicolumn{2}{c}{Precise Signal} & \multicolumn{2}{c}{Vague Signal} & \multicolumn{1}{c}{Pooled} \\" ///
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

**# Table B12: OLS regression results of advisors' feedback decisions against signal valence, signal precision, and preference for transparency as a motive for feedback choice [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone

* Formatting of variables in output table
global var_drop ""

global var_order ///
	1.fbk_transparent ///
	1.signalbottom ///
	1.fbk_transparent#1.signalbottom ///
	1.signalvague ///
	1.fbk_transparent#1.signalvague ///
	1.signalbottom#1.signalvague ///
	1.fbk_transparent#1.signalbottom#1.signalvague ///
	_cons

global var_labels ///
	1.fbk_transparent "Transparency preference" ///
	1.signalbottom "Negative signal" ///
	1.fbk_transparent#1.signalbottom "Transparency preference $\times$ Negative signal" ///
	1.signalvague "Vague signal" ///
	1.fbk_transparent#1.signalvague "Transparency preference $\times$ Vague signal" ///
	1.signalbottom#1.signalvague "Negative signal $\times$ Vague signal" ///
	1.fbk_transparent#1.signalbottom#1.signalvague "Transparency preference $\times$ Negative signal $\times$ Vague signal" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Precise signal
reg sentvaguefeedback i.fbk_transparent i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_transparent##i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

* Vague signal
reg sentvaguefeedback i.fbk_transparent i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_transparent##i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Pooled regression
reg sentvaguefeedback i.fbk_transparent##i.signalbottom##i.signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-follow_up-regression-sentvaguerfeedback-fbk_transparent-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		N r2, ///
		fmt( ///
			%9.0fc %9.3f ///
			) ///
		layout( ///
			{@} @ ///
			) ///
		labels( ///
			"\hline Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
        " & \multicolumn{2}{c}{Precise Signal} & \multicolumn{2}{c}{Vague Signal} & \multicolumn{1}{c}{Pooled} \\" ///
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

**# Table B13: OLS regression results of advisors' feedback decisions against signal valence, signal precision, and concern about advisee's motivation to improve as a motive for feedback choice [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone

* Formatting of variables in output table
global var_drop ""

global var_order ///
	1.fbk_motivation ///
	1.signalbottom ///
	1.fbk_motivation#1.signalbottom ///
	1.signalvague ///
	1.fbk_motivation#1.signalvague ///
	1.signalbottom#1.signalvague ///
	1.fbk_motivation#1.signalbottom#1.signalvague ///
	_cons

global var_labels ///
	1.fbk_motivation "Motivation to improve" ///
	1.signalbottom "Negative signal" ///
	1.fbk_motivation#1.signalbottom "Motivation to improve $\times$ Negative signal" ///
	1.signalvague "Vague signal" ///
	1.fbk_motivation#1.signalvague "Motivation to improve $\times$ Vague signal" ///
	1.signalbottom#1.signalvague "Negative signal $\times$ Vague signal" ///
	1.fbk_motivation#1.signalbottom#1.signalvague "Motivation to improve $\times$ Negative signal $\times$ Vague signal" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Precise signal
reg sentvaguefeedback i.fbk_motivation i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_motivation##i.signalbottom if signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo

* Vague signal
reg sentvaguefeedback i.fbk_motivation i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

reg sentvaguefeedback i.fbk_motivation##i.signalbottom if signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Pooled regression
reg sentvaguefeedback i.fbk_motivation##i.signalbottom##i.signalvague, vce(robust)
global n_reg=$n_reg+1
eststo

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-follow_up-regression-sentvaguerfeedback-fbk_motivation-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		N r2, ///
		fmt( ///
			%9.0fc %9.3f ///
			) ///
		layout( ///
			{@} @ ///
			) ///
		labels( ///
			"\hline Observations" "\(R^{2}\)" ///
			) ///
		) ///
	nodepvars nonotes nonumbers nomtitles ///
	prehead( ///
        "{" ///
		"\begin{tabular}{l*{$n_reg}{S[table-format=-1.4]}}" ///
        "\hline\hline" ///
        " & \multicolumn{2}{c}{Precise Signal} & \multicolumn{2}{c}{Vague Signal} & \multicolumn{1}{c}{Pooled} \\" ///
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

**# Table B14: OLS regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender), controlling for advisors' second-order beliefs [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

* Compute median second-order beliefs
sum beliefworker_exp_prior_rank, detail
local HO_median=r(p50)
gen HO_abovemedian= beliefworker_exp_prior_rank<=`HO_median'

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1"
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
	beliefworker_exp_prior_rank ///
	_cons

global var_labels ///
	1.workerfemale "Female advisee" ///
	1.signalbottom "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.workerfemale#1.signalbottom "Female advisee $\times$ Negative signal" ///
	1.workerfemale#1.signalprecise "Female advisee $\times$ Precise signal" ///
	1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.workerfemale#1.signalbottom#1.signalprecise "\multirow{2}{*}{\shortstack[l]{Female advisee \\ \quad $\times$ Negative signal $\times$ Precise signal}}" ///
	beliefworker_exp_prior_rank "Belief about advisee's prior" ///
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

* Non-Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise beliefworker_exp_prior_rank $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment, < Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst & !HO_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment, >= Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst & HO_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise beliefworker_exp_prior_rank $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, < Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst & !HO_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, >= Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst & HO_abovemedian, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-by_HObeliefs-ols" ///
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
        "\hline\hline" ///
        " & \multicolumn{3}{c}{Non-Instrumental} & \multicolumn{3}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		" & \multicolumn{1}{c}{Pooled} & \multicolumn{1}{c}{$<$ Median} & \multicolumn{1}{c}{$\geq$ Median} & \multicolumn{1}{c}{Pooled} & \multicolumn{1}{c}{$<$ Median} & \multicolumn{1}{c}{$\geq$ Median} \\" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		" & \\" ///
		" \multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B15: OLS regression results of advisors' feedback decisions against advisee's gender, signal valence, and concern about advisee's ego [Follow-up Experiment]

macro drop _all
use "Data/cleaned-follow_up-manager", clear
drop if signalnone
drop if workergender==-1

* Define controls
global controls_mgr_owndemo "i.female age i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1 beliefworker_exp_prior_rank"
global controls_mgr_workerdemo "i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Formatting of variables in output table
global var_drop "1.female age 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.fbk_ego ///
	1.signalbottom ///
	1.fbk_ego#1.signalbottom ///
	1.signalprecise ///
	_cons

global var_labels ///
	1.fbk_ego "Concern for advisee's ego" ///
	1.signalbottom "Negative signal" ///
	1.fbk_ego#1.signalbottom "Concern for advisee's ego $\times$ Negative signal" ///
	1.signalprecise "Precise signal" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Female advisee
reg sentvaguefeedback i.fbk_ego i.signalbottom i.signalprecise if workerfemale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"

reg sentvaguefeedback i.fbk_ego##i.signalbottom i.signalprecise if workerfemale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"
lincom 1.fbk_ego+ 1.fbk_ego#1.signalbottom

reg sentvaguefeedback i.fbk_ego##i.signalbottom i.signalprecise $controls_mgr_owndemo  $controls_mgr_workerdemo if workerfemale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"
lincom 1.fbk_ego+ 1.fbk_ego#1.signalbottom

* Male advisee
reg sentvaguefeedback i.fbk_ego i.signalbottom i.signalprecise if workermale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"

reg sentvaguefeedback i.fbk_ego##i.signalbottom i.signalprecise if workermale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "N"
lincom 1.fbk_ego+ 1.fbk_ego#1.signalbottom

reg sentvaguefeedback i.fbk_ego##i.signalbottom i.signalprecise $controls_mgr_owndemo  $controls_mgr_workerdemo if workermale, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"
lincom 1.fbk_ego+ 1.fbk_ego#1.signalbottom

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-follow_up-regression-sentvaguerfeedback-by_workergender-ego-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		controls N r2 ///
		, ///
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
        " & \multicolumn{3}{c}{Female Advisee} & \multicolumn{3}{c}{Male Advisee} \\" ///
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

**# Table B16: OLS regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender), controlling for advisors' IAT scores [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

* Compute median IAT
sum IAT_score, detail
local IAT_median=r(p50)
gen IAT_abovemedian= IAT_score>=`IAT_median'

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1"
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
	IAT_score ///
	_cons

global var_labels ///
	1.workerfemale "Female advisee" ///
	1.signalbottom "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.workerfemale#1.signalbottom "Female advisee $\times$ Negative signal" ///
	1.workerfemale#1.signalprecise "Female advisee $\times$ Precise signal" ///
	1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.workerfemale#1.signalbottom#1.signalprecise "\multirow{2}{*}{\shortstack[l]{Female advisee \\ \quad $\times$ Negative signal $\times$ Precise signal}}" ///
	IAT_score "IAT score" ///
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

* Non-Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise IAT_score $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment, >= Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst & IAT_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Non-Instrumental treatment, < Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst & !IAT_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise IAT_score $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, >= Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst & IAT_abovemedian, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, < Median
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst & !IAT_abovemedian, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-by_IAT-ols" ///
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
        "\hline\hline" ///
        " & \multicolumn{3}{c}{Non-Instrumental} & \multicolumn{3}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		" & \multicolumn{1}{c}{Pooled} & \multicolumn{1}{c}{$\geq$ Median} & \multicolumn{1}{c}{$<$ Median} & \multicolumn{1}{c}{Pooled} & \multicolumn{1}{c}{$\geq$ Median} & \multicolumn{1}{c}{$<$ Median} \\" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		" & \\" ///
		" \multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B17: OLS regression results of advisors' feedback decisions (by treatment, interacting with advisee's gender), controlling for advisors' beliefs about the decisions of other advisors [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if workergender==-1

replace belieffemalehideneg=belieffemalehideneg+1
replace belieffemalehidepos=belieffemalehidepos+1
label define neg_lbl 0 "Hide -ve from males" 1 "-ve: No difference" 2 "Hide -ve from females", replace
label define pos_lbl 0 "Hide +ve from males" 1 "+ve: No difference" 2 "Hide +ve from females", replace
label values belieffemalehideneg neg_lbl
label values belieffemalehidepos pos_lbl

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_beliefs "prior_exp_rank worker_prior_exp_rank beliefworkercomp1"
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
	0.belieffemalehideneg ///
	2.belieffemalehideneg ///
	0.belieffemalehidepos ///
	2.belieffemalehidepos ///
	_cons

global var_labels ///
	1.workerfemale "Female advisee" ///
	1.signalbottom "Negative signal" ///
	1.signalprecise "Precise signal" ///
	1.workerfemale#1.signalbottom "Female advisee $\times$ Negative signal" ///
	1.workerfemale#1.signalprecise "Female advisee $\times$ Precise signal" ///
	1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
	1.workerfemale#1.signalbottom#1.signalprecise "\multirow{2}{*}{\shortstack[l]{Female advisee \\ \quad $\times$ Negative signal $\times$ Precise signal}}" ///
	0.belieffemalehideneg "Other advisors will obscure negative signals from male advisees" ///
	2.belieffemalehideneg "Other advisors will obscure negative signals from female advisees" ///
	0.belieffemalehidepos "Other advisors will obscure positive signals from male advisees" ///
	2.belieffemalehidepos "Other advisors will obscure positive signals from female advisees" ///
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

* Non-Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise ib1.belieffemalehideneg ib1.belieffemalehidepos $controls_mgr_owndemo $controls_mgr_workerdemo if !treatinst, vce(robust)
global n_reg=$n_reg+1
add_posvague
add_negvague
add_posprec
add_negprec
eststo
estadd local controls "Y"

* Instrumental treatment, Pooled
reg sentvaguefeedback i.workerfemale##i.signalbottom##i.signalprecise ib1.belieffemalehideneg ib1.belieffemalehidepos $controls_mgr_owndemo $controls_mgr_workerdemo if treatinst, vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-gender_worker-by_signalbottom-by_signalprecise-ctrl_norms-ols" ///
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
        "\hline\hline" ///
        " & \multicolumn{1}{c}{Non-Instrumental} & \multicolumn{1}{c}{Instrumental} \\" ///
		"\cline{2-$end_col}" ///
		) ///
	posthead( ///
		"$header \\" ///
		"\hline" ///
		"\multicolumn{$end_col}{l}{Dependent Variable: Advisor obscures feedback to advisee} \\" ///
		) ///
	prefoot( ///
		" & \\" ///
		" \multicolumn{$end_col}{l}{\ul{Female Advisee Relative to Male Advisee by Signal Type}} \\" ///
		) ///
	tex replace

********************************************************************************
********************************************************************************

**# Table B18: OLS regression results of advisees' tournament entry decisions, with positive and negative signals recoded (Positive = rank 1, top half; Negative = rank 2, rank 3, rank 4, bottom half)

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender<0
drop if attrited

* Define good/bad/no/non-instrumental feedback
gen feedbackgood= (managerfeedbackcat==1 | managerfeedbackcat==5) & treatinst
gen feedbackbad= (managerfeedbackcat==2 | managerfeedbackcat==3 | managerfeedbackcat==4 | managerfeedbackcat==6) & treatinst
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

esttab using "Tables/worker-main-regression-compchoicechange-by_feedbackvalence_recode-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		controls N r2 ///
		, ///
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

********************************************************************************
********************************************************************************

**# Table C1: OLS regression results of advisors' feedback decisions (by signal valence, pooled for all treatments) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone

* Define controls
global controls_mgr_owndemo "i.female age i.educ_coarse i.social_liberal ib3.party_political"

* Formatting of variables in output table
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political"

global var_order ///
	prior_exp_rank ///
	iq_score ///
	_cons

global var_labels ///
	prior_exp_rank "Advisor's expected rank" ///
	iq_score "Advisor's Raven's matrices task score" ///
	_cons "Constant"

* Regressions
eststo clear
global n_reg=0

* Positive signal
reg sentvaguefeedback prior_exp_rank $controls_mgr_owndemo if signaltop & signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank iq_score $controls_mgr_owndemo if signaltop & signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank $controls_mgr_owndemo if signaltop & signalvague, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank iq_score $controls_mgr_owndemo if signaltop & signalvague, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

* Negative signal
reg sentvaguefeedback prior_exp_rank $controls_mgr_owndemo if signalbottom & signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank iq_score $controls_mgr_owndemo if signalbottom & signalprecise, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank $controls_mgr_owndemo if signalbottom & signalvague, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

reg sentvaguefeedback prior_exp_rank iq_score $controls_mgr_owndemo if signalbottom & signalvague, vce(robust)
global n_reg=$n_reg+1
eststo
estadd local controls "Y"

* Output table
global end_col=$n_reg+1

global header " "
forvalues j = 1/`= $n_reg' {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}

esttab using "Tables/manager-main-regression-sentvaguerfeedback-own_belief-own_performance-ols" ///
	, ///
	star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
	drop($var_drop) ///
	order($var_order) ///
	varlabels($var_labels) ///
	stats( ///
		controls N r2 ///
		, ///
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
        " & \multicolumn{4}{c}{Positive Signal} & \multicolumn{4}{c}{Negative Signal} \\" ///
		"\cline{2-$end_col}" ///
		" & \multicolumn{2}{c}{Precise} & \multicolumn{2}{c}{Vague} & \multicolumn{2}{c}{Precise} & \multicolumn{2}{c}{Vague} \\" ///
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

**# Table C2: OLS regressions of feedback decisions by advisors' Raven's metrics score (overall and by treatment) [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone

* Controls
global controls_mgr_owndemo   "i.female age i.educ_coarse i.social_liberal ib3.party_political"
global controls_mgr_workerdemo "i.workerfemale i.workerquarterbirth i.workerfavecolor i.workerfavebeverage"

* Table formatting
global var_drop "1.female age 2.educ_coarse 3.educ_coarse 4.educ_coarse 1.social_liberal 2.social_liberal 3.social_liberal 4.social_liberal 1.party_political 2.party_political 1.workerfemale 2.workerquarterbirth 3.workerquarterbirth 4.workerquarterbirth 2.workerfavecolor 3.workerfavecolor 4.workerfavecolor 2.workerfavebeverage 3.workerfavebeverage"

global var_order ///
	1.signalbottom ///
	1.signalprecise ///
	1.signalbottom#1.signalprecise ///
	_cons

global var_labels ///
    1.signalbottom "Negative signal" ///
    1.signalprecise "Precise signal" ///
    1.signalbottom#1.signalprecise "Negative signal $\times$ Precise signal" ///
    _cons "Constant"

* Add combined effect (neg + neg#precise) with stars + SE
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

* Output file
global out_file "Tables/manager-main-regression-sentvaguerfeedback-pooled_treatment-by_signalbottom-by_signalprecise-iq_score_high-ols"

* Run one panel (z)
capture program drop run_panel
program define run_panel
    syntax, Z(integer) PANEL(string) MODE(string)

    eststo clear

    * Overall (no controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise if iq_score_high==`z', vce(robust)
    estadd local controls "N"
    add_negprec
    eststo m1

    * Overall (with controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise ///
        $controls_mgr_owndemo $controls_mgr_workerdemo ///
        if iq_score_high==`z', vce(robust)
    estadd local controls "Y"
    add_negprec
    eststo m2

    * Non-Instrumental (no controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise ///
        if !treatinst & iq_score_high==`z', vce(robust)
    estadd local controls "N"
    add_negprec
    eststo m3

    * Non-Instrumental (with controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise ///
        $controls_mgr_owndemo $controls_mgr_workerdemo ///
        if !treatinst & iq_score_high==`z', vce(robust)
    estadd local controls "Y"
    add_negprec
    eststo m4

    * Instrumental (no controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise ///
        if treatinst & iq_score_high==`z', vce(robust)
    estadd local controls "N"
    add_negprec
    eststo m5

    * Instrumental (with controls)
    reg sentvaguefeedback i.signalbottom##i.signalprecise ///
        $controls_mgr_owndemo $controls_mgr_workerdemo ///
        if treatinst & iq_score_high==`z', vce(robust)
    estadd local controls "Y"
    add_negprec
    eststo m6

    * Column numbers row
    global header " "
    forvalues j = 1/6 {
        global header "$header & \multicolumn{1}{c}{(`j')}"
    }

    * Panel-specific headings
    local panel_line "\multicolumn{7}{l}{\underline{\textbf{`panel'}}}\\"


    * First panel writes the table wrapper; second panel appends and closes it.
    if "`mode'"=="replace" {
		esttab m1 m2 m3 m4 m5 m6 using $out_file, ///
            tex replace ///
            star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
            drop($var_drop) order($var_order) varlabels($var_labels) ///
            stats( ///
                negprec_est negprec_se controls N r2, ///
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
                "\begin{tabular}{l*{6}{S[table-format=-1.4]}}" ///
                "\hline\hline" ///
                "  & \multicolumn{2}{c}{Overall} & \multicolumn{2}{c}{Non-Instrumental} & \multicolumn{2}{c}{Instrumental} \\" ///
                "\cline{2-7}" ///
            ) ///
            posthead( ///
                "$header\\ \hline" ///
                "\multicolumn{7}{l}{Dependent Variable: Advisor obscures feedback to advisee}\\ " ///
                "`panel_line'" ///
            ) ///
            prefoot("") ///
            postfoot("")

    }
    else if "`mode'"=="append" {
		esttab m1 m2 m3 m4 m5 m6 using $out_file, ///
            tex append fragment ///
            star(* 0.10 ** 0.05 *** 0.01) se(3) b(3) nogaps noomit nobase ///
            drop($var_drop) order($var_order) varlabels($var_labels) ///
            stats( ///
                negprec_est negprec_se controls N r2, ///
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
            nodepvars nonotes nomtitles ///
            prehead( ///
                "\hline\hline" ///
            ) ///
            posthead( ///
                "`panel_line'" ///
            ) ///
            prefoot("") ///
            postfoot( ///
                "\hline\hline" ///
                "\end{tabular}" ///
			)

    }

end

* Run panels in order
run_panel, z(1) panel("(a) High-Performing Advisors") mode(replace)
run_panel, z(0) panel("(b) Low-Performing Advisors")  mode(append)

********************************************************************************
********************************************************************************

**# Table C3: OLS regressions of advisors' feedback decisions, excluding those who who fail comprehension check question [Main Experiment]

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
	///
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

* Passed comprehension
reg sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst if (ctrl_errors_mgr_count_1==0), vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "N"

reg sentvaguefeedback i.signalbottom##i.signalprecise i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo if (ctrl_errors_mgr_count_1==0), vce(robust)
global n_reg=$n_reg+1
add_negprec
eststo
estadd local controls "Y"

reg sentvaguefeedback i.signalbottom##i.signalprecise##i.treatinst $controls_mgr_owndemo $controls_mgr_workerdemo if (ctrl_errors_mgr_count_1==0), vce(robust)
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

esttab using "Tables/manager-main-regression-sentvaguerfeedback-pooled_treatment-by_signalbottom-by_signalprecise-drop_ctrl_part2-ols" ///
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

**# Table D1: Proportion of advisors stating a given reason for sending / obscuring positive signals of performance [Main Experiment]

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalnone
drop if signalbottom

* Reason variables (0/1)
global reasons_list ///
    fbk_transparent fbk_discretion fbk_duty fbk_resp_averse fbk_regret ///
    fbk_ego fbk_motivation fbk_emotions fbk_self_image fbk_comparison ///
    fbk_instrumentality fbk_ambiguity fbk_random fbk_mistake fbk_other

* Labels
label var fbk_transparent      "\textbf{Preference for transparency}"
label var fbk_discretion       "\textbf{Preference for discretion}"
label var fbk_duty             "\textbf{Sense of duty}"
label var fbk_resp_averse      "\textbf{Responsibility aversion}"
label var fbk_regret           "\textbf{Regret aversion}"
label var fbk_ego              "\textbf{Concern for advisee's ego}"
label var fbk_motivation       "\textbf{Concern for advisee's motivation}"
label var fbk_emotions         "\textbf{Concern for advisee's feelings}"
label var fbk_self_image       "\textbf{Image concerns}"
label var fbk_comparison       "\textbf{Comparison with advisee's performance}"
label var fbk_instrumentality  "\textbf{Usefulness of feedback}"
label var fbk_ambiguity        "\textbf{Ambiguity in signal of performance}"
label var fbk_random           "\textbf{Random}"
label var fbk_mistake          "\textbf{Mistake}"
label var fbk_other            "\textbf{Other}"

* define descriptions in locals (or a lookup)
local desc_fbk_transparent		"\multicolumn{8}{l}{\footnotesize(I preferred to be \emph{transparent/honest}.)}"
local desc_fbk_discretion		"\multicolumn{8}{l}{\footnotesize(I preferred to be \emph{discreet/ambiguous}.)}"
local desc_fbk_duty  			"\multicolumn{8}{l}{\footnotesize(It was \emph{my duty} to provide my worker with performance information.)}"
local desc_fbk_resp_averse		"\multicolumn{8}{l}{\footnotesize(I \emph{did not want to be responsible} for providing my worker with performance information.)}"
local desc_fbk_regret			"\multicolumn{8}{l}{\footnotesize(I \emph{did not want my worker to regret} their choice of payment.)}"
local desc_fbk_ego				"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{ego and self-esteem}.)}"
local desc_fbk_motivation		"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{motivation to improve}.)}"
local desc_fbk_emotions			"\multicolumn{8}{l}{\footnotesize(I considered how the message may affect my worker's \emph{emotions and feelings}.)}"
local desc_fbk_self_image		"\multicolumn{8}{l}{\footnotesize(I cared about my worker's \emph{opinion of me}.)}"
local desc_fbk_comparison		"\multicolumn{8}{l}{\footnotesize(I \emph{compared} my worker's performance \emph{to my own}.)}"
local desc_fbk_instrumentality	"\multicolumn{8}{l}{\footnotesize(I considered the \emph{usefulness} of the message to my worker.)}"
local desc_fbk_ambiguity		"\multicolumn{8}{l}{\footnotesize(I was \emph{uncertain about my worker's ability} based on the information I received.)}"
local desc_fbk_random			"\multicolumn{8}{l}{\footnotesize(I chose \emph{randomly} / I \emph{did not care}.)}"
local desc_fbk_mistake			"\multicolumn{8}{l}{\footnotesize(I made a \emph{mistake}.)}"
local desc_fbk_other			"\multicolumn{8}{l}{\footnotesize(Other: please explain.)}"

* Define "precise vs vague" indicator
local precise_cond "signalvague==0"
local vague_cond   "signalvague==1"

* Pre-compute Ns for the Observations row
quietly count if !treatinst & sentvaguefeedback==0 & `precise_cond'
local N_send_precise_nonins = r(N)
quietly count if !treatinst & sentvaguefeedback==0 & `vague_cond'
local N_send_vague_nonins   = r(N)
quietly count if !treatinst & sentvaguefeedback==0
local N_send_total_nonins   = r(N)

quietly count if !treatinst & sentvaguefeedback==1 & `precise_cond'
local N_obs_precise_nonins  = r(N)
quietly count if !treatinst & sentvaguefeedback==1 & `vague_cond'
local N_obs_vague_nonins    = r(N)
quietly count if !treatinst & sentvaguefeedback==1
local N_obs_total_nonins    = r(N)

quietly count if treatinst & sentvaguefeedback==0 & `precise_cond'
local N_send_precise_ins = r(N)
quietly count if treatinst & sentvaguefeedback==0 & `vague_cond'
local N_send_vague_ins   = r(N)
quietly count if treatinst & sentvaguefeedback==0
local N_send_total_ins   = r(N)

quietly count if treatinst & sentvaguefeedback==1 & `precise_cond'
local N_obs_precise_ins  = r(N)
quietly count if treatinst & sentvaguefeedback==1 & `vague_cond'
local N_obs_vague_ins    = r(N)
quietly count if treatinst & sentvaguefeedback==1
local N_obs_total_ins    = r(N)

* Output table
global header " "
forvalues j = 1/6 {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}
global header `"$header & \multicolumn{1}{c}{(3) versus (6)}"'
forvalues j = 7/12 {
    global header `"$header & \multicolumn{1}{c}{(`j')}"'
}
global header `"$header & \multicolumn{1}{c}{(9) versus (12)} \\"'

tempname fh

file open `fh' using "Tables/manager-main-reasons-positive_signals.tex", write replace

file write `fh' ///
"\begin{tabular}{l*{7}{S[table-format=-1.4]}*{7}{S[table-format=-1.4]}}" _n ///
"\hline\hline" _n ///
" & \multicolumn{6}{c}{Non-Instrumental Feedback} &  & \multicolumn{6}{c}{Instrumental Feedback} & \\ " _n ///
" \cline{2-7} \cline{9-14} " _n ///
" & \multicolumn{3}{c}{Choose to send feedback} & \multicolumn{3}{c}{Choose to obscure feedback} & \multicolumn{1}{c}{Fisher's exact} & \multicolumn{3}{c}{Choose to send feedback} & \multicolumn{3}{c}{Choose to obscure feedback} & \multicolumn{1}{c}{Fisher's exact} \\ " ///
" \cline{2-7} \cline{9-14} " _n ///
" & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{p-values} & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{Precise signal} & \multicolumn{1}{c}{Vague signal} & \multicolumn{1}{c}{Total} & \multicolumn{1}{c}{p-values} \\ " _n ///
"$header" _n ///
"\hline\hline" _n

* Loop over reasons, compute proportions + Fisher p-value (total send vs total obscure)
foreach reason of global reasons_list {

    local rowlbl : variable label `reason'
	local desc_name "desc_`reason'"

    quietly summarize `reason' if !treatinst & sentvaguefeedback==0 & `precise_cond', meanonly
    local sp_nonins = r(mean)
    quietly summarize `reason' if !treatinst & sentvaguefeedback==0 & `vague_cond', meanonly
    local sv_nonins = r(mean)
    quietly summarize `reason' if !treatinst & sentvaguefeedback==0, meanonly
    local st_nonins = r(mean)

    quietly summarize `reason' if !treatinst & sentvaguefeedback==1 & `precise_cond', meanonly
    local op_nonins = r(mean)
    quietly summarize `reason' if !treatinst & sentvaguefeedback==1 & `vague_cond', meanonly
    local ov_nonins = r(mean)
    quietly summarize `reason' if !treatinst & sentvaguefeedback==1, meanonly
    local ot_nonins = r(mean)

    quietly tab `reason' sentvaguefeedback if !treatinst, exact
    local p = r(p_exact)

    local pstars_nonins = cond(`p'<0.01,"\sym{***}", cond(`p'<0.05,"\sym{**}", cond(`p'<0.10,"\sym{*}","")))
    local pdisp_nonins  = cond(`p'<0.001,"< 0.001", string(`p',"%5.3f"))
	local pfmt_nonins	= cond(`p'==., "{--}", "`pdisp_nonins'`pstars_nonins'")
	
	quietly summarize `reason' if treatinst & sentvaguefeedback==0 & `precise_cond', meanonly
    local sp_ins = r(mean)
    quietly summarize `reason' if treatinst & sentvaguefeedback==0 & `vague_cond', meanonly
    local sv_ins = r(mean)
    quietly summarize `reason' if treatinst & sentvaguefeedback==0, meanonly
    local st_ins = r(mean)

    quietly summarize `reason' if treatinst & sentvaguefeedback==1 & `precise_cond', meanonly
    local op_ins = r(mean)
    quietly summarize `reason' if treatinst & sentvaguefeedback==1 & `vague_cond', meanonly
    local ov_ins = r(mean)
    quietly summarize `reason' if treatinst & sentvaguefeedback==1, meanonly
    local ot_ins = r(mean)

    quietly tab `reason' sentvaguefeedback if treatinst, exact
    local p = r(p_exact)

    local pstars_ins = cond(`p'<0.01,"\sym{***}", cond(`p'<0.05,"\sym{**}", cond(`p'<0.10,"\sym{*}","")))
    local pdisp_ins  = cond(`p'<0.001,"< 0.001", string(`p',"%5.3f"))
	local pfmt_ins	= cond(`p'==., "{--}", "`pdisp_ins'`pstars_ins'")

    file write `fh' ///
    "`rowlbl' & " ///
    %6.3f (`sp_nonins') " & " %6.3f (`sv_nonins') " & " %6.3f (`st_nonins') " & " ///
    %6.3f (`op_nonins') " & " %6.3f (`ov_nonins') " & " %6.3f (`ot_nonins') " & " ///
    "`pfmt_nonins' & " ///
	%6.3f (`sp_ins') " & " %6.3f (`sv_ins') " & " %6.3f (`st_ins') " & " ///
    %6.3f (`op_ins') " & " %6.3f (`ov_ins') " & " %6.3f (`ot_ins') " & " ///
    "`pfmt_ins' \\" _n ///
	"``desc_name'' \\" _n ///
	"[0.5em]" _n
}

* Observations row + footer
file write `fh' ///
"\hline" _n ///
"Observations & " ///
"{`N_send_precise_nonins'} & {`N_send_vague_nonins'} & {`N_send_total_nonins'} & {`N_obs_precise_nonins'} & {`N_obs_vague_nonins'} & {`N_obs_total_nonins'} & & " ///
"{`N_send_precise_ins'} & {`N_send_vague_ins'} & {`N_send_total_ins'} & {`N_obs_precise_ins'} & {`N_obs_vague_ins'} & {`N_obs_total_ins'} \\" _n ///
"\hline\hline" _n ///
"\end{tabular}" ///

file close `fh'