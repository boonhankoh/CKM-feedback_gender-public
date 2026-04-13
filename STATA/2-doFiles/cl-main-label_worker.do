********************************************************************************
********************************************************************************
** The Signals We Give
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
rename workerrank rank1
rename workertophalf rank1tophalf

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
label var iq_answer_11 "IQ task Q11 answer"
label var iq_answer_12 "IQ task Q12 answer"
label var iq_answer_13 "IQ task Q13 answer"
label var iq_answer_14 "IQ task Q14 answer"
label var iq_answer_15 "IQ task Q15 answer"
label var iq_answer_16 "IQ task Q16 answer"
label var iq_answer_17 "IQ task Q17 answer"
label var iq_answer_18 "IQ task Q18 answer"
label var iq_answer_19 "IQ task Q19 answer"
label var iq_answer_20 "IQ task Q20 answer"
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
label var educ "Highest education level attained"
label var income "Household income"
label var residence_state "US state currently living in"
label var other_residence_state "US state currently living in (description)"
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
label var matchedid "Prolific IDs match across Part 1 and Part 2"
label var treatcompfirst "Treatment competition-first"
label var rank1 "Part 1 quartile rank"
label var rank1tophalf "Part 1 quartile in top half"
label var managersignaltype "Signal type received by manager"
label var managerfeedbacktype "Feedback type sent by manager"
label var managerfeedbacknone "Manager sent no feedback"
label var managerfeedbackvague "Manager sent vague feedback"
label var managerfeedbackprecise "Manager sent precise feedback"
label var ctrl_errors_recap_count_1 "# wrong attempts for control (Part 1 recap, Q1)"
label var ctrl_errors_recap_count_2 "# wrong attempts for control (Part 1 recap, Q2)"
label var ctrl_errors_recap_count_3 "# wrong attempts for control (Part 1 recap, Q3)"
label var ctrl_errors_recap_count "# wrong attempts for control (Part 1 recap, total)"
label var attncheck1 "Attention check Q1 response"
label var compchoice1 "Pre-feedback competition choice"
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
label var attncheck2 "Attention check Q2 response"
label var posterior1 "Posterior belief (Q1)"
label var posterior2 "Posterior belief (Q2)"
label var posterior3 "Posterior belief (Q3)"
label var posterior4 "Posterior belief (Q4)"
label var attncheck2success "Attention check Q2 success"
label var beliefsignalprecise1 "Belief that manager received signal of 1"
label var beliefsignalprecise2 "Belief that manager received signal of 2"
label var beliefsignalprecise3 "Belief that manager received signal of 3"
label var beliefsignalprecise4 "Belief that manager received signal of 4"
label var beliefsignaltophalf "Belief that manager received signal of top half"
label var beliefsignalbottomhalf "Belief that manager received signal of bottom half"
label var beliefsignalnone "Belief that manager received no signal"
label var survey_part "N/A"
label var comments_general "Comments about experiment"
label var comments_unclear "Comments about clarity of instructions"
label var clarity_instructions "Whether general instructions are clear"
label var clarity_earnings "Whether instructions about how earnings are determined are clear"
label var reason_comp_1 "Reasons for pre-feedback competition choice"
label var workercomp2hypothetical "Hypothetical post-feedback competition choice"
label var reason_comp_2 "Reasons for post-feedback competition choice"
label var reason_feedback_happy "Feels happy after receiving manager's feedback"
label var reason_feedback_confidence "Feels confident receiving manager's feedback"
label var belief_manager_info "Beliefs about info received by manager"
label var comments_aim "Comments about aims of the experiment"
label var belieffemalehideneg "Whether managers are more likely to hide negative news from female workers"
label var belieffemalehidepos "Whether managers are more likely to hide positive news from female workers"
label var risk_invest "Amount invested in risk task"
label var risk_keep "Amount kept in risk task"
label var risk_payoff "Payoff from risk task"
label var risk_success "Investment succeeded in risk task"
label var attrited "Did not return for Part 2"
label var session "Session"
label var prolific_score "Prolific score"
label var birth_country_prolific "Country of birth (Prolific)"
label var resid_country_prolific "Current country of residence (Prolific)"
label var employment_prolific "Employment status (Prolific)"
// label var gender_prolific "Gender (Prolific)"
label var student_prolific "Student status (Prolific)"
label var party_political_prolific "Political affilation (Prolific)"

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
drop survey_part
