/*******************************************************************************

Name: Ella Brett-Turner
Title: Assignment 2
Class: ECON 634
Date: November 29, 2025

*******************************************************************************/

clear

*cap cd "/Users/matthieuchemin/Library/CloudStorage/Dropbox/teaching/ECON634/"
cap cd "C:\Users\ellab\OneDrive\Desktop\ECON_634\Assignment_2"

***SECTION 1: Download and Clean Data***

insheet using "Data/peru_iati.csv"

*Drop unnecessary variables
keep iati_identifier reporting_org_narrative title_narrative recipient_country_code recipient_country_narrative sector_code transaction_transaction_type_cod transaction_transaction_date_iso transaction_value transaction_value_currency 

save "Data/peru_clean.dta", replace
use "Data/peru_clean.dta"
sort iati_identifier
sort transaction_transaction_type_cod

*Destring a string variable
destring transaction_transaction_type_cod, force replace

gen temp=transaction_value if transaction_transaction_type_cod==3|transaction_transaction_type_cod==4

egen budget=sum(temp), by(iati_identifier)

*Replace currencies
*API key
*local apikey "https://api.fiscaldata.treasury.gov/services/api/fiscal_service/v1/accounting/od/rates_of_exchange"

replace budget=budget*0.76 if transaction_value_currency=="CAD"
replace transaction_value_currency="USD" if transaction_value_currency=="CAD"
replace transaction_value_currency="USD" if transaction_value_currency==""
replace budget = budget * 0.00071 if transaction_value_currency == "ARS"
replace transaction_value_currency = "USD" if transaction_value_currency == "ARS"

replace budget = budget * 0.65 if transaction_value_currency == "AUD"
replace transaction_value_currency = "USD" if transaction_value_currency == "AUD"

replace budget = budget * 1.24 if transaction_value_currency == "CHF"
replace transaction_value_currency = "USD" if transaction_value_currency == "CHF"

replace budget = budget * 0.00027 if transaction_value_currency == "COP"
replace transaction_value_currency = "USD" if transaction_value_currency == "COP"

replace budget = budget * 0.0020 if transaction_value_currency == "CRC"
replace transaction_value_currency = "USD" if transaction_value_currency == "CRC"

replace budget = budget * 0.048 if transaction_value_currency == "CZK"
replace transaction_value_currency = "USD" if transaction_value_currency == "CZK"

replace budget = budget * 0.15 if transaction_value_currency == "DKK"
replace transaction_value_currency = "USD" if transaction_value_currency == "DKK"

replace budget = budget * 1.15 if transaction_value_currency == "EUR"
replace transaction_value_currency = "USD" if transaction_value_currency == "EUR"

replace budget = budget * 1.31 if transaction_value_currency == "GBP"
replace transaction_value_currency = "USD" if transaction_value_currency == "GBP"

replace budget = budget * 0.011 if transaction_value_currency == "INR"
replace transaction_value_currency = "USD" if transaction_value_currency == "INR"

replace budget = budget * 0.0079 if transaction_value_currency == "ISK"
replace transaction_value_currency = "USD" if transaction_value_currency == "ISK"

replace budget = budget * 0.0064 if transaction_value_currency == "JPY"
replace transaction_value_currency = "USD" if transaction_value_currency == "JPY"

replace budget = budget * 0.00068 if transaction_value_currency == "KRW"
replace transaction_value_currency = "USD" if transaction_value_currency == "KRW"

replace budget = budget * 0.098 if transaction_value_currency == "NOK"
replace transaction_value_currency = "USD" if transaction_value_currency == "NOK"

replace budget = budget * 0.56 if transaction_value_currency == "NZD"
replace transaction_value_currency = "USD" if transaction_value_currency == "NZD"

replace budget = budget * 0.3 if transaction_value_currency == "PEN"
replace transaction_value_currency = "USD" if transaction_value_currency == "PEN"

replace budget = budget * 0.27 if transaction_value_currency == "PLN"
replace transaction_value_currency = "USD" if transaction_value_currency == "PLN"

replace budget = budget * 0.10 if transaction_value_currency == "SEK"
replace transaction_value_currency = "USD" if transaction_value_currency == "SEK"

replace budget = budget * 0.031 if transaction_value_currency == "THB"
replace transaction_value_currency = "USD" if transaction_value_currency == "THB"

replace budget = budget * 1.42 if transaction_value_currency == "XDR"
replace transaction_value_currency = "USD" if transaction_value_currency == "XDR"

* Catch missing currency codes
replace transaction_value_currency = "USD" if transaction_value_currency == ""

*In million $:
replace budget=budget/1000000

drop temp

*Get the start dates and end dates:
browse transaction_transaction_date_iso
gen temp=substr(transaction_transaction_date_iso,1,4)
destring temp, replace
egen start_year=min(temp), by(iati_identifier)
egen end_year=max(temp), by(iati_identifier)
drop temp

*keep one line per project
sort iati_identifier
keep if iati_identifier!=iati_identifier[_n-1]

drop transaction_transaction_type_cod transaction_transaction_date_iso transaction_value transaction_value_currency

gsort -budget

export excel "Data/peru_clean.xls", firstrow(varlabels) locale(C) replace

exit

*Selected policy: XI-IATI-IADB-PE-L1076	Inter-American Development Bank	Program to Enhance Productivity and Competitiveness I,Programa para la Mejora de la Productividad y la Competitividad I	PE	Peru	PS,25010	50	2010	2010

/*The program's overall aim is to increase productivity and business competitiveness by improving the business environment, strengthening the institutions, policies and instruments for competitiveness, and support for productive development and innovation. The objective of this first operation is to support the implementation of business environment reforms initiated by the government and initiate the process of improving the institutional framework to support competitiveness, as well as diagnosis and consultation for new areas to support reform improving productivity and business competitiveness.*/






































