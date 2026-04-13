********************************************************************************
********************************************************************************
** The Signals We Give: Performance feedback, gender, and competition
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
Analysis: Generates Statistics for In-Text Tests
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

cap mkdir "Logs"

set scheme s2color

capture log close _all
log using "Logs/intext_tests.txt", replace

********************************************************************************
**# IN-TEXT TESTS (NOT LINKED TO ANY FIGURE OR TABLE) **************************
********************************************************************************

**# Section 3.2: Attrition rates by gender

macro drop _all

use "Data/cleaned-main-worker", clear

tab attrited gender, exact

********************************************************************************
********************************************************************************

**# Section 5.2 and Footnote 11: Recall of advisee's gender

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7

gen attncheckgender_corr= attncheckgender==workergender
tab attncheckgender_corr

tab attncheckgender_corr workergender, exact

********************************************************************************
********************************************************************************

**# Footnote 24: Second-order beliefs

macro drop _all
use "Data/cleaned-main-manager", clear
drop if signalcat==7
drop if workergender==-1

ranksum beliefworker_exp_prior_rank, by(workerfemale)
ranksum beliefworker_exp_prior_rank if treatinst, by(workerfemale)
ranksum beliefworker_exp_prior_rank if !treatinst, by(workerfemale)

ranksum beliefworker_exp_prior_rank, by(treatinst)

********************************************************************************
********************************************************************************

**# Section 7: Baseline competitive preferences

macro drop _all
use "Data/cleaned-main-worker", clear
drop if gender==-1

tab compchoice1
tab compchoice1 if male
tab compchoice1 if female
tab compchoice1 female, exact

********************************************************************************

capture log close _all