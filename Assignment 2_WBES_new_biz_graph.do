/*******************************************************************************

Name: Ella Brett-Turner
Title: Assignment 2 WBESa
Class: ECON 634
Date: November 29, 2025

Note: I use this do-file to make the new business graph for Question 6. 
The main WBES do-file was getting very long.

*******************************************************************************/


clear
*use "/Users/matthieuchemin/Library/CloudStorage/Dropbox/teaching/ECON634/Data/WBES/New_Comprehensive_October_6_2025.dta"

use "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_2\Data\New_Comprehensive_October_6_2025.dta"

/*
Peru2006 |        632        0.25       68.96
Peru2010 |      1,000        0.39       69.35
Peru2017 |      1,003        0.40       69.75
Peru2023 |        987        0.39       70.14
*/

****Create a country variable:
gen temp=length(country)
gen temp2=temp-4
gen countryname=substr(country,1,temp2)
gen year=substr(country,temp2+1,4)
destring year, replace

drop temp temp2

****Treatment:
gen Treatment=1 if countryname=="Peru"
replace Treatment=0 if Treatment==.
foreach c in "Argentina2006" "Argentina2010" "Argentina2017" ///
"Bolivia2006" "Bolivia2010" "Bolivia2017" "Brazil2009" ///
"Chile2006" "Chile2010" "Colombia2006" "Colombia2010" "Colombia2017" "Colombia2023" "Ecuador2006" "Ecuador2010" "Ecuador2017" "Ecuador2024" "Guatemala2006" "Guatemala2010" "Guatemala2017" ///
"Mexico2006" "Mexico2010" "Mexico2023" "ElSalvador2006" "ElSalvador2010" "ElSalvador2016" "ElSalvador2023" ///
"Uruguay2006" "Uruguay2010" ///
"Uruguay2017" "Uruguay2024" "Venezuela2006" "Venezuela2010" {
    replace Treatment = 0 if country == "`c'"
}

***PART 1: Recoding variables***

/*k17: What was the main reason why this establishment did not apply for any line of credit or loan? 

1 No need for a loan - establishment had enough capital
2 Application procedures were complex
3 Interest rates were not favorable
4 Collateral requirements were too high
5 Size of loan and maturity were insufficient
6 Did not think it would be approved
*/

tab k17

*Will code as indicator: 0 = needed loan, did not apply; 100 = did not need loan
gen new_biz = 0 if k17 == 2 | k17 == 3 | k17 == 4 | k17 == 5 | k17 == 6
replace new_biz = 100 if k17 == 1

save "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_2\Data\WBES_Clean.dta", replace

***PART 2: Difference in Differences Graph***

*Graph to determine buckets
hist year

*Create buckets based on histogram for DID graph
gen time=0 if year<=2009
replace time=1 if year>=2010 &year<=2015
replace time=2 if year>=2016&year!=.

*My reform in starts and ends in 2010
*Reform: judicial reform
*time=0: pre
*time=1: Before
*time=2: After

**DID Graph (not) showing parallel trends

*Collapse data
collapse (mean) new_biz, by(Treatment time)

*Graph including title and labels
graph twoway (scatter new_biz time if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter new_biz time if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(0 "2006" 1 "2010" 2 "2023") ylabel(60 "60" 80 "80") title("Ease of Establishing a New Business") xtitle("") ytitle("") xline(1) 

graph export "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/new_biz.jpg", as(jpg) replace