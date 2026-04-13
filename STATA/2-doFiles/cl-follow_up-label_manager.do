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
label var workerfemale "Worker's gender (=1 if female; =0 if male; =-1 if nonbinary)"
label var workerquarterbirth "Worker's quarter of birth"
label var workerfavecolor "Worker's favorite color"
label var workerfavebeverage "Worker's favorite beverage"
label var attncheck1 "Attention check Q1 response"
label var attncheck1success "Attention check Q1 success"
label var workerprior1 "Prior belief about worker (Q1)"
label var workerprior2 "Prior belief about worker (Q2)"
label var workerprior3 "Prior belief about worker (Q3)"
label var workerprior4 "Prior belief about worker (Q4)"
label var treatcompfirst "Treatment competition-first"
label var workerrank "Worker's Part 1 quartile"
label var workertophalf "Worker's Part 1 quartile in top half"
label var signaltype "Signal type received by manager"
label var signalprecise "Manager received precise signal"
label var signalvague "Manager received vague signal"
label var signalnone "Manager received no signal"
label var attncheck2 "Attention check Q2 response"
label var attncheck2success "Attention check Q2 success"
label var ctrl_errors_mgr_count_1 "# wrong attempts for control (Manager feedback, Q1)"
label var ctrl_errors_mgr_count "# wrong attempts for control (Manager feedback, total)"
label var feedbacktype "Feedback type sent by manager"
label var attncheckfemale "Attention check about worker's gender"
label var attncheckquarterbirth "Attention check about worker's quarter of birth"
label var attncheckfavebeverage "Attention check about worker's favorite beverage"
label var attncheckfavecolor "Attention check about worker's favorite color"
label var attnchecktreatcompfirst "Attention check about treatment manipulation"
label var attncheckdemoscore "Incentivized attention check questions score"
label var survey_part "N/A"
label var comments_general "Comments about experiment"
label var comments_unclear "Comments about clarity of instructions"
label var clarity_instructions "Whether general instructions are clear"
label var clarity_earnings "Whether instructions about how earnings are determined are clear"
label var beliefworkercomp "Belief about worker's competition choice"
label var studyid "Study ID"
label var sessioncode "Session Code"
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

label var fbk_transparent "Transparency"
label var fbk_discretion "Discretion"
label var fbk_duty "Duty"
label var fbk_resp_averse "Responsibility averse"
label var fbk_regret "Regret"
label var fbk_ego "Ego"
label var fbk_motivation "Motivation"
label var fbk_emotions "Emotions"
label var fbk_self_image "Self-image"
label var fbk_comparison "Comparison"
label var fbk_instrumentality "Instrumentality"
label var fbk_ambiguity "Ambiguity"
label var fbk_random "Random"
label var fbk_mistake "Mistake"
label var fbk_other "Other"
label var fbk_other_text "Other (text)"
label var fbk_question_order "Order of factors"

label var norm_hide_rank1 "% other mangers hiding Rank 1"
label var norm_vague_rank1 "% other mangers being vague for Rank 1"
label var norm_show_rank1 "% other mangers revealing Rank 1"
label var norm_hide_rank2 "% other mangers hiding Rank 2"
label var norm_vague_rank2 "% other mangers being vague for Rank 2"
label var norm_show_rank2 "% other mangers revealing Rank 2"

label var honesty "Measure of honesty"
label var empathy "Measure of empathy"
label var control "Measure of desire for control"
label var jealousy "Measure of jealousy"
label var altruism "Measure of altruism"


** drop variables

drop tournament_rate
drop belief_payment
drop time_limit
drop choices_q1_shuffled
drop choices_q2_shuffled
drop choices_q3_shuffled
drop error_questions
drop expiry
drop survey_part
