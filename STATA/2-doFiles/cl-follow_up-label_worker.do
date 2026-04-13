********************************************************************************
********************************************************************************
** The Signals We Give (Supplementary Experiments)
** Authors: Alexander Coutts, Boon Han Koh, Zahra Murad
********************************************************************************
********************************************************************************
/*
Description:
Rename, label, and drop variables for recipient data according to code book.
This is stored externally to reduce clutter.
Called by cl-clean.
*/
********************************************************************************

** rename variables

rename female gender

** label variables

label var studyid "Study ID"
label var sessioncode "Session Code"
label var tournament_rate "N/A"
label var belief_payment "N/A"
label var time_limit "N/A"
label var choices_q1_shuffled "N/A"
label var choices_q2_shuffled "N/A"
label var choices_q3_shuffled "N/A"
label var iq_score "IQ task score"
label var iq_answer_1 "IQ task Q1 answer"
label var iq_answer_2 "IQ task Q2 answer"
label var iq_answer_3 "IQ task Q3 answer"
label var iq_answer_4 "IQ task Q4 answer"
label var iq_answer_5 "IQ task Q5 answer"
label var iq_answer_6 "IQ task Q6 answer"
label var iq_answer_7 "IQ task Q7 answer"
label var iq_answer_8 "IQ task Q8 answer"
label var iq_answer_9 "IQ task Q9 answer"
label var iq_answer_10 "IQ task Q10 answer"
label var consent "Consent to participate"
label var yearbirth "Year of birth"
label var quarterbirth "Quarter of birth"
label var gender "Gender: =1 if female; =0 if male; =-1 if nonbinary"
label var ethnicity_white "White"
label var ethnicity_black "Black/ African American"
label var ethnicity_hispanic "Hispanic/ Latino"
label var ethnicity_asian "Asian"
label var ethnicity_native "Native American"
label var ethnicity_islander "Native Hawaiian or Pacific Islander"
label var ethnicity_other "Other ethnicity"
label var other_ethnicity "Other ethnicity (description)"
label var social_liberal "Liberal on social issues"
label var party_political "Political affilation"
label var fave_color "Favorite color"
label var fave_beverage "Favorite beverage"
label var error_questions "N/A"
label var ctrl_errors_iq_count_1 "# wrong attempts for control (IQ task, Q1)"
label var ctrl_errors_iq_count_2 "# wrong attempts for control (IQ task, Q2)"
label var ctrl_errors_iq_count_3 "# wrong attempts for control (IQ task, Q3)"
label var ctrl_errors_iq_count "# wrong attempts for control (IQ task, total)"
label var expiry "N/A"
label var prior1 "Prior belief (Q1)"
label var prior2 "Prior belief (Q2)"
label var prior3 "Prior belief (Q3)"
label var prior4 "Prior belief (Q4)"
label var attncheck1 "Attention check Q1 response"
label var compchoice "Competition choice"
label var attncheck1success "Attention check Q1 success"
label var ctrl_errors_signal_count_1 "# wrong attempts for control (Manager's feedback, Q1)"
label var ctrl_errors_signal_count_2 "# wrong attempts for control (Manager's feedback, Q2)"
label var ctrl_errors_signal_count_3 "# wrong attempts for control (Manager's feedback, Q2)"
label var signal_error_questions "N/A"
label var ctrl_errors_signal_count "# wrong attempts for control (Manager's feedback, total)"
label var signalctrl1 "N/A"
label var signalctrl2 "N/A"
label var signalctrl3 "N/A"
label var compchoice2 "Post-feedback competition choice (instrumental) / Competition choice 2 (non-instrumental)"
label var session "Session"
label var totalapprovals "Prolific score"
label var party_political_prolific "Political affiliation (Prolific)"
label var age_prolific "Age (Prolific)"
label var sex "Sex (Prolific)"
label var ethnicity_prolific "Ethnicity (Prolific)"
label var countrybirth_prolific "Country of birth (Prolific)"
label var countryreside_prolific "Current country of residence (Prolific)"
label var nationality "Nationality (Prolific)"
label var language_prolific "Language (Prolific)"
label var student_prolific "Student status (Prolific)"
label var employment_prolific "Employment status (Prolific)"

** drop variables

drop tournament_rate
drop belief_payment
drop time_limit
drop choices_q1_shuffled
drop choices_q2_shuffled
drop choices_q3_shuffled
drop error_questions
drop expiry
drop signal_error_questions
drop signalctrl1
drop signalctrl2
drop signalctrl3
drop compchoice2