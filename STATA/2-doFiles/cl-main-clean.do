********************************************************************************
********************************************************************************
** The Signals We Give
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
File is used to clean data .DTA files for analysis.
*/
********************************************************************************
/*
Descriptions of files used:
- Input:
	(1) Data/merged-x.dta: 
		x = {manager, worker}
- Output:
	(1) Data/cleaned-x.dta: 
		cleaned files to be used for analysis, x = {manager, worker}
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
set more off
set seed 12345
cap mkdir "Data"

********************************************************************************

********** BOTH MANAGER AND WORKER DATA **********

foreach dataset in "manager" "worker" {
	use "1-RawData/merged-main-`dataset'", clear
		
	** rename, label, and drop variables according to data codebook
	do "2-doFiles/cl-main-label_`dataset'"
	
	** move prolific variables to the front
	order studyid sessioncode, first
	sort sessioncode studyid
	
	** create unique ID number
	sort session
	cap gen ID=_n
	order ID session, first
	label var ID "Subject"
	
	** convert boolean variables to binary variables
	foreach x of varlist consent treatcompfirst ethnicity_white ethnicity_black ethnicity_hispanic ethnicity_asian ethnicity_native ethnicity_islander ethnicity_other attncheck1success attncheck2success {
		replace `x'="1" if `x'=="True" | `x'=="TRUE"
		replace `x'="0" if `x'=="False" | `x'=="FALSE"
		destring `x', replace
	}
	
	** overall attn check success
	gen attnchecksuccessoverall=attncheck1success*attncheck2success
	label var attnchecksuccessoverall "Attention check success overall"
	order attncheck*, last
	
	** label and move treatment variable to the front
	label define treatcompfirst_lbl 1 "Competition first", replace
	label define treatcompfirst_lbl 0 "Feedback first", add
	label values treatcompfirst treatcompfirst_lbl
	order treatcompfirst, after(ID)	
	
	** bring consent variable to the front
	order consent, after(sessioncode)
	
	** categorize gender variable, create separate dummies
	label define gender_lbl 1 "Female", replace
	label define gender_lbl 0 "Male", add
	label define gender_lbl -1 "Non-binary", add
	label values gender gender_lbl
	
	gen female=1 if gender==1
	replace female=0 if gender!=1
	gen male=1 if gender==0
	replace male=0 if gender!=0
	gen nonbinary=1 if gender==-1
	replace nonbinary=0 if gender!=-1

	label var female "Female"
	label var male "Male"
	label var nonbinary "Nonbinary"

	order female male nonbinary, after(gender)
	
	** generate age variable
	gen age=2021-yearbirth
	label var age "Age"
	order age, after(yearbirth)
	
	** categorize party affiliation variable
	replace party_political="1" if party_political=="Democrat"
	replace party_political="2" if party_political=="Republican"
	replace party_political="3" if party_political=="Independent" | party_political=="Other"
	destring party_political, replace
	label define party_political_lbl 1 "Democrat", replace
	label define party_political_lbl 2 "Republican", add
	label define party_political_lbl 3 "Independent/Other", add
	label values party_political party_political_lbl
	
	** categorize views on social issues
	label define social_liberal_lbl 0 "Strong conservative", replace
	label define social_liberal_lbl 1 "Moderate conservative", add
	label define social_liberal_lbl 2 "Neither", add
	label define social_liberal_lbl 3 "Moderate liberal", add
	label define social_liberal_lbl 4 "Strong liberal", add
	label values social_liberal social_liberal_lbl
	
	** categorize favourite color
	replace fave_color="1" if fave_color=="Red"
	replace fave_color="2" if fave_color=="Green"
	replace fave_color="3" if fave_color=="Blue"
	replace fave_color="4" if fave_color=="Purple"
	destring fave_color, replace
	label define fave_color_lbl 1 "Red", replace
	label define fave_color_lbl 2 "Green", add
	label define fave_color_lbl 3 "Blue", add
	label define fave_color_lbl 4 "Purple", add
	label values fave_color fave_color_lbl
	
	** categorize favourite beverage
	replace fave_beverage="1" if fave_beverage=="Coffee"
	replace fave_beverage="2" if fave_beverage=="Tea"
	replace fave_beverage="3" if fave_beverage=="Hot chocolate"
	destring fave_beverage, replace
	label define fave_beverage_lbl 1 "Coffee", replace
	label define fave_beverage_lbl 2 "Tea", add
	label define fave_beverage_lbl 3 "Hot chocolate", add
	label values fave_beverage fave_beverage_lbl
	
	** generate # IQ task attempts
	gen iq_attempt=0
	foreach x of numlist 1/20 {
		replace iq_attempt=iq_attempt+1 if iq_answer_`x'!=0
	}
	label var iq_attempt "IQ task attempts"
	order iq_attempt, before(iq_score)
	
	** compute expected prior rank
	gen prior_exp_rank=(1*prior1+2*prior2+3*prior3+4*prior4)/10
	label var prior_exp_rank "Prior expected rank"
	order prior_exp_rank, after(prior4)
	
	** categorize clarity about instructions
	label define clarity_lbl 1 "Completely Disagree", replace
	label define clarity_lbl 2 "Disagree", add
	label define clarity_lbl 3 "Neither", add
	label define clarity_lbl 4 "Agree", add
	label define clarity_lbl 5 "Completely Agree", add
	label values clarity_instructions clarity_lbl
	label values clarity_earnings clarity_lbl
	
	** categorize views about whether managers are more or less likely to hide news
	label define belieffemalehide_lbl 1 "Hide news from female", replace
	label define belieffemalehide_lbl 0 "No difference", add
	label define belieffemalehide_lbl -1 "Hide news from male", add
	label values belieffemalehideneg belieffemalehide_lbl
	label values belieffemalehidepos belieffemalehide_lbl
			
	** save as cleaned datasets
	save "Data/cleaned-main-`dataset'", replace	
}

********************************************************************************

********** MANAGER DATA ONLY **********

use "Data/cleaned-main-manager", clear

** convert boolean variables to binary variables
foreach x of varlist attnchecktreatcompfirst beliefworkercomp1 beliefworkercomp2 signalprecise signalvague signalnone workertophalf {
	replace `x'="1" if `x'=="True" | `x'=="TRUE"
	replace `x'="0" if `x'=="False" | `x'=="FALSE"
	destring `x', replace
}

** rename worker's gender variable, create separate dummies
rename workerfemale workergender
gen workerfemale=1 if workergender==1
replace workerfemale=0 if workergender!=1
gen workermale=1 if workergender==0
replace workermale=0 if workergender!=0
gen workernonbinary=1 if workergender==-1
replace workernonbinary=0 if workergender!=-1

label var workerfemale "Female worker"
label var workermale "Male worker"
label var workernonbinary "Nonbinary worker"

label values workergender gender_lbl

order workerfemale workermale workernonbinary, after(workergender)

** categorize favourite color
replace workerfavecolor="1" if workerfavecolor=="Red"
replace workerfavecolor="2" if workerfavecolor=="Green"
replace workerfavecolor="3" if workerfavecolor=="Blue"
replace workerfavecolor="4" if workerfavecolor=="Purple"
destring workerfavecolor, replace
label values workerfavecolor fave_color_lbl

** categorize favourite beverage
replace workerfavebeverage="1" if workerfavebeverage=="Coffee"
replace workerfavebeverage="2" if workerfavebeverage=="Tea"
replace workerfavebeverage="3" if workerfavebeverage=="Hot chocolate"
destring workerfavebeverage, replace
label values workerfavebeverage fave_beverage_lbl

** compute expected prior rank about worker
gen worker_prior_exp_rank=(1*workerprior1+2*workerprior2+3*workerprior3+4*workerprior4)/10
label var worker_prior_exp_rank "Prior expected rank of worker"
order worker_prior_exp_rank, after(workerprior4)

** label manager's signal and feedback type
label define signaltype_lbl 1 "No info", replace
label define signaltype_lbl 2 "Vague info", add
label define signaltype_lbl 3 "Precise info", add
label values signaltype signaltype_lbl

label define feedbacktype_lbl 1 "No feedback", replace
label define feedbacktype_lbl 2 "Vague feedback", add
label define feedbacktype_lbl 3 "Precise feedback", add
label values feedbacktype feedbacktype_lbl

** compute expected posterior rank about worker
gen worker_posterior_exp_rank=(1*workerposterior1+2*workerposterior2+3*workerposterior3+4*workerposterior4)/10
label var worker_posterior_exp_rank "Posterior expected rank of worker"
order worker_posterior_exp_rank, after(workerposterior4)

** rename attention check question on gender, create separate dummies
rename attncheckfemale attncheckgender
gen attncheckfemale=1 if attncheckgender==1
replace attncheckfemale=0 if attncheckgender!=1
gen attncheckmale=1 if attncheckgender==0
replace attncheckmale=0 if attncheckgender!=0
gen attnchecknonbinary=1 if attncheckgender==-1
replace attnchecknonbinary=0 if attncheckgender!=-1
gen attncheckgenderunknown=1 if attncheckgender==99
replace attncheckgenderunknown=0 if attncheckgender!=99

label var attncheckfemale "Recall worker as female"
label var attncheckmale "Recall worker as male"
label var attnchecknonbinary "Recall worker as nonbinary"
label var attncheckgenderunknown "Recall worker's is not displayed"

label define gender_lbl 99 "Not Displayed", add
label values attncheckgender gender_lbl

order attncheckfemale attncheckmale attnchecknonbinary attncheckgenderunknown, after(attncheckgender)

** categorize attention check question on color
replace attncheckfavecolor="1" if attncheckfavecolor=="Red"
replace attncheckfavecolor="2" if attncheckfavecolor=="Green"
replace attncheckfavecolor="3" if attncheckfavecolor=="Blue"
replace attncheckfavecolor="4" if attncheckfavecolor=="Purple"
replace attncheckfavecolor="99" if attncheckfavecolor=="Not Displayed"
destring attncheckfavecolor, replace

label define fave_color_lbl 99 "Not Displayed", add
label values attncheckfavecolor fave_color_lbl

** categorize attention check question on beverage
replace attncheckfavebeverage="1" if attncheckfavebeverage=="Coffee"
replace attncheckfavebeverage="2" if attncheckfavebeverage=="Tea"
replace attncheckfavebeverage="3" if attncheckfavebeverage=="Hot chocolate"
replace attncheckfavebeverage="99" if attncheckfavebeverage=="Not Displayed"
destring attncheckfavebeverage, replace

label define fave_beverage_lbl 99 "Not Displayed", add
label values attncheckfavebeverage fave_beverage_lbl

** categorize attention check question on treatment variable
label values attnchecktreatcompfirst treatcompfirst_lbl

** compute belief about worker's expected prior rank
gen beliefworker_exp_prior_rank=(1*beliefworkerprior1+2*beliefworkerprior2+3*beliefworkerprior3+4*beliefworkerprior4)/10
label var beliefworker_exp_prior_rank "Belief about worker's prior expected rank"
order beliefworker_exp_prior_rank, after(beliefworkerprior4)

** categorize belief about worker's competition choice
label define comp_lbl 1 "Competition", replace
label define comp_lbl 0 "Piece rate", add
label values beliefworkercomp1 comp_lbl
label values beliefworkercomp2 comp_lbl

save "Data/cleaned-main-manager", replace

********************************************************************************

********** WORKER DATA ONLY **********

use "Data/cleaned-main-worker", clear

order rankpart1 rankpart2, after(rank1)
rename rankpart2 rank2
label var rank2 "Part 2 quartile rank"
drop rankpart1

** convert boolean variables to binary variables
foreach x of varlist matchedid rank1tophalf managerfeedbacknone managerfeedbackvague managerfeedbackprecise compchoice1 compchoice2 workercomp2hypothetical {
	replace `x'="1" if `x'=="True" | `x'=="TRUE"
	replace `x'="0" if `x'=="False" | `x'=="FALSE"
	destring `x', replace
}

** label manager's signal and feedback type
label define signaltype_lbl 1 "No info", replace
label define signaltype_lbl 2 "Vague info", add
label define signaltype_lbl 3 "Precise info", add
label values managersignaltype signaltype_lbl

label define feedbacktype_lbl 1 "No feedback", replace
label define feedbacktype_lbl 2 "Vague feedback", add
label define feedbacktype_lbl 3 "Precise feedback", add
label values managerfeedbacktype feedbacktype_lbl

label define comp_lbl 1 "Competition", replace
label define comp_lbl 0 "Piece rate", add
label values compchoice1 comp_lbl
label values compchoice2 comp_lbl
label values workercomp2hypothetical comp_lbl

** compute expected prior rank
gen posterior_exp_rank=(1*posterior1+2*posterior2+3*posterior3+4*posterior4)/10
label var posterior_exp_rank "Posterior expected rank"
order posterior_exp_rank, after(posterior4)

** replace beliefs about manager's signal as missing values if -1
foreach x of varlist beliefsignalprecise1 beliefsignalprecise2 beliefsignalprecise3 beliefsignalprecise4 beliefsignaltophalf beliefsignalbottomhalf beliefsignalnone {
	replace `x'=. if `x'==-1
}

** categorize feelings about feedback
label define happy_lbl 1 "Very unhappy", replace
label define happy_lbl 2 "Unhappy", add
label define happy_lbl 3 "Neither", add
label define happy_lbl 4 "Happy", add
label define happy_lbl 5 "Very happy", add
label values reason_feedback_happy happy_lbl

label define confidence_lbl 1 "Very unconfident", replace
label define confidence_lbl 2 "Unconfident", add
label define confidence_lbl 3 "Neither", add
label define confidence_lbl 4 "Confident", add
label define confidence_lbl 5 "Very confident", add
label values reason_feedback_confidence confidence_lbl

** categorize beliefs about information received by managers
label define belief_manager_info_lbl 1 "Perf only", replace
label define belief_manager_info_lbl 2 "Perf and preference", add
label define belief_manager_info_lbl 3 "Perf and characteristics", add
label define belief_manager_info_lbl 4 "Unsure", add
label values belief_manager_info belief_manager_info_lbl
	
** drop risk payoff variables (wrongly coded, separately calculated in payment.do)
drop risk_payoff risk_success

** generate risk investment as % of endowment
gen risk_invest_perc=risk_invest/50*100
label var risk_invest_perc "% endowment invested in risk task"
order risk_invest_perc, after(risk_invest)

save "Data/cleaned-main-worker", replace

********** UPDATE BOTH MANAGER AND WORKER FILES - NEW VARIABLES CREATED AFTER INITIAL CLEANING **********

foreach dataset in "manager" "worker" { // "manager" 
	use "Data/cleaned-main-`dataset'", clear
	
	** define HH income variable
	label define income_lbl 1 "< $20k", replace
	label define income_lbl 2 "$20k-$39k", add
	label define income_lbl 3 "$40k-$59k", add
	label define income_lbl 4 "$60k-$79k", add
	label define income_lbl 5 "$80k-$99k", add
	label define income_lbl 6 "> $100k", add
	label values income income_lbl
	
	** define education variables
	label define educ_lbl 1 "Did not complete HS", replace
	label define educ_lbl 2 "High school", add
	label define educ_lbl 3 "College", add
	label define educ_lbl 4 "Bachelor", add
	label define educ_lbl 5 "Masters", add
	label define educ_lbl 6 "PhD", add
	label values educ educ_lbl
	
	** generate additional education variable
	gen educ_coarse=educ
	replace educ_coarse=2 if educ==1
	replace educ_coarse=5 if educ==6
	replace educ_coarse=educ_coarse-1
	label define educ_lbl 1 "HS or below", replace
	label define educ_lbl 2 "College", add
	label define educ_lbl 3 "Bachelor", add
	label define educ_lbl 4 "Masters or above", add
	label values educ_coarse educ_lbl
	label var educ_coarse "Highest education level attained"
	
	** add treatment variable on instrumentality
	gen treatinst=1-treatcompfirst
	order treatinst, after(treatcompfirst)
	label var treatinst "Treatment Instrumental Feedback"
	label define treatinst_lbl 0 "Non-instrumental", replace
	label define treatinst_lbl 1 "Instrumental", add
	label values treatinst treatinst_lbl
	
	save "Data/cleaned-main-`dataset'", replace
}

********** UPDATE MANAGER FILES - NEW VARIABLES CREATED AFTER INITIAL CLEANING **********

use "Data/cleaned-main-manager", clear

** create variables for precise, vague, and no feedback
gen feedbackprecise=1 if feedbacktype==3
replace feedbackprecise=0 if feedbacktype!=3
gen feedbackvague=1 if feedbacktype==2
replace feedbackvague=0 if feedbacktype!=2
gen feedbacknone=1 if feedbacktype==1
replace feedbacknone=0 if feedbacktype!=1

label var feedbackprecise "Manager sent precise feedback"
label var feedbackvague "Manager sent vague feedback"
label var feedbacknone "Manager sent no feedback"

** create categorical variables for specific signals and feedback
label define message_lbl 1 "Rank 1", replace
label define message_lbl 2 "Rank 2", add
label define message_lbl 3 "Rank 3", add
label define message_lbl 4 "Rank 4", add
label define message_lbl 5 "Top Half", add
label define message_lbl 6 "Bottom Half", add
label define message_lbl 7 "None", add

gen signalcat=.
replace signalcat=1 if signalprecise & workerrank==1
replace signalcat=2 if signalprecise & workerrank==2
replace signalcat=3 if signalprecise & workerrank==3
replace signalcat=4 if signalprecise & workerrank==4
replace signalcat=5 if signalvague & (workerrank==1 | workerrank==2)
replace signalcat=6 if signalvague & (workerrank==3 | workerrank==4)
replace signalcat=7 if signalnone
label values signalcat message_lbl
label var signalcat "Signal received"

gen feedbackcat=.
replace feedbackcat=1 if feedbackprecise & workerrank==1
replace feedbackcat=2 if feedbackprecise & workerrank==2
replace feedbackcat=3 if feedbackprecise & workerrank==3
replace feedbackcat=4 if feedbackprecise & workerrank==4
replace feedbackcat=5 if feedbackvague & (workerrank==1 | workerrank==2)
replace feedbackcat=6 if feedbackvague & (workerrank==3 | workerrank==4)
replace feedbackcat=7 if feedbacknone
label values feedbackcat message_lbl
label var feedbackcat "Feedback sent"

** dummy variable for sending vaguer (and partially vaguer) feedback than received signal

gen sentvaguefeedback = feedbacktype<signaltype if signaltype!=1
label var sentvaguefeedback "Manager sent vaguer feedback than received signal"

gen obscurefeedbackfull = feedbacknone & (signalprecise | signalvague)
replace obscurefeedbackfull =. if signalnone
label var obscurefeedbackfull "Manager fully obscure feedback"

gen obscurefeedbackpartial = feedbackvague & signalprecise
replace obscurefeedbackpartial =. if signalnone | signalvague
label var obscurefeedbackpartial "Manager partially obscure feedback"

** alternative definitions of sending vague feedback **

gen sentvaguefeedback_recode_1=.
replace sentvaguefeedback_recode_1=0 if (signalprecise & feedbackprecise) | (signalvague & feedbackvague)
replace sentvaguefeedback_recode_1=0.5 if (signalprecise & feedbackvague)
replace sentvaguefeedback_recode_1=1 if (signalprecise & feedbacknone) | (signalvague & feedbacknone)
label var sentvaguefeedback_recode_1 "Precise signal: {P, V, N} = {0, 0.5, 1}; Vague signal: {V, N} = {0, 1}."

gen sentvaguefeedback_recode_2=.
replace sentvaguefeedback_recode_2=0 if (signalprecise & feedbackprecise)
replace sentvaguefeedback_recode_2=0.5 if (signalprecise & feedbackvague) | (signalvague & feedbackvague)
replace sentvaguefeedback_recode_2=1 if (signalprecise & feedbacknone) | (signalvague & feedbacknone)
label var sentvaguefeedback_recode_2 "Precise and vague signal: {P, V, N} = {0, 0.5, 1}."

order obscurefeedbackfull obscurefeedbackpartial sentvaguefeedback_*, after(sentvaguefeedback)

** dummy variable for whether signal is in the top half or in the bottom half (precise and vague only)

gen signaltop=.
replace signaltop=1 if signalcat==1 | signalcat==2 | signalcat==5
replace signaltop=0 if signalcat==3 | signalcat==4 | signalcat==6

gen signalbottom=1-signaltop

label var signaltop "Signal is in top half"
label var signalbottom "Signal is in bottom half"

** relabel some variables

label var prior_exp_rank "Prior belief about own expected rank"
label var worker_prior_exp_rank "Prior belief about worker's expected rank"
label var beliefworkercomp1 "Belief about worker's baseline tournament choice"
label var beliefworker_exp_prior_rank "Belief about worker's prior belief"

** whether manager belong to high or low IQ score
qui sum iq_score, detail
global median_score=r(p50)
gen iq_score_high=.
replace iq_score_high=1 if iq_score>=$median_score
replace iq_score_high=0 if iq_score<$median_score
order iq_score_high, after(iq_score)
label var iq_score_high "Above-median task performance in Part 1"

** recode negative and positive signals
gen signaltop_recode=.
replace signaltop_recode=0 if signalcat==2 | signalcat==3 | signalcat==4 | signalcat==6
replace signaltop_recode=1 if signalcat==1 | signalcat==5
label var signaltop_recode "Positive signal (Ranks 1, Top Half)"

gen signalbottom_recode=.
replace signalbottom_recode=1 if signalcat==2 | signalcat==3 | signalcat==4 | signalcat==6
replace signalbottom_recode=0 if signalcat==1 | signalcat==5
label var signalbottom_recode "Negative signal (Ranks 2, 3, 4, Bottom Half)"

save "Data/cleaned-main-manager", replace

********** UPDATE WORKER FILES - NEW VARIABLES CREATED AFTER INITIAL CLEANING **********

use "Data/cleaned-main-worker", clear

** create categorical variables for specific feedback
label define message_lbl 1 "Rank 1", replace
label define message_lbl 2 "Rank 2", add
label define message_lbl 3 "Rank 3", add
label define message_lbl 4 "Rank 4", add
label define message_lbl 5 "Top Half", add
label define message_lbl 6 "Bottom Half", add
label define message_lbl 7 "None", add

gen managerfeedbackcat=.
replace managerfeedbackcat=1 if attrited!=1 & managerfeedbackprecise & rank1==1
replace managerfeedbackcat=2 if attrited!=1 & managerfeedbackprecise & rank1==2
replace managerfeedbackcat=3 if attrited!=1 & managerfeedbackprecise & rank1==3
replace managerfeedbackcat=4 if attrited!=1 & managerfeedbackprecise & rank1==4
replace managerfeedbackcat=5 if attrited!=1 & managerfeedbackvague & (rank1==1 | rank1==2)
replace managerfeedbackcat=6 if attrited!=1 & managerfeedbackvague & (rank1==3 | rank1==4)
replace managerfeedbackcat=7 if attrited!=1 & managerfeedbacknone
label values managerfeedbackcat message_lbl
label var managerfeedbackcat "Manager's feedback'"

** create variable for change in competition choice

gen compchoicechange=compchoice2-compchoice1
label var compchoicechange "Change in competition choice"
order compchoicechange, after(compchoice2)

** relabel some variables

label var prior_exp_rank "Prior belief about own expected rank"
label var posterior_exp_rank "Posterior belief about own expected rank"

** manager's feedback classified as good or bad  (1/2/TH versus 3/4/BH)
gen managerfeedbackgood= (managerfeedbackcat==1 | managerfeedbackcat==2 | managerfeedbackcat==5)
label var managerfeedbackgood "Manager's feedback is positive (1/2/TH)"
gen managerfeedbackbad= (managerfeedbackcat==3 | managerfeedbackcat==4 | managerfeedbackcat==6)
label var managerfeedbackbad "Manager's feedback is negative (3/4/BH)"
order managerfeedbackgood managerfeedbackbad, after(managerfeedbackprecise)

** manager's feedback classified as good or bad (1/TH versus 2/3/4/BH)
gen managerfeedbackgoodalt= (managerfeedbackcat==1 | managerfeedbackcat==5)
label var managerfeedbackgoodalt "Manager's feedback is positive (1/TH)"
gen managerfeedbackbadalt= (managerfeedbackcat==2 | managerfeedbackcat==3 | managerfeedbackcat==4 | managerfeedbackcat==6)
label var managerfeedbackbadalt "Manager's feedback in negative (2/3/4/BH)"
order managerfeedbackgoodalt managerfeedbackbadalt, after(managerfeedbackbad)

** worker's payoffs
gen payoffcomp1=.
replace payoffcomp1=0.05*iq_score if !compchoice1
replace payoffcomp1=0.20*iq_score if compchoice1 & rank2==1
replace payoffcomp1=0 if compchoice1 & rank2!=1
label var payoffcomp1 "Payoff based on initial competition choice"

gen payoffcomp2=.
replace payoffcomp2=0.05*iq_score if !compchoice2
replace payoffcomp2=0.20*iq_score if compchoice2 & rank2==1
replace payoffcomp2=0 if compchoice2 & rank2!=1
label var payoffcomp2 "Payoff based on revised competition choice"

gen payoffimprove=payoffcomp2-payoffcomp1
label var payoffimprove "Improvement in payoff due to revision in competition choice"

save "Data/cleaned-main-worker", replace