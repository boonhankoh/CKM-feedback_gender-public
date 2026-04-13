********************************************************************************
********************************************************************************
** The Signals We Give (Supplementary Experiments)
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

foreach dataset in "worker" "manager" {
	use "1-RawData/merged-follow_up-`dataset'", clear
		
	** rename, label, and drop variables according to data codebook
	do "2-doFiles/cl-follow_up-label_`dataset'"
	
	** move prolific variables to the front
	order studyid sessioncode, first
	sort sessioncode studyid
	
	** create unique ID number
	sort session
	gen ID=_n
	order ID session, first
	label var ID "Subject"
	
	** convert boolean variables to binary variables
	foreach x of varlist consent ethnicity_white ethnicity_black ethnicity_hispanic ethnicity_asian ethnicity_native ethnicity_islander ethnicity_other attncheck1success {
		replace `x'="1" if `x'=="True" | `x'=="TRUE"
		replace `x'="0" if `x'=="False" | `x'=="FALSE"
		destring `x', replace
	}
	
	** overall attn check success
	gen attnchecksuccessoverall=attncheck1success
	label var attnchecksuccessoverall "Attention check success overall"
	order attncheck*, last
	
	** bring consent variable to the front
	order consent, after(studyid)
	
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
	gen age=2024-yearbirth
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
	foreach x of numlist 1/10 {
		replace iq_attempt=iq_attempt+1 if iq_answer_`x'!=0
	}
	label var iq_attempt "IQ task attempts"
	order iq_attempt, before(iq_score)
	
	** compute expected prior rank
	gen prior_exp_rank=(1*prior1+2*prior2+3*prior3+4*prior4)/10
	label var prior_exp_rank "Prior expected rank"
	order prior_exp_rank, after(prior4)
	
	
	** categorize Prolific variables
	// gender
	replace sex_prolific="1" if sex_prolific=="Female"
	replace sex_prolific="0" if sex_prolific=="Male"
	replace sex_prolific="." if sex_prolific=="CONSENT_REVOKED"
	destring sex_prolific, replace
	
	// party affiliation
	replace party_political_prolific="1" if party_political_prolific=="Democrat"
	replace party_political_prolific="2" if party_political_prolific=="Republican"
	replace party_political_prolific="3" if party_political_prolific=="Independent"
	replace party_political_prolific="3" if party_political_prolific=="Other"
	replace party_political_prolific="." if party_political_prolific=="CONSENT_REVOKED"
	destring party_political_prolific, replace
	label values party_political_prolific party_political_lbl
	
	// student status
 	replace student_prolific="1" if student_prolific=="Yes"
 	replace student_prolific="0" if student_prolific=="No"
 	replace student_prolific="" if student_prolific!="1" & student_prolific!="0"
	destring student_prolific, replace
		
	** save as cleaned datasets
	save "Data/cleaned-follow_up-`dataset'", replace	
}

********************************************************************************

********** MANAGER DATA ONLY **********

use "Data/cleaned-follow_up-manager", clear

** categorize clarity about instructions
	label define clarity_lbl 1 "Completely Disagree", replace
	label define clarity_lbl 2 "Disagree", add
	label define clarity_lbl 3 "Neither", add
	label define clarity_lbl 4 "Agree", add
	label define clarity_lbl 5 "Completely Agree", add
	label values clarity_instructions clarity_lbl
	label values clarity_earnings clarity_lbl
	

** convert boolean variables to binary variables
foreach x of varlist attnchecktreatcompfirst beliefworkercomp signalprecise signalvague signalnone workertophalf fbk_transparent fbk_discretion fbk_duty fbk_resp_averse fbk_regret fbk_ego fbk_motivation fbk_emotions fbk_self_image fbk_comparison fbk_instrumentality fbk_random fbk_mistake fbk_other fbk_ambiguity {
	cap replace `x'="1" if `x'=="True"
	cap replace `x'="0" if `x'=="False"
	cap destring `x', replace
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

** categorize belief about worker's competition choice
label define comp_lbl 1 "Competition", replace
label define comp_lbl 0 "Piece rate", add
label values beliefworkercomp comp_lbl

save "Data/cleaned-follow_up-manager", replace

********************************************************************************

********** WORKER DATA ONLY **********

use "Data/cleaned-follow_up-worker", clear

rename rankpart1 rank1
rename rankpart2 rank2
label var rank1 "Part 1 quartile rank"
label var rank2 "Part 2 quartile rank"

** convert boolean variables to binary variables
foreach x of varlist compchoice {
	replace `x'="1" if `x'=="True"
	replace `x'="0" if `x'=="False"
	destring `x', replace
}

** label competition choice
label define comp_lbl 1 "Competition", replace
label define comp_lbl 0 "Piece rate", add
label values compchoice comp_lbl

save "Data/cleaned-follow_up-worker", replace

********************************************************************************

********** UPDATE MANAGER FILES - NEW VARIABLES CREATED AFTER INITIAL CLEANING **********
/* NOTE: Any further changes to dataset (new, rename current variables) - add codes here */

use "Data/cleaned-follow_up-manager", clear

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

** dummy variable for sending vaguer feedback than received signal

gen sentvaguefeedback = feedbacktype<signaltype if signaltype!=1
label var sentvaguefeedback "Manager sent vaguer feedback than received signal"


gen obscurefeedbackfull = feedbacknone & (signalprecise | signalvague)
replace obscurefeedbackfull =. if signalnone
label var obscurefeedbackfull "Manager fully obscure feedback"

gen obscurefeedbackpartial = feedbackvague & signalprecise
replace obscurefeedbackpartial =. if signalnone | signalvague
label var obscurefeedbackpartial "Manager partially obscure feedback"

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
label var beliefworkercomp "Belief about worker's baseline tournament choice"

save "Data/cleaned-follow_up-manager", replace
