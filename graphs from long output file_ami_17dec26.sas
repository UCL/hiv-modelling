
***Program to produce graphs using averages across runs
***Use include statement in analysis program to read the code below in;

libname a "C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling";							* dont save on Dropbox;
libname b "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatravir\alimatravir_17Dec26_jenny\";

proc printto   ; *     log="C:\Users\Toshiba\Documents\My SAS Files\outcome model\unified program\log1";
proc freq data=b.l_alimatravir;table option;run;


%let year_start = 2020;		* start year for graphs;
%let year_end = 2078;		* end year for graphs;


data b;
set b.l_alimatravir;

	*Extra outputs;
	log_gender_r_newp  = log(gender_r_newp);
	loggender_r_newp = log(gender_r_newp+0.0001);

	logw15r = log(w15r+0.0001);
	logw25r = log(w25r+0.0001);
	logw35r = log(w35r+0.0001);
	logw45r = log(w45r+0.0001);
	logw55r = log(w55r+0.0001);
	logm15r = log(m15r+0.0001);
	logm25r = log(m25r+0.0001);
	logm35r = log(m35r+0.0001);
	logm45r = log(m45r+0.0001);
	logm55r = log(m55r+0.0001);

run;



proc sort data=b; by option cald run ;run;
proc freq data=b; table cald option;run;

*At the moment is the median across all runs by option;
*Note that we need the same number of simulations/runs from each dataset;
data b;set b;count_csim+1;by option cald ;if first.cald then count_csim=1;run;***counts the number of runs;
 ***number of runs - this is manually inputted in nfit in the macros below;

proc means max data=b;var count_csim cald;run;*137;
proc means max data=b;var count_csim cald;where option=0;run;*137;
proc means max data=b;var count_csim cald;where option=1;run;*137;

* save count_csim value as &nfit;
proc sql noprint;
	select min(n) into :nfit trimmed
	from (select option, max(count_csim) as n from b group by option);
quit;
%put NOTE: nfit = &nfit;


proc sort;by cald option ;run;

*INCLUDE ONLY STOCK VARIABLE AND VARIABLES THAT WE WANT TO GRAPH;
%let var =  
n_alive n_alive_w n_alive_m p_hard_reach 
n_hiv n_hiv1549_ n_hiv1564_ n_hiv1549w n_hiv1564w n_hiv1549m n_hiv1564m
gender_r_newp p_newp_ge1_ p_newp_ge5_ av_newp_ge1_ av_newp_ge1_non_sw p_newp_ge1_age1549_ p_m_newp_ge1_age1549_ p_w_newp_ge1_age1549_ p_1524_newp_ge1_ p_ep
prevalence1549_ prevalence1549m prevalence1549w prevalence15pl prevalence1524w prevalence1524m prevalence_sw prevalence_hiv_preg prevalence_vg1000_ prevalence_vg1000_1549_
n_infection n_infection_incl_mtct n_new_inf1549m n_new_inf1549w n_new_inf1549_ 
incidence1549_ incidence1549w incidence1549m incidence1564_ incidence1524_ incidence1524w incidence1524m incidence_sw
n_death n_death_hiv n_death_hiv_w n_death_hiv_m n_dead_hivrel_onart aids_death_rate death_rate_onart death_rate_hiv death_rate_hiv_w death_rate_hiv_m
n_give_birth_w_hiv p_w_giv_birth_this_per n_mtct n_birth_with_inf_child p_mtct_birth p_mtct_breastfeeding p_mtct
n_tested n_tested_m n_tested_w n_tested_sw p_tested p_tested_incl_self p_tested_past_year_1549m p_tested_past_year_1549w n_self_tested test_prop_positive
p_diag p_diag_w p_diag_m p_diag_sw prop_diag_infection_1yr
n_onart n_onart_w n_onart_m p_onart p_onart_w p_onart_m p_onart_sw p_onart_diag p_onart_diag_w p_onart_diag_m p_onart_diag_sw n_art_initiation n_restart
n_adc n_pcp_p n_cd4_lt200_ n_cd4_lt50_
p_onart_vl1000_ p_onart_vl1000_w p_onart_vl1000_m p_onart_vl1000_sw p_vl1000_art_12m p_vl1000_art_12m_onart
p_vg1000_ p_vl1000_ p_vg1000_w p_vl1000_w p_vg1000_m p_vl1000_m p_diag_vl1000_
n_sw_1564_ n_sw_1549_ prop_w_1549_sw prop_w_1564_sw prop_w_ever_sw prop_sw_program_visit
n_msm n_pwid n_plw n_agyw
n_mcirc1549_ p_mcirc p_mcirc_1549m n_vmmc1549_ p_vmmc p_vmmc_1549m
/* costs on this line */ cost dcost dcost_per_person
n_prep_any n_prep_oral n_prep_cab n_prep_len n_prep_ami n_prep_len_injection n_prep_ever
n_prep_sw n_prep_msm n_prep_pwid n_prep_plw n_prep_w_1524_
prop_1564_onprep prop_1564m_onprep prop_1564w_onprep prop_1549_onprep prop_w_1524_onprep prop_sw_onprep prop_1564_hivneg_onprep prop_hivneg_onprep 
prop_prep_oral prop_prep_cab prop_prep_len prop_prep_ami p_prep_newp p_prep_any_ever
n_prep_any_first_start n_prep_oral_first_start n_prep_cab_first_start n_prep_len_first_start n_prep_ami_first_start 
n_prep_any_start n_prep_oral_start n_prep_cab_start n_prep_len_start n_prep_ami_start 
n_started_prep_any_hiv n_started_prep_ora_hiv n_started_prep_cab_hiv n_started_prep_len_hiv n_started_prep_ami_hiv 
n_start_restart_prep_oral n_start_restart_prep_cab n_start_restart_prep_len n_start_restart_prep_ami 
n_start_rest_prep_ora_hiv n_start_rest_prep_cab_hiv n_start_rest_prep_len_hiv n_start_rest_prep_ami_hiv 
n_start_rest_prep_oral_1o n_start_rest_prep_cab_1o n_start_rest_prep_len_1o n_start_rest_prep_ami_1o 
n_prep_start_xtest n_prep_start_xtest_pos n_prep_rest_xtest n_prep_rest_xtest_pos
inc_prep_any_start inc_prep_any_start_w inc_prep_any_start_m inc_prep_ami_start inc_prep_ami_start_w inc_prep_ami_start_m
n_switch_prep_from_oral n_switch_prep_from_cab n_switch_prep_from_len n_switch_prep_from_ami n_switch_prep_to_oral n_switch_prep_to_cab n_switch_prep_to_len n_switch_prep_to_ami
p_elig_prep p_prep_elig_past_year p_prep_elig_past_5year prop_elig_on_prep prop_elig_on_prep_ami p_elig_all_prep_criteria p_elig_prep_cri_hivneg p_elig_hivneg_onprep 
p_prep_elig_onprep_oral p_prep_elig_onprep_cab p_prep_elig_onprep_len p_prep_elig_onprep_ami
n_elig_prep_w_1524_ 
p_newp_this_per_prep p_newp_prep p_newp_prep_hivneg n_prep_primary_prevented p_prep_primary_prevented
n_hiv1_prep n_hiv1_prep_oral n_hiv1_prep_cab n_hiv1_prep_len n_hiv1_prep_ami p_hiv1_prep p_hiv1_prep_oral p_hiv1_prep_cab p_hiv1_prep_len p_hiv1_prep_ami 
n_infected_on_prep_any n_infected_on_prep_oral n_infected_on_prep_cab n_infected_on_prep_len n_infected_on_prep_ami 
incidence_prep_elig incidence_prep_elig_nu incidence_onprep
incidence1549_A1_ incidence1549_A2_ incidence1549_A3_ incidence1549_A4_
n_prep_any_A1_ n_prep_any_A2_ n_prep_any_A3_ n_prep_any_A4_
n_prep_ami_A1_ n_prep_ami_A2_ n_prep_ami_A3_ n_prep_ami_A4_
prop_1564_onprep_A1_ prop_1564_onprep_A2_ prop_1564_onprep_A3_ prop_1564_onprep_A4_
prop_elig_on_prep_A1_ prop_elig_on_prep_A2_ prop_elig_on_prep_A3_ prop_elig_on_prep_A4_
incidence1549_B1_ incidence1549_B2_ incidence1549_B3_ incidence1549_B4_
n_prep_any_B1_ n_prep_any_B2_ n_prep_any_B3_ n_prep_any_B4_
n_prep_ami_B1_ n_prep_ami_B2_ n_prep_ami_B3_ n_prep_ami_B4_
prop_1564_onprep_B1_ prop_1564_onprep_B2_ prop_1564_onprep_B3_ prop_1564_onprep_B4_
prop_elig_on_prep_B1_ prop_elig_on_prep_B2_ prop_elig_on_prep_B3_ prop_elig_on_prep_B4_
incidence1549_C0_ incidence1549_C1_ n_tested_C0_ n_tested_C1_ n_self_tested_C0_ n_self_tested_C1_ n_prep_start_xtest_C0_ n_prep_start_xtest_C1_
n_prep_start_xtest_pos_C0_ n_prep_start_xtest_pos_C1_ n_prep_rest_xtest_C0_ n_prep_rest_xtest_C1_ n_prep_rest_xtest_pos_C0_ n_prep_rest_xtest_pos_C1_
n_prep_any_C0_ n_prep_any_C1_ n_prep_ami_C0_ n_prep_ami_C1_ prop_1564_onprep_C0_ prop_1564_onprep_C1_  prop_elig_on_prep_C0_ prop_elig_on_prep_C1_
incidence1549_D0_ n_prep_any_D0_ n_prep_ami_D0_ prop_1564_onprep_D0_ prop_elig_on_prep_D0_
;
run;


*I created one single macro;
***transpose given name; *starts with %macro and ends with %mend;
%macro option_(s);
data option_&s;set b;
if option=&s;
%let p5_var = p5_&var._&s;
%let p95_var = p95_&var._&s;
%let p50_var = median_&var._&s;
%let m_var = m_&var._&s;			* m_ = mean;

%let count = 0;
%do %while (%qscan(&var, &count+1, %str( )) ne %str());
%let count = %eval(&count + 1);
%let varb = %scan(&var, &count, %str( ));
      
proc transpose data=option_&s out=g&s._&count prefix=&varb;var &varb; by cald; id count_csim;run;
*In order to easily join with from 2012 av_&varb.1,etc...;
data g&s._&count;set g&s._&count;***creates one dataset per variable;
p5_&varb._&s  = PCTL(5,of &varb.1-&varb.&nfit);
p95_&varb._&s = PCTL(95,of &varb.1-&varb.&nfit);
p50_&varb._&s = median(of &varb.1-&varb.&nfit);
m_&varb._&s = mean(of &varb.1-&varb.&nfit);

keep cald p5_&varb._&s p95_&varb._&s p50_&varb._&s m_&varb._&s ;
run;

      proc datasets nodetails nowarn nolist; 
      delete  gg&count;quit;run;
%end;
%mend;


*We need the same number of simulations for each option, &nfit;
/*%let nfit=676;		* Define manually if dynamic code above is not applicable (eg different numbers of runs for different options);*/
%option_(0);
%option_(1);


%let nvar = %sysfunc(countw(&var, %str( )));			* counts number of variables in the var list;
%put NOTE: number of graph variables nvar = &nvar;		* check number in log;

* writes g&s._1 g&s._2 ... g&s._&nvar ;
%macro gnames(s);						/* s is the number of variables (&nvar) */
	%do i = 1 %to &nvar;
		g&s._&i
	%end;
%mend gnames;

data d;
	merge %gnames(0) %gnames(1);		/* 0 and 1 are the options */
	by cald;

/*	%include "C:\Users\rmjlja9\Documents\GitHub\hiv-modelling\Observed data_Zimbabwe.sas"; */

run;


data b.d;set d;run;
/*data d;set b.d;run;*/
ods html close;
ods listing;


* Checking outputs;
proc freq data=d; 
	table 
	p50_incidence1549__0 
	p50_incidence1549__1

	p50_incidence1549_C0__1		/* option 1, Option 0 testing */
	p50_incidence1549_C1__1		/* option 1, no testing requirement on prep */	
	;
	where cald=2030;
run;


proc print data=d;
	var 
	p50_incidence1549__0 
	p50_incidence1549__1

	p50_incidence1549_C0__1		/* option 1, Option 0 testing */
	p50_incidence1549_C1__1		/* option 1, no testing requirement on prep */	
	;
	where cald=2070;
run;



* TYPES OF TESTING;

* From code, in order of appearance:
tested_tb 				--> n_tested_tb
tested_circ 			--> n_tested_m_circ (should be same as tested_m_circ below)
tested_symptoms_not_hiv --> n_tested_symptoms_not_hiv
tested_anc
tested_labdel
tested_pd
tested_due_to_self_test
tested_as_sw
tested_general
testfor_prep_any (testfor_prep_oral, testfor_prep_inj, testfor_prep_ami)
tested_onprep_any
tested_rsprep_any
tested_sbcc_program
tested_sympt

* Extra outputs in code:
Men
tested_m   				if gender=1 and tested=1 then tested_m=1
tested_m_sympt			if gender=1 and tested=1 and (elig_test_who4_tested=1 or elig_test_non_tb_who3_tested=1 or elig_test_tb_tested=1 or tested_symptoms_not_hiv=1) then tested_m_sympt=1
tested_m_sympt_test		if gender=1 and tested=1 and tested_sympt=1 then tested_m_sympt_test=1
tested_m_circ 			if gender=1 and tested=1 and tested_circ=1 then tested_m_circ=1

Women
 allocation of tests in women - 1 anc  2 symptoms  3  sw
tested_f				if gender=2 and tested=1 then tested_f=1
tested_f_anc			if gender=2 and tested=1 and tested_anc = 1 then tested_f_anc=1
tested_f_sympt			if gender=2 and tested=1 and (elig_test_who4_tested=1 or elig_test_non_tb_who3_tested=1 or elig_test_tb_tested=1 or tested_symptoms_not_hiv=1) and tested_anc ne 1 then tested_f_sympt=1
tested_f_sympt_test		if gender=2 and tested=1 and tested_sympt=1 then tested_f_sympt_test=1
tested_f_progsw			if gender=2 and tested=1 and tested_as_sw=1 and tested_anc ne 1 and tested_labdel ne 1 and tested_pd ne 1 and (elig_test_who4_tested ne 1 and elig_test_non_tb_who3_tested ne 1 and elig_test_tb_tested ne 1 and tested_symptoms_not_hiv ne 1) then tested_f_progsw=1
tested_f_non_anc		if gender=2 and tested=1 and tested_anc ne 1 then tested_f_non_anc=1

The following applies only at 1 point in time as I wasnt to know the number of women tested
tested_ancpd			if dt_lastbirth=caldate&j-0.25 and (tested_pd=1 or (dt_last_test ne . and dt_lastbirth ne . and dt_lastbirth-0.75 lt dt_last_test le dt_lastbirth)) then tested_ancpd=1
test_anclabpd			if gender=2 and tested=1 and (tested_anc = 1 or tested_labdel=1 or tested_pd=1) then test_anclabpd=1
tested_1524w			if gender=2 and tested=1 and 15 <= age < 25 then tested_1524w=1

tested_at_return is when a previously diagnosed person returns to care - these can be added when summing positive tests
tested_at_return		if return = 1 then tested_at_return=1
;





ods graphics / reset imagefmt=jpeg height=4in width=6in; run;
ods rtf file = 'C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling\model outputs\graphs_17dec2026.doc' startpage=never;


*Option 0: SQ;
*Option 1: SQ + ami
	(A) Vary prep_any_strategy (for all prep types)
			1 = continue SQ
			2 = FSW
			3 = FSW, MSM, PWID, PLW
			4 = FSW, MSM, PWID, PLW, AGYW
	(B) Select future availability of ami prep (from 5 years after introduction)
			1 = no change
			2 = 25% reduction
			3 = 50% reduction
			4 = 75% reduction
	(C) Select testing policy for prep
			0 = continue existing testing policy
			1 = self-test is recommended but not required
;

* Incidence;
proc sgplot data=d; 
Title    height=1.5 justify=center "Incidence (age 15-49)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'rate per 100 person years'		labelattrs=(size=12)  values = (0 to 2 by 0.25) valueattrs=(size=10);
label p50_incidence1549__0 = "Option 0 (median) ";
label p50_incidence1549__1 = "Option 1 (median) ";
label p50_incidence1549_D0__1 = "Option 1: no change for all options (median)";
series  x=cald y=p50_incidence1549__0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_incidence1549__0 	upper=p95_incidence1549__0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_incidence1549__1 	upper=p95_incidence1549__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_D0__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_incidence1549_D0__1 	upper=p95_incidence1549_D0__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Incidence option 1 by (A) PrEP strategy vs option 0;
proc sgplot data=d; 
Title    height=1.5 justify=center "Incidence by prep testing requirement (age 15-49)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'rate per 100 person years'		labelattrs=(size=12)  values = (0 to 2 by 0.25) valueattrs=(size=10);
label p50_incidence1549__0 = "Option 0 (median)";
label p50_incidence1549_A1__1 = "Option 1: SQ PrEP (median)";
label p50_incidence1549_A2__1 = "Option 1: PrEP for FSW (median)";
label p50_incidence1549_A3__1 = "Option 1: PrEP for FSW, MSM, PWID, PLW (median)";
label p50_incidence1549_A4__1 = "Option 1: PrEP for FSW, MSM, PWID, PLW, AGYW (median)";

series  x=cald y=p50_incidence1549__0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_incidence1549__0 	upper=p95_incidence1549__0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_A1__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_incidence1549_A1__1 	upper=p95_incidence1549_A1__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_A2__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_incidence1549_A2__1 	upper=p95_incidence1549_A2__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_A3__1/	lineattrs = (color=purple thickness = 2);
band    x=cald lower=p5_incidence1549_A3__1 	upper=p95_incidence1549_A3__1  / transparency=0.9 fillattrs = (color=purple) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_A4__1/	lineattrs = (color=blue thickness = 2);
band    x=cald lower=p5_incidence1549_A4__1 	upper=p95_incidence1549_A4__1  / transparency=0.9 fillattrs = (color=blue) legendlabel= "Model 90% range";
run;quit;


* Incidence option 1 by (B) PrEP availability vs option 0;
proc sgplot data=d; 
Title    height=1.5 justify=center "Incidence by future prep availability (age 15-49)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'rate per 100 person years'		labelattrs=(size=12)  values = (0 to 2 by 0.25) valueattrs=(size=10);
label p50_incidence1549__0 = "Option 0 (median)";
label p50_incidence1549_B1__1 = "Option 1: no change (median)";
label p50_incidence1549_B2__1 = "Option 1: 25% reduction (median)";
label p50_incidence1549_B3__1 = "Option 1: 50% reduction (median)";
label p50_incidence1549_B4__1 = "Option 1: 75% reduction (median)";

series  x=cald y=p50_incidence1549__0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_incidence1549__0 	upper=p95_incidence1549__0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_B1__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_incidence1549_B1__1 	upper=p95_incidence1549_B1__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_B2__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_incidence1549_B2__1 	upper=p95_incidence1549_B2__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_B3__1/	lineattrs = (color=purple thickness = 2);
band    x=cald lower=p5_incidence1549_B3__1 	upper=p95_incidence1549_B3__1  / transparency=0.9 fillattrs = (color=purple) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_B4__1/	lineattrs = (color=blue thickness = 2);
band    x=cald lower=p5_incidence1549_B4__1 	upper=p95_incidence1549_B4__1  / transparency=0.9 fillattrs = (color=blue) legendlabel= "Model 90% range";
run;quit;


* Incidence option 1-C0 normal testing vs option 1 C1-reduced testing vs option 0;
proc sgplot data=d; 
Title    height=1.5 justify=center "Incidence by prep testing requirement (age 15-49)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'rate per 100 person years'		labelattrs=(size=12)  values = (0 to 2 by 0.25) valueattrs=(size=10);
label p50_incidence1549__0 = "Option 0 (median)";
label p50_incidence1549_C0__1 = "Option 1: SQ prep testing (median)";
label p50_incidence1549_C1__1 = "Option 1: no prep testing requirement (median)";

series  x=cald y=p50_incidence1549__0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_incidence1549__0 	upper=p95_incidence1549__0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_incidence1549_C0__1 	upper=p95_incidence1549_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_incidence1549_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_incidence1549_C1__1 	upper=p95_incidence1549_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;




* ------------ ;
* --- PrEP --- ;
* ------------ ;

* Number using PrEP;
proc sgplot data=d; 
Title    height=1.5 justify=center "Number of people on PrEP";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 350000   by 50000 ) valueattrs=(size=10);
label p50_n_prep_any_0 = "Option 0 (median)";
label p50_n_prep_any_1 = "Option 1 (median)";
series  x=cald y=p50_n_prep_any_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_any_0 	upper=p95_n_prep_any_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_any_1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_any_1 	upper=p95_n_prep_any_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
run;quit;


* Number on PrEP option 1-normal testing vs option 1-reduced testing vs option 0;
proc sgplot data=d; 
Title    height=1.5 justify=center "Number of people on PrEP by PrEP testing requirement";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 350000   by 50000 ) valueattrs=(size=10);
label p50_n_prep_any_0 = "Option 0 (median)";
label p50_n_prep_any_C0__1 = "Option 1: SQ prep testing (median)";
label p50_n_prep_any_C1__1 = "Option 1: no prep testing requirement (median)";

series  x=cald y=p50_n_prep_any_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_any_0 	upper=p95_n_prep_any_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_any_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_any_C0__1 	upper=p95_n_prep_any_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_any_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_n_prep_any_C1__1 	upper=p95_n_prep_any_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Proportion on PrEP;
proc sgplot data=d; 
Title    height=1.5 justify=center "Proportion of 15-64 year olds on PrEP";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 0.03 by 0.005 ) valueattrs=(size=10);
label p50_prop_1564_onprep_0 = "Option 0 (median)";
label p50_prop_1564_onprep_1 = "Option 1 (median)";
series  x=cald y=p50_prop_1564_onprep_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_prop_1564_onprep_0 	upper=p95_prop_1564_onprep_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_1564_onprep_1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_prop_1564_onprep_1 	upper=p95_prop_1564_onprep_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
run;quit;


* Proportion on PrEP by PrEP testing requirement;
proc sgplot data=d; 
Title    height=1.5 justify=center "Proportion of 15-64 year olds on PrEP by PrEP testing requirement";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 0.03 by 0.005 ) valueattrs=(size=10);
label p50_prop_1564_onprep_0 = "Option 0 (median)";
label p50_prop_1564_onprep_C0__1 = "Option 1: SQ prep testing (median)";
label p50_prop_1564_onprep_C1__1 = "Option 1: no prep testing requirement (median)";
series  x=cald y=p50_prop_1564_onprep_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_prop_1564_onprep_0 	upper=p95_prop_1564_onprep_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_1564_onprep_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_prop_1564_onprep_C0__1 	upper=p95_prop_1564_onprep_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_1564_onprep_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_prop_1564_onprep_C1__1 	upper=p95_prop_1564_onprep_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Proportion of PrEP eligible using PrEP;
proc sgplot data=d; 
Title    height=1.5 justify=center "Proportion of eligible individuals on PrEP";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 1 by 0.1 ) valueattrs=(size=10);
label p50_prop_elig_on_prep_0 = 	"Option 0 (median)";
label p50_prop_elig_on_prep_1 = 	"Option 1 (median)";
series  x=cald y=p50_prop_elig_on_prep_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_prop_elig_on_prep_0 	upper=p95_prop_elig_on_prep_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_elig_on_prep_1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_prop_elig_on_prep_1 	upper=p95_prop_elig_on_prep_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
run;quit;


* Proportion of PrEP eligible using PrEP by PrEP testing requirement;
proc sgplot data=d; 
Title    height=1.5 justify=center "Proportion of eligible individuals on PrEP by PrEP testing requirement";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 1 by 0.1 ) valueattrs=(size=10);
label p50_prop_elig_on_prep_0 = 	"Option 0 (median)";
label p50_prop_elig_on_prep_C0__1 = 	"Option 1: SQ prep testing (median)";
label p50_prop_elig_on_prep_C1__1 = 	"Option 1: no prep testing requirement (median)";
series  x=cald y=p50_prop_elig_on_prep_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_prop_elig_on_prep_0 	upper=p95_prop_elig_on_prep_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_elig_on_prep_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_prop_elig_on_prep_C0__1 	upper=p95_prop_elig_on_prep_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_prop_elig_on_prep_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_prop_elig_on_prep_C1__1 	upper=p95_prop_elig_on_prep_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Number starting PrEP without a test;
proc sgplot data=d; 	* median;
Title    height=1.5 justify=center "Number starting PrEP without a test (median)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 3e5 by 5e4 ) valueattrs=(size=10);
label p50_n_prep_start_xtest_0 = "Option 0 (median)";
label p50_n_prep_start_xtest_1 = "Option 1 (median)";
series  x=cald y=p50_n_prep_start_xtest_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_0 	upper=p95_n_prep_start_xtest_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_start_xtest_1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_1 	upper=p95_n_prep_start_xtest_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
run;quit;

proc sgplot data=d;  	* mean;
Title    height=1.5 justify=center "Number starting PrEP without a test (mean)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 3e5 by 5e4 ) valueattrs=(size=10);
label m_n_prep_start_xtest_0 = "Option 0 (mean)";
label m_n_prep_start_xtest_1 = "Option 1 (mean)";
series  x=cald y=m_n_prep_start_xtest_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_0 	upper=p95_n_prep_start_xtest_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=m_n_prep_start_xtest_1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_1 	upper=p95_n_prep_start_xtest_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
run;quit;


* Number starting PrEP without a test: option 1-normal testing vs option 1-reduced testing vs option 0;
proc sgplot data=d;  	* mean;
Title    height=1.5 justify=center "Number starting PrEP without a test (mean)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 200000 by 20000 ) valueattrs=(size=10);
label m_n_prep_start_xtest_0 = "Option 0 (mean) ";
label m_n_prep_start_xtest_C0__1 = "Option 1: normal prep testing (mean)";
label m_n_prep_start_xtest_C1__1 = "Option 1: no prep testing (mean)";
series  x=cald y=m_n_prep_start_xtest_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_0 	upper=p95_n_prep_start_xtest_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=m_n_prep_start_xtest_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_C0__1 	upper=p95_n_prep_start_xtest_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=m_n_prep_start_xtest_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_C1__1 	upper=p95_n_prep_start_xtest_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Number HIV+ starting PrEP without a test: option 1-normal testing vs option 1-reduced testing vs option 0;
proc sgplot data=d;  	* median;
Title    height=1.5 justify=center "Number HIV+ starting PrEP without a test (median)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 25000 by 5000 ) valueattrs=(size=10);
label p50_n_prep_start_xtest_pos_0 = "Option 0 (median) ";
label p50_n_prep_start_xtest_pos_C0__1 = "Option 1: normal prep testing (median)";
label p50_n_prep_start_xtest_pos_C1__1 = "Option 1: no prep testing (median)";
series  x=cald y=p50_n_prep_start_xtest_pos_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_0 	upper=p95_n_prep_start_xtest_pos_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_start_xtest_pos_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_C0__1 	upper=p95_n_prep_start_xtest_pos_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=p50_n_prep_start_xtest_pos_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_C1__1 	upper=p95_n_prep_start_xtest_pos_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;

proc sgplot data=d;  	* mean;
Title    height=1.5 justify=center "Number HIV+ starting PrEP without a test (mean)";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 25000 by 5000 ) valueattrs=(size=10);
label m_n_prep_start_xtest_pos_0 = "Option 0 (mean) ";
label m_n_prep_start_xtest_pos_C0__1 = "Option 1: normal prep testing (mean)";
label m_n_prep_start_xtest_pos_C1__1 = "Option 1: no prep testing (mean)";
series  x=cald y=m_n_prep_start_xtest_pos_0/	lineattrs = (color=black thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_0 	upper=p95_n_prep_start_xtest_pos_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";
series  x=cald y=m_n_prep_start_xtest_pos_C0__1/	lineattrs = (color=red thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_C0__1 	upper=p95_n_prep_start_xtest_pos_C0__1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";
series  x=cald y=m_n_prep_start_xtest_pos_C1__1/	lineattrs = (color=green thickness = 2);
band    x=cald lower=p5_n_prep_start_xtest_pos_C1__1 	upper=p95_n_prep_start_xtest_pos_C1__1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";
run;quit;


* Number on PrEP by PrEP type;
proc sgplot data=d; 
Title    height=1.5 justify=center "Number of people on different PrEP types";
xaxis label			= 'Year'		labelattrs=(size=12)  values = (&year_start to &year_end by 2)	 	 valueattrs=(size=10); 
yaxis grid label	= 'Number'		labelattrs=(size=12)  values = (0 to 350000   by 50000 ) valueattrs=(size=10);
label p50_n_prep_any_0 = "Option 0: total (median)";
label p50_n_prep_oral_0 = "Option 0: oral (median)";
label p50_n_prep_cab_0 = "Option 0: cab (median)";
label p50_n_prep_len_0 = "Option 0: len (median)";
label p50_n_prep_ami_0 = "Option 0: ami (median)";
label p50_n_prep_any_1 = "Option 1: total (median)";
label p50_n_prep_oral_1 = "Option 1: oral (median)";
label p50_n_prep_cab_1 = "Option 1: cab (median)";
label p50_n_prep_len_1 = "Option 1: len (median)";
label p50_n_prep_ami_1 = "Option 1: ami (median)";
series  x=cald y=p50_n_prep_any_0/	lineattrs = (color=black thickness = 2 pattern=solid);
/*band    x=cald lower=p5_n_prep_any_0 	upper=p95_n_prep_any_0  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_any_1/	lineattrs = (color=black thickness = 2 pattern=MediumDash);
/*band    x=cald lower=p5_n_prep_any_1 	upper=p95_n_prep_any_1  / transparency=0.9 fillattrs = (color=black) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_oral_0/	lineattrs = (color=green thickness = 2 pattern=solid);
/*band    x=cald lower=p5_n_prep_oral_0 	upper=p95_n_prep_oral_0  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_oral_1/	lineattrs = (color=green thickness = 2 pattern=MediumDash);
/*band    x=cald lower=p5_n_prep_oral_1 	upper=p95_n_prep_oral_1  / transparency=0.9 fillattrs = (color=green) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_cab_0/	lineattrs = (color=purple thickness = 2 pattern=solid);
/*band    x=cald lower=p5_n_prep_cab_0 	upper=p95_n_prep_cab_0  / transparency=0.9 fillattrs = (color=purple) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_cab_1/	lineattrs = (color=purple thickness = 2 pattern=MediumDash);
/*band    x=cald lower=p5_n_prep_cab_1 	upper=p95_n_prep_cab_1  / transparency=0.9 fillattrs = (color=purple) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_len_0/	lineattrs = (color=blue thickness = 2 pattern=solid);
/*band    x=cald lower=p5_n_prep_len_0 	upper=p95_n_prep_len_0  / transparency=0.9 fillattrs = (color=blue) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_len_1/	lineattrs = (color=blue thickness = 2 pattern=MediumDash);
/*band    x=cald lower=p5_n_prep_len_1 	upper=p95_n_prep_len_1  / transparency=0.9 fillattrs = (color=blue) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_ami_0/	lineattrs = (color=red thickness = 2 pattern=solid);
/*band    x=cald lower=p5_n_prep_ami_0 	upper=p95_n_prep_ami_0  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";*/
series  x=cald y=p50_n_prep_ami_1/	lineattrs = (color=red thickness = 2 pattern=MediumDash);
/*band    x=cald lower=p5_n_prep_ami_1 	upper=p95_n_prep_ami_1  / transparency=0.9 fillattrs = (color=red) legendlabel= "Model 90% range";*/
run;quit;




ods rtf close;





















