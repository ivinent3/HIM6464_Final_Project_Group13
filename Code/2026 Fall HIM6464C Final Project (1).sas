/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/*************************************************************************/

/* Name(s):Iphanise Vincent, Patrina Thomas 
/* Group #: Group 13
/* GitHub URL: https://github.com/ivinent3/HIM6464_Final_Project_Group13
/* Research Question: What factors are associated with missed screening opportunities, and do differences occur amongst rural and urban patients who differ between age, ethnicity, or reminder notification status?

/*************************************************************************/
/* LIBNAME STATEMENT                                                     */
/*************************************************************************/

libname final "/home/u64624716/sasuser.v94/HIM6464C";

/*************************************************************************/
/* ODS HTML SETUP                                                       */
/*************************************************************************/

ods html path="/home/u64624716/sasuser.v94/HIM6464C"
    file="Final_Project.html"
    style=htmlblue;
    
title;
footnote;

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                         */
/*************************************************************************/

ods text = "
^{style [fontweight=bold fontsize=14pt] Research Question}

What factors are associated with missed breast cancer screening opportunities, and do differences occur amongst rural and urban patients who differ between age, ethnicity, or reminder notification status?

Hypothesis:
Missed breast cancer screening rates are higher among rural and older patients. 
";

/*************************************************************************/
/* PART 2: ANALYSIS	                                                     */
/*************************************************************************/
/* Create HTML report */
ods graphics on;

ods html path="/home/u64624716/sasuser.v94/HIM6464C"
    file="Final_Project.html"
    style=htmlblue;



ods text = "
The dataset was reviewed to assess data completeness, variable consistency, and overall data quality prior to analysis. Variables included patient residence (rural or urban), age group, race/ethnicity, reminder notification status, and missed screening opportunity status.

Data preparation involved verifying variable values, applying descriptive labels, and assigning user-defined formats to improve interpretation of results. Categories for age, race/ethnicity, residence, and reminder status were reviewed and standardized. No duplicate records were identified. Missing values were evaluated and excluded from analyses when necessary.
";




proc format;

    /* Age Categories */
    value agefmt
        low - 39 = 'Under 40'
        40 - 49  = '40-49'
        50 - 64  = '50-64'
        65 - high = '65+';

    /* Race/Ethnicity */
    value $racefmt
        'White'    = 'White'
        'Black'    = 'Black'
        'Hispanic' = 'Hispanic'
        'Asian'    = 'Asian'
        other      = 'Other';

    /* Rural/Urban */
    value $ruralfmt
        'Rural' = 'Rural'
        'Urban' = 'Urban';

    /* Reminder Sent */
    value $remfmt
        'Yes' = 'Yes'
        'No'  = 'No';

run;




/*************************************************************************/
/* TABLE 1: DESCRIPTIVE ANALYSIS                                        */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc freq data=final.final;
    tables Race_Ethnicity
           Rural_Urban
           Reminder_Sent
           Missed_Screening_Opportunity / missing;
run;


/*************************************************************************/
/* GRAPH 1                                                              */
/*************************************************************************/

title1 "Figure 1. Missed Screening Opportunities by Geographic Location";

proc sgplot data=final.final;
   vbar Rural_Urban / group=Missed_Screening_Opportunity groupdisplay=cluster;
run;


/*************************************************************************/
/* GRAPH 2                                                              */
/*************************************************************************/


title2 "Figure 2. Missed Screening Opportunities by Reminder Notification Status";

proc freq data=final.final noprint;
   tables Reminder_Sent*Missed_Screening_Opportunity / out=freqdata2;
run;

proc sgplot data=freqdata2;
   vbar Reminder_Sent /
      response=COUNT
      stat=sum
      group=Missed_Screening_Opportunity
      groupdisplay=cluster;

   xaxis label="Reminder Notification Status";
   yaxis label="Number of Patients";
run;


/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                            */
/*************************************************************************/

title1 "Crude Logistic Regression: Rural vs Urban Patients";

proc logistic data=final.final descending;
   class Rural_Urban (ref='Urban') / param=ref;
   model Missed_Screening_Opportunity = Rural_Urban;
run;

title2 "Crude Logistic Regression: Reminder Notification Status";

proc logistic data=final.final descending;
   class Reminder_Sent (ref='No') / param=ref;
   model Missed_Screening_Opportunity = Reminder_Sent;
run;

title3 "Crude Logistic Regression: Age";

proc logistic data=final.final descending;
   model Missed_Screening_Opportunity = Age;
run;


title4 "Crude Logistic Regression: Race/Ethnicity";

proc logistic data=final.final descending;
   class Race_Ethnicity (ref='White') / param=ref;
   model Missed_Screening_Opportunity = Race_Ethnicity;
run;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                         */
/*************************************************************************/

title1 "Adjusted Logistic Regression: Missed Screening Opportunities";

proc logistic data=final.final;
  class 
        Rural_Urban        (ref='Urban')
        Race_Ethnicity    (ref='White')
        Reminder_Sent   (ref='No') / param=ref;
model Missed_Screening_Opportunity(event='Yes') =
        Rural_Urban
        Race_Ethnicity
        Age
        Reminder_Sent;

run;

/*************************************************************************/
/* PART 3: EHR DATA VALIDITY                                         */
/*************************************************************************/

ods text = "
The variables in the dataset most likely to be captured in the EHR are age, patient ID, and clinic ID. Conversely, variables such as insurance, follow-up completion, and screening completion may be inaccurate or inconsistently documented. Variables not included in the dataset that would be important to breast cancer screening would be family history of breast cancer and previous mammogram appointments. When external healthcare encounters or follow-up information are missing, this can introduce bias by incorrectly marking patients as missing screenings when they received care from outside facilities. As a result, healthcare organizations cannot accurately represent the discrepancies among certain population populations. 
Inaccurate or inadequate EHR data can greatly affect an organization's quality report and patient safety. When prior mammograms are missing, healthcare providers cannot compare imaging results from prior appointments, heightened patient anxiety, increased callback rates, and increased healthcare costs for unnecessary, repeat imaging. In the Harvard case study, MacCready (2025) showcases the consequences of inadequate EHR information by using the example of a patient who experienced an 18-month delay of a breast cancer diagnosis due to a reporting error. This case in particular highlights how imperative it is to routinely evaluate EHR automations and validate EHR information. Overall, these findings highlight the potential disparities in breast cancer screening, however, the validity is dependent on the inaccurate or incomplete EHR data. Additional testing and validation must be completed in order to truly determine whether these disparities are reflective of the actual gaps among the population.  

";

/*************************************************************************/
/* PART 4: EXECUTIVE RECOMMENDATION                                  */
/*************************************************************************/

ods text = "
Include the following topics in the brief:
1.      Summary of Findings
Statement of the problem: The organization's quality reports indicate that breast cancer screening rates are below target and are inconsistent among patient populations. There are several barriers to breast cancer screening in rural communities, including limited access to healthcare facilities and extended travel time (Sprague et al., 2021). The Harvard case study also demonstrated how inaccurate EHR information can lead to possible patient harm (MacCready, 2025). With these findings in mind, our team was brought on to evaluate breast cancer screening rates and identify the barriers among both rural and urban patients to recommend strategies for improvement. 
Primary research question: What factors are associated with missed breast cancer screening opportunities, and do differences occur amongst rural and urban patients who differ between age, race/ethnicity, or reminder notification status?
Major findings from analysis: Out of 500 patients, 23.6% were documented to have missed screening opportunities. Between rural and urban patients, rural patients had higher missed screening opportunities at 29.4% than urban patients at 20.6%. Based on our adjusted logistic regression, rural patients are 64% more likely to experience missed screening opportunities. Variables such as reminder notification status, age, and race/ethnicity were not statistically relevant. 
Major limitations of the available EHR-derived data and how those limitations may affect interpretation of the findings: Incomplete follow-up data, missing external records from prior screenings, and inaccurate EHR data can affect the validity of these findings.

 2. Recommended Interventions
Intervention
Evidence Supporting Recommendation
Expected Benefit
Patient navigation programs
 Implementation would minimize travel time and allow seamless scheduling (Sprague et al., 2021)   
Improved follow-up and screening rates
Mobile imaging and treatment services
Identifying rural healthcare barriers such as travel distance and limited facilities would improve patient care (Sprague et al., 2021)   
Improved screening rates and patient accessibility 
Health Information Exchange (HIE) improvement
Allowing seamless integration of EHR from outside facilities would allow providers to see the full scope of patient history 
More reliable measurements and data accuracy





3.      Data Infrastructure Recommendations
Two improvements I would implement to improve organizational decision-making are creating a dashboard for tracking patient follow-ups and reminders and improving interoperability with external facilities. By creating a dashboard to track patient follow ups, the organization accurately identifies patients who require additional outreach as well as monitor the gaps among patient populations. The organization should focus on improving interoperability with external facilities because it would improve data completion, allow for more accurate patient records, and avoid unnecessary retesting and healthcare costs. 
4.      Measuring Success
Metric
Why It Matters
Desired Direction
Completion rate gap between rural and urban patients
Accurately measure if interventions have been successful within both populations.
Decrease
Missed screening opportunity rate
Measures the direct outcome of our analysis.
Decrease
External EHR record integration percentage
Reflects successful interoperability and successful integration, as well as improved data accuracy. 
Increase


5.      Final Recommendation
Based on our analysis and findings, we recommend leadership to invest resources in addressing the disparities among breast cancer screening rates, specifically within the rural population, by focusing on improving EHR data quality and focusing on screening accessibility. The adjusted logistic regression model showed that rural patients are 64% more likely to experience missed screening opportunities than urban patients after accounting for age, race/ethnicity, and reminder notification status. This supports a finding that Sprague et al. (2021) discussed, highlighting the geographic barrier rural patients experience and interventions such as mobile mammography services would be greatly beneficial to this population. In addition, the Harvard case study demonstrated how pivotal EHR data accuracy is and how it directly affects patient safety. By investing interoperability and data accuracy, this can improve patient safety and the organization's quality reporting. We advise leadership to monitor the recommended interventions over time to track effectiveness, as well as identifying new opportunities to continue improvement within the organization. 

";

/*************************************************************************/
/* PART 5: AI EVALUATION			                                     */
/*************************************************************************/

ods text = "
The AI Platform selected was CoPilot. The choice to use CoPilot was because it is the AI platform we found useful during the semester for past assignments. The output provided by Copilot was well structured and concise. The output highlighted the most important statistical findings from the analysis, including the rate of missed breast cancer screenings among rural and urban patients. Also, Copilot organized the information into sections making it easier for the intended audience to review.No inaccuracies were identified,the information received reflected those found in the analysis of that data and corresponded with the information obtained from the Harvard article. Overall the output was appropriate for the audience of the Chief Quality; it provided an analysis of the findings, including the statistical data for a clear and better understanding, and provided recommendations based on the results with reasoning.

";
/*************************************************************************/
/* CLOSE ODS                                                            */
/*************************************************************************/

ods html close;

