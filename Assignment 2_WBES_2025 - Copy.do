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

/*d30b: Are customs and trade regulations No Obstacle, a Minor Obstacle, a Moderate obstacle, a Major Obstacle, or a Very Severe Obstacle to the current operations of this establishment?

0 No obstacle
1 Minor Obstacle
2 Moderate Obstacle
3 Major Obstacle
4 Very Severe Obstacle
-9 Don't know
-7 Does not apply
*/

gen customs = d30b
replace customs = 100 if customs == 0
replace customs = 75 if customs == 1
replace customs = 50 if customs == 2
replace customs = 25 if customs == 3
replace customs = 0 if customs == 4
replace customs = . if customs == -9 | customs == -7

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

****Time:
hist year
gen time=0 if year<=2009
replace time=1 if year>=2010 &year<=2015
replace time=2 if year>=2016&year!=.

*My reform in starts and ends in 2010
*Reform: judicial reform
*time=0: pre
*time=1: Before
*time=2: After

***Graph to determine buckets
collapse (mean) customs, by(Treatment time)

graph twoway (scatter customs time if Treatment==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter customs time if Treatment==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of Latin America") position(6)) xlabel(0 "2006" 1 "2010" 2 "2017") ylabel(60 "60" 80 "80") title("Ease of Customs and Transport") xtitle("") ytitle("") xline(1)

clear

use "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_2\Data\WBES_Clean.dta"

***Create buckets
gen post=1 if year>=2016&year!=.
replace post=0 if post==.

gen pre=1 if year<=2009
replace pre=0 if pre==.

gen Treatment_Post=1 if Treatment==1&post==1
replace Treatment_Post=0 if Treatment_Post==.

gen Treatment_Pre=1 if Treatment==1&pre==1
replace Treatment_Pre=0 if Treatment_Pre==.

***DID Regression:
reg customs Treatment post Treatment_Post pre Treatment_Pre

*Additional stats
sum customs if Treatment==1&post==0&pre==0
estadd scalar Mean=r(mean)
estadd scalar SD=r(sd)

*Create labels for esttab
label variable post "Post"
label variable Treatment_Post "Treatment * Post"
label variable Treatment_Pre "Treatment * Pre"
label variable pre "Pre"

*I don't know why but esttab would only work with a '.' here
esttab . using "C:/Users/ellab/OneDrive/Desktop/ECON_634/Assignment_2/Results/WBES_regression.csv", replace ///
    mtitles("Customs") star(* 0.10 ** 0.05 *** 0.01) ///
    stats(Mean SD, label("Mean" "SD")) ///
    label 

***PART 4: Improving the Control Group***

**Better Control Group 1: Choosing countries with similar export intensity from 1999-2009 (Sourced from slide 6 of https://www.hbs.edu/ris/Publication%20Files/2010-1112_Peru_CADE_Porter_43130637-f2e0-44bb-bf0a-ed5dd2e26e44.pdf)
gen Treatment2=1 if countryname=="Peru"
foreach c in "Argentina2006" "Argentina2010" "Argentina2017" ///
"Brazil2009" "India2014" "India2022" ///
"China2012" "China2024" "Colombia2006" "Colombia2010" "Colombia2017" "Colombia2023" "Guatemala2006" "Guatemala2010" "Guatemala2017" ///
"Uruguay2006" "Uruguay2010" ///
"Uruguay2017" "Uruguay2024" {
    replace Treatment2 = 0 if country == "`c'"
}

****Time:
gen time=0 if year<=2009
replace time=1 if year>=2010 &year<=2015
replace time=2 if year>=2016&year!=.

*My reform in starts and ends in 2010
*Reform: judicial reform
*time=0: pre
*time=1: Before
*time=2: After

preserve
collapse (mean) customs, by(Treatment2 time)

graph twoway (scatter customs time if Treatment2==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter customs time if Treatment2==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Nations with similar export intensity") position(6)) xlabel(0 "2006" 1 "2010" 2 "2017") ylabel(60 "60" 80 "80") title("Ease of Customs and Transport") xtitle("") ytitle("") xline(1)

restore
 
*Create buckets
gen post2=1 if year>=2016&year!=.
replace post2=0 if post2==.

gen pre2=1 if year<=2009
replace pre2=0 if pre2==.

gen Treatment2_Post=1 if Treatment2==1&post2==1
replace Treatment2_Post=0 if Treatment2_Post==.

gen Treatment2_Pre=1 if Treatment2==1&pre2==1
replace Treatment2_Pre=0 if Treatment2_Pre==.

*Regression
reg customs Treatment2 post2 Treatment2_Post pre2 Treatment2_Pre

**Better Control Group 2: Rest of the world

*Create treatment group
gen Treatment3=1 if countryname=="Peru"

*Create control group	
foreach c in "Albania2007" "Albania2013" "Albania2019" "Argentina2006" "Argentina2010" "Argentina2017" ///
"Armenia2009" "Armenia2013" "Armenia2020" "Armenia2024" "Azerbaijan2009" "Azerbaijan2013" "Azerbaijan2019" "Azerbaijan2024" ///
"Bangladesh2007" "Bangladesh2013" "Bangladesh2022" "Bulgaria2007" "Bulgaria2009" "Bulgaria2013" "Bulgaria2019" "Bulgaria2023" ///
"Bosnia and Herzegovina2009" "Bosnia and Herzegovina2013" "Bosnia and Herzegovina2019" "Bosnia and Herzegovina2023" ///
"Belarus2008" "Belarus2013" "Belarus2018" "Bolivia2006" "Bolivia2010" "Bolivia2017" "Brazil2009" "Canada2024" ///
"Chile2006" "Chile2010" "China2012" "China2024" "Colombia2006" "Colombia2010" "Colombia2017" "Colombia2023" ///
"Cyprus2019" "Cyprus2024" "Czechia2009" "Czechia2013" "Czechia2019" "Czechia2024" ///
"Ecuador2006" "Ecuador2010" "Ecuador2017" "Ecuador2024" "Egypt2013" "Egypt2016" "Egypt2020" ///
"Estonia2009" "Estonia2013" "Estonia2019" "Estonia2023" "Ethiopia2011" "Ethiopia2015" "Finland2020" "France2021" ///
"United Kingdom2024" "Georgia2008" "Georgia2013" "Georgia2019" "Georgia2023" ///
"Ghana2007" "Ghana2013" "Ghana2023" "Greece2018" "Greece2023" "Guatemala2006" "Guatemala2010" "Guatemala2017" ///
"Hong Kong SAR China2023" "Croatia2007" "Croatia2013" "Croatia2019" "Croatia2023" ///
"Hungary2009" "Hungary2013" "Hungary2019" "Hungary2023" "Indonesia2009" "Indonesia2015" "Indonesia2023" ///
"India2014" "India2022" "Iraq2011" "Iraq2022" "Israel2013" "Israel2024" "Italy2019" "Italy2024" ///
"Jordan2013" "Jordan2019" "Jordan2024" "Kazakhstan2009" "Kazakhstan2013" "Kazakhstan2019" "Kazakhstan2024" ///
"Kenya2007" "Kenya2013" "Kenya2018" "Kyrgyz Republic2009" "Kyrgyz Republic2013" "Kyrgyz Republic2019" "Kyrgyz Republic2023" ///
"Korea Republic2024" "Lebanon2013" "Lebanon2019" "Lithuania2009" "Lithuania2013" "Lithuania2019" "Latvia2009" ///
"Latvia2013" "Latvia2019" "Latvia2024" "Morocco2013" "Morocco2019" "Morocco2023" "Moldova2009" "Moldova2013" "Moldova2019" ///
"Moldova2024" "Mexico2006" "Mexico2010" "Mexico2023" "North Macedonia2009" "North Macedonia2013" "North Macedonia2019" ///
"North Macedonia2023" "Mali2007" "Mali2010" "Mali2016" "Mali2024" "Myanmar2014" "Myanmar2016" "Montenegro2009" ///
"Montenegro2013" "Montenegro2019" "Montenegro2023" "Mongolia2009" "Mongolia2013" "Mongolia2019" "Malaysia2015" ///
"Malaysia2019" "Malaysia2024" "Nigeria2007" "Nigeria2014" "Nigeria2025" "Nicaragua2006" "Nicaragua2010" "Nicaragua2016" ///
"Netherlands2020" "Pakistan2007" "Pakistan2013" "Pakistan2022" "Peru2006" "Peru2010" "Peru2017" "Peru2023" ///
"Philippines2009" "Philippines2015" "Philippines2023" "Poland2009" "Poland2013" "Poland2019" "Poland2025" ///
"Romania2009" "Romania2013" "Romania2019" "Romania2023" "Russia2009" "Russia2012" "Russia2019" "Rwanda2006" ///
"Rwanda2011" "Rwanda2019" "Rwanda2023" "Saudi Arabia2022" "Singapore2023" "ElSalvador2006" "ElSalvador2010" ///
"ElSalvador2016" "ElSalvador2023" "Serbia2009" "Serbia2013" "Serbia2019" "Serbia2024" ///
"Slovak Republic2009" "Slovak Republic2013" "Slovak Republic2019" "Slovak Republic2023" "Slovenia2009" "Slovenia2013" ///
"Slovenia2019" "Slovenia2024" "Sweden2014" "Sweden2020" "Sweden2024" "Thailand2016" "Tajikistan2008" "Tajikistan2013" ///
"Tajikistan2019" "Tajikistan2024" "Trinidad and Tobago2010" "Trinidad and Tobago2025" "Tunisia2013" "Tunisia2020" ///
"Tunisia2024" "Turkiye2008" "Turkiye2013" "Turkiye2019" "Turkiye2024" "Taiwan China2024" "Tanzania2006" "Tanzania2013" ///
"Tanzania2023" "Uganda2006" "Uganda2013" "Ukraine2008" "Ukraine2013" "Ukraine2019" "Uruguay2006" "Uruguay2010" ///
"Uruguay2017" "Uruguay2024" "Uzbekistan2008" "Uzbekistan2013" "Uzbekistan2019" "Uzbekistan2024" ///
"Venezuela2006" "Venezuela2010" "Viet Nam2009" "Viet Nam2015" "Viet Nam2023" "Yemen2010" "Yemen2013" "SouthAfrica2007" ///
"SouthAfrica2020" "Zambia2007" "Zambia2013" "Zambia2019" "Zimbabwe2011" "Zimbabwe2016" {
    replace Treatment3 = 0 if country == "`c'"
}

preserve
collapse (mean) customs, by(Treatment3 time)

graph twoway (scatter customs time if Treatment3==1, connect(direct) lcolor(red) lwidth(thick) msymbol(O) mcolor(red) msize(large)) ///
 (scatter customs time if Treatment3==0, connect(direct) lcolor(blue) lwidth(thick) msymbol(O) mcolor(blue) msize(large)), legend(order(1 2) label(1 "Peru") label(2 "Rest of the World") position(6)) xlabel(0 "2006" 1 "2010" 2 "2017") ylabel(60 "60" 80 "80") title("Ease of Customs and Transport") xtitle("") ytitle("") xline(1)

restore
 
*Create buckets
gen post3=1 if year>=2016&year!=.
replace post3=0 if post3==.

gen pre3=1 if year<=2009
replace pre3=0 if pre3==.

gen Treatment3_Post=1 if Treatment3==1&post3==1
replace Treatment2_Post=0 if Treatment3_Post==.

gen Treatment3_Pre=1 if Treatment2==1&pre3==1
replace Treatment3_Pre=0 if Treatment3_Pre==.

*Regression
reg customs Treatment3 post3 Treatment3_Post pre3 Treatment3_Pre