/*******************************************************************************

Name: Ella Brett-Turner
Title: Assignment 2
Class: ECON 634 WVS
Date: November 29, 2025

*******************************************************************************/

clear

cap cd "/Users/matthieuchemin/Library/CloudStorage/Dropbox/teaching/ECON634/"
cap cd "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_2\Data\World Values Survey Longitudinal"

use "WVS_Time_Series_1981-2022_stata_v5_0.dta"

tab S002VS if COUNTRY_ALPHA=="PER"
browse A001 S002VS if COUNTRY_ALPHA=="PER"

generate Treatment=1 if COUNTRY_ALPHA=="PER"
*replace Treatment=0 if COUNTRY_ALPHA=="ALB"|COUNTRY_ALPHA=="ARG"
*Control group: only using countries which appear in both WVS and WBES datasets
foreach c in "ARG" "BOL" "BRA" "CHL" "ECU" "GTM" "MEX" "MKD" "SLV" "URY" "VEN" {
	replace Treatment = 0 if COUNTRY_ALPHA == "`c'"
	}

***PART 1: Multiple Question Variable***

*deal with negative values!!!!
gen career_choice = 100 if X036E != V097EF
replace career_choice = 0 if X036E == V097EF

***PART 2: Single Question Variables***

*Rename the variables with descriptive names
rename (F114B E268 H008_03 E069_11 E069_17 E069_07 E069_04 E264 E069_64 E265_07) (property legal medicine gov judges parliament press voted fair_elections pluralism)

*Create a local macro of the variables with options 1-4 (good to bad) 
local WVS_raw gov judges parliament press voted fair_elections 

*Use a for loop to recode variables
foreach var of local WVS_raw {
	
	replace `var'=100 if `var'==1
	replace `var'=66.6 if `var'==2
	replace `var'=33.3 if `var'==3
	replace `var'=0 if `var'==4
}

*Create a local macro of the variables with options 1-4 (bad to good) 
local WVS_raw2 medicine legal pluralism 

*Use a for loop to recode variables
foreach var of local WVS_raw2 {
	
	replace `var'=100 if `var'==4
	replace `var'=66.6 if `var'==3
	replace `var'=33.3 if `var'==2
	replace `var'=0 if `var'==1
}

*Recode variable with options 1-10 (good to bad) (property rights)
replace property = 100 if property == 1
replace property = 88.9 if property == 2
replace property = 77.8 if property == 3
replace property = 66.7 if property == 4
replace property = 55.6 if property == 5
replace property = 44.4 if property == 6
replace property = 33.3 if property == 7
replace property = 22.2 if property == 8
replace property = 11.1 if property == 9
replace property = 0 if property == 10

***PART 3: Create a Table explaining the definition of each Variable***

/*Q179/E114B: Indicate with a score from 1-10 whether stealing property is never justifiable (1) to always justifiable (10).*/
label var property "Property rights: Index indicating whether or not population believes stealing property can be justified"

/*Q116/E268: How many civil service providers do you believe are involved in corruption?
	1 None
	2 Few
	3 Most
	4 All*/
label var legal "Legal system: Index of perceived corruption of civil service providers, proxy for unbiased legal system"

/* Q53/H008_03: In the past 12 months, how often have you or your family gone without medicine or medical treatment that you needed?
	1 Often
	2 Sometimes
	3 Rarely
	4 Never */
label var medicine "Public services: Index indicating how often a responden tor family has gone without medicine or medical treatment in the past 12 months, proxy for provision of public services"

*Create a variable indicating career choice.
/* Q281/X036E: To which of the following occupational groups do you belong?
   Q283/V097EF: To which of the following occupational groups did your father belong?
   
A higher percentage of respondents who choose different careers from their family suggests a higher degree of career choice, since societies with limited choice will be more likely to delegate careers based on nepotism.*/

label var career_choice "Career choice: Percentage of respondents who are in the same career as their father. Proxy for career choice."

/*Q71/E069_11: How much confidence do you have in the government?
	1 A great deal 
	2 Quite a lot
	3 Not very much
	4 None */
label var gov "Centralized state: Index indicating degree of confidence in the government"

/*Q70/E069_17: How much confidence do you have in the courts?
	1 A great deal 
	2 Quite a lot
	3 Not very much
	4 None */
label var judges "Courts: Index indicating degree of confidence in the judiciary, proxy for checks and balances"

/*Q73/E069_07: How much confidence do you have in parliament?
	1 A great deal 
	2 Quite a lot
	3 Not very much
	4 None */
label var parliament "Legislative assembly: Index indicating degree of confidence in parliament"

/*Q76/E069_04: How much confidence do you have in the press?
	1 A great deal 
	2 Quite a lot
	3 Not very much
	4 None */
label var press "Free press: Index indicating degree of confidence freedom of press"

/*Q222/E264: When national elections take place, do you vote always, usually, or never?
	1 Always
	2 Usually
	3 Never
	4 Not allowed to vote */
label var voted "Civil society: Index indicating degree of voter participation, proxy for civil society"

/*Q76/E069_64: How much confidence do you have in elections?
	1 A great deal 
	2 Quite a lot
	3 Not very much
	4 None */
label var fair_elections "Fair elections: Index indicating degree of confidence in elections"

/*Q230/E265_07: How often do rich people buy elections?
	1 Very often
	2 Fairly often
	3 Not often
	4 Not at all often */
label var pluralism "Pluralism: ability of powerful elite (the rich) to influence political elections"

***PART 4: Export to CSV***

**Political Institutions (Question 7)***
*Export mean of scaled variables for Treatment (USA) to a csv
eststo Treatment: estpost summarize parliament judges press voted fair_elections gov pluralism if Treatment==1

*Export mean of scaled variables for Control group to a csv
eststo Control: estpost summarize parliament judges press voted fair_elections gov pluralism if Treatment==0

*Save the csv. Add a title, remove decimals.
esttab Treatment Control using "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_1\Results\assignment_1_political.csv", csv plain cells("mean(label(Mean) fmt(0))") mtitles("USA" "Rest of the World") noobs replace label 

**Economic Institutions (Question 8)**
*Export mean of scaled variables for Treatment (USA) to a csv if Treatment==1

*Export mean of scaled variables for Control group to a csv
eststo Control: estpost summarize property career_choice medicine legal if Treatment==0

*Save the csv. Add a title, remove decimals.
esttab Treatment Control using "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_1\Results\assignment_1_economic.csv", csv plain cells("mean(label(Mean) fmt(0))") mtitles("USA" "Rest of the World") noobs replace label

*Save updated data in a different location to preserve original.
save "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_1\Data\World Values Survey Longitudinal/clean_data.dta", replace

summarize property career_choice medicine legal parliament judges press voted fair_elections gov pluralism if COUNTRY_ALPHA == "PER"

****Graphs
*Collapse all variables
collapse property career_choice medicine legal parliament judges press voted fair_elections gov pluralism, by(Treatment S002VS)

*property
graph twoway (scatter property S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) /// 
(scatter property S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Secure Property Rights") xtitle("") ytitle("") xline(6) text(30 3000 "The dotted line shows the 2010 implementation of Peru's Program to Enhance Productivity and Competitiveness I.", placement(se) color(red) size(medium))

graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/property.jpg", as(jpg) replace

*career_choice
graph twoway (scatter career_choice S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter career_choice S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Individual Ability to Choose Career") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/career_choice.jpg", as(jpg) replace

*medicine
graph twoway (scatter medicine S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter medicine S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Access to Medical Care") xtitle("") ytitle("") xline(6)

 graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/medicine.jpg", as(jpg) replace

*legal
graph twoway (scatter legal S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter legal S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Legal System") xtitle("") ytitle("") xline(6)

graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/legal.jpg", as(jpg) replace

*parliament
graph twoway (scatter parliament S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter parliament S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Parliament") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/parliament.jpg", as(jpg) replace

*judges
graph twoway (scatter judges S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter judges S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Courts") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/judges.jpg", as(jpg) replace

*press
graph twoway (scatter press S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter press S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Free Press") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/press.jpg", as(jpg) replace

*voted
graph twoway (scatter voted S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter voted S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Voter Participation Index (Not Percentiles)") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/voted.jpg", as(jpg) replace

*fair_elections
graph twoway (scatter fair_elections S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter fair_elections S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Elections") xtitle("") ytitle("") xline(6)

graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/fair_elections.jpg", as(jpg) replace

*gov
graph twoway (scatter gov S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter gov S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Confidence in Government") xtitle("") ytitle("") xline(6)
 
graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/gov.jpg", as(jpg) replace

*pluralism
graph twoway (scatter pluralism S002VS if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter pluralism S002VS if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(1 "1981-1984" 2 "1989-1993" 3 "1994-1998" 4 "1999-2004" 5 "2005-2009" 6 "2010-2014" 7 "2017-2022") ylabel(50 "50" 70 "70") title("Pluralistic Society Index") xtitle("") ytitle("") xline(6)

graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/pluralism.jpg", as(jpg) replace

clear

***PART 3: Regressions***

clear
use "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_1\Data\World Values Survey Longitudinal/clean_data.dta"

*New time variables
gen pre=1 if S002VS<=6
replace pre=0 if pre==.

*Define post period as 2017 and later (slight change due to S002VS coding)
gen post=1 if S002VS>=7&S002VS!=.
replace post=0 if S002VS<=7

gen Treatment_Post=1 if Treatment==1&post==1
replace Treatment_Post=0 if Treatment_Post==.

gen Treatment_Pre=1 if Treatment==1&pre==1
replace Treatment_Pre=0 if Treatment_Pre==.

*Regressions for every institution variable
reg property Treatment post Treatment_Post pre Treatment_Pre
reg career_choice Treatment post Treatment_Post pre Treatment_Pre
reg medicine Treatment post Treatment_Post pre Treatment_Pre
reg legal Treatment post Treatment_Post pre Treatment_Pre
reg parliament Treatment post Treatment_Post pre Treatment_Pre
reg judges Treatment post Treatment_Post pre Treatment_Pre
reg press Treatment post Treatment_Post pre Treatment_Pre
reg voted Treatment post Treatment_Post pre Treatment_Pre
reg fair_elections Treatment post Treatment_Post pre Treatment_Pre
reg gov Treatment post Treatment_Post pre Treatment_Pre
reg pluralism Treatment post Treatment_Post pre Treatment_Pre

