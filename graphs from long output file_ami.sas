
***Program to produce graphs using averages across runs
***Use include statement in analysis program to read the code below in;

libname a "C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling";							* dont save on Dropbox;
libname b "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatravir_09Dec\";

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

/*data d; 	* this is number of variables in %let var = above ;*/
/*merge */
/*g0_1   g0_2   g0_3   g0_4   g0_5   g0_6   g0_7   g0_8   g0_9   g0_10  g0_11  g0_12  g0_13  g0_14  g0_15  g0_16  g0_17  g0_18  g0_19  g0_20  g0_21  g0_22  g0_23  g0_24  g0_25  */
/*g0_26  g0_27  g0_28  g0_29  g0_30  g0_31  g0_32  g0_33  g0_34  g0_35  g0_36  g0_37  g0_38  g0_39  g0_40  g0_41  g0_42  g0_43  g0_44  g0_45  g0_46  g0_47  g0_48  g0_49  g0_50 */
/*g0_51  g0_52  g0_53  g0_54  g0_55  g0_56  g0_57  g0_58  g0_59  g0_60  g0_61  g0_62  g0_63  g0_64  g0_65  g0_66  g0_67  g0_68  g0_69  g0_70  g0_71  g0_72  g0_73  g0_74  g0_75  */
/*g0_76  g0_77  g0_78  g0_79  g0_80  g0_81  g0_82  g0_83  g0_84  g0_85  g0_86  g0_87  g0_88  g0_89  g0_90  g0_91  g0_92  g0_93  g0_94  g0_95  g0_96  g0_97  g0_98  g0_99  g0_100 */
/*g0_101 g0_102 g0_103 g0_104 g0_105 g0_106 g0_107 g0_108 g0_109 g0_110 g0_111 g0_112 g0_113 g0_114 g0_115 g0_116 g0_117 g0_118 g0_119 g0_120 g0_121 g0_122 g0_123 g0_124 g0_125 */
/*g0_126 g0_127 g0_128 g0_129 g0_130 g0_131 g0_132 g0_133 g0_134 g0_135 g0_136 g0_137 g0_138 g0_139 g0_140 g0_141 g0_142 g0_143 g0_144 g0_145 g0_146 g0_147 g0_148 g0_149 g0_150 */
/*g0_151 g0_152 g0_153 g0_154 g0_155 g0_156 g0_157 g0_158 g0_159 g0_160 g0_161 g0_162 g0_163 g0_164 g0_165 g0_166 g0_167 g0_168 g0_169 g0_170 g0_171 g0_172 g0_173 g0_174 g0_175 */
/*g0_176 g0_177 g0_178 g0_179 g0_180 g0_181 g0_182 g0_183 g0_184 g0_185 g0_186 g0_187 g0_188 g0_189 g0_190 g0_191 g0_192 g0_193 g0_194 g0_195 g0_196 g0_197 g0_198 g0_199 g0_200 */
/*g0_201 g0_202 g0_203 g0_204 g0_205 g0_206 g0_207 g0_208 g0_209 g0_210 g0_211 g0_212 g0_213 g0_214 g0_215 g0_216 g0_217 g0_218 g0_219 g0_220 g0_221 g0_222 g0_223 g0_224 g0_225 */
/*g0_226 g0_227 g0_228 g0_229 g0_230 g0_231 g0_232 g0_233 g0_234 g0_235 g0_236 g0_237 g0_238 g0_239 g0_240 g0_241 g0_242 g0_243 g0_244 g0_245 g0_246 g0_247 g0_248 g0_249 g0_250 */
/*g0_251 g0_252 g0_253 g0_254*/
/**/
/*g1_1   g1_2   g1_3   g1_4   g1_5   g1_6   g1_7   g1_8   g1_9   g1_10  g1_11  g1_12  g1_13  g1_14  g1_15  g1_16  g1_17  g1_18  g1_19  g1_20  g1_21  g1_22  g1_23  g1_24  g1_25  */
/*g1_26  g1_27  g1_28  g1_29  g1_30  g1_31  g1_32  g1_33  g1_34  g1_35  g1_36  g1_37  g1_38  g1_39  g1_40  g1_41  g1_42  g1_43  g1_44  g1_45  g1_46  g1_47  g1_48  g1_49  g1_50 */
/*g1_51  g1_52  g1_53  g1_54  g1_55  g1_56  g1_57  g1_58  g1_59  g1_60  g1_61  g1_62  g1_63  g1_64  g1_65  g1_66  g1_67  g1_68  g1_69  g1_70  g1_71  g1_72  g1_73  g1_74  g1_75  */
/*g1_76  g1_77  g1_78  g1_79  g1_80  g1_81  g1_82  g1_83  g1_84  g1_85  g1_86  g1_87  g1_88  g1_89  g1_90  g1_91  g1_92  g1_93  g1_94  g1_95  g1_96  g1_97  g1_98  g1_99  g1_100 */
/*g1_101 g1_102 g1_103 g1_104 g1_105 g1_106 g1_107 g1_108 g1_109 g1_110 g1_111 g1_112 g1_113 g1_114 g1_115 g1_116 g1_117 g1_118 g1_119 g1_120 g1_121 g1_122 g1_123 g1_124 g1_125 */
/*g1_126 g1_127 g1_128 g1_129 g1_130 g1_131 g1_132 g1_133 g1_134 g1_135 g1_136 g1_137 g1_138 g1_139 g1_140 g1_141 g1_142 g1_143 g1_144 g1_145 g1_146 g1_147 g1_148 g1_149 g1_150 */
/*g1_151 g1_152 g1_153 g1_154 g1_155 g1_156 g1_157 g1_158 g1_159 g1_160 g1_161 g1_162 g1_163 g1_164 g1_165 g1_166 g1_167 g1_168 g1_169 g1_170 g1_171 g1_172 g1_173 g1_174 g1_175 */
/*g1_176 g1_177 g1_178 g1_179 g1_180 g1_181 g1_182 g1_183 g1_184 g1_185 g1_186 g1_187 g1_188 g1_189 g1_190 g1_191 g1_192 g1_193 g1_194 g1_195 g1_196 g1_197 g1_198 g1_199 g1_200 */
/*g1_201 g1_202 g1_203 g1_204 g1_205 g1_206 g1_207 g1_208 g1_209 g1_210 g1_211 g1_212 g1_213 g1_214 g1_215 g1_216 g1_217 g1_218 g1_219 g1_220 g1_221 g1_222 g1_223 g1_224 g1_225 */
/*g1_226 g1_227 g1_228 g1_229 g1_230 g1_231 g1_232 g1_233 g1_234 g1_235 g1_236 g1_237 g1_238 g1_239 g1_240 g1_241 g1_242 g1_243 g1_244 g1_245 g1_246 g1_247 g1_248 g1_249 g1_250 */
/*g1_251 g1_252 g1_253 g1_254*/
/*;*/
/*by cald;*/

/*%include "C:\Users\rmjlja9\Documents\GitHub\hiv-modelling\Observed data_Zimbabwe.sas";*/

/*run;*/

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
ods rtf file = 'C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling\model outputs\graphs_09dec2026.doc' startpage=never;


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





















