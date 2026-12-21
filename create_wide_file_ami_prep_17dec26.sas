
libname a "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatravir\alimatravir_17dec26_jenny\";
libname b "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatravir\alimatravir_17Dec26_ng_jenny\";
/*libname c "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatrovir_17Dec_andrew\";		* nb ami spelling;*/
/*libname d "C:\Users\rmjlja9\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatrovir_17Dec_ng_andrew\";		* nb ami spelling;*/
libname c "C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling\model outputs\alimatrovir_17dec26_andrew_local\";		* nb ami spelling;
libname d "C:\Users\rmjlja9\OneDrive - University College London\Alimatravir modelling\model outputs\alimatrovir_17dec26_ng_andrew_local\";		* nb ami spelling;

%include "C:\Users\rmjlja9\Documents\GitHub\hiv-modelling\keep_vars_wide.sas";		* keep_vars_wide defines only outputs that are used in create_wide_file;

data work.ami_sorted;
	set a.dec17_ami_reworked_: (keep=&keepvars)		/* inputs the keep_vars_wide list only */
	    b.j: (keep=&keepvars)						/* adds runs from ng folder */
	    c._ami_reworked_: (keep=&keepvars)			/* adds runs from Andrew folder */
		d.j: (keep=&keepvars)						/* adds runs from Andrew ng folder */
		indsname=_src;
	source = _src;									* records which set of runs each row came from (old myriad vs ng) ;
	if cald=. or run=. then delete;
run;
proc sort data=work.ami_sorted; by run cald option; run;

data a.ami_sorted; set work.ami_sorted; run;			* save ami_sorted in output files;


proc freq data=ami_sorted; table option; where cald=2030; run;	* check number of each option;
proc freq data=ami_sorted; table option; where cald=2070; run;



* calculate the scale factor for the run, based on 1000000 / s_alive in 2019 ;
data sf;
	set work.ami_sorted(keep=run cald s_alive_m s_alive_w where=(cald=2026));	* load only outputs needed for sf;

	if cald=2026   ;
	s_alive = s_alive_m + s_alive_w ;
	sf_2026 = 10000000 / s_alive;
	sf = sf_2026;

	keep run sf sf_2026 ;

	proc sort; by run;
run;





data y; 

merge work.ami_sorted sf;
by run ;



* preparatory code ;

* ================================================================================= ;

if s_pregnant_oth_dol_adv_birth_e = . then s_pregnant_oth_dol_adv_birth_e = 0;

pregnant_hiv_diagnosed = s_pregnant - s_pregnant_not_diagnosed_pos;

s_m_newp = s_m_1524_newp  +	 s_m_2534_newp  +  s_m_3544_newp +   s_m_4554_newp  +	s_m_5564_newp ;
s_w_newp = s_w_1524_newp  +	 s_w_2534_newp  +  s_w_3544_newp +   s_w_4554_newp  +	s_w_5564_newp ;

s_i_m_newp = s_i_age1_m_newp + s_i_age2_m_newp + s_i_age3_m_newp + s_i_age4_m_newp + s_i_age5_m_newp ;
s_i_w_newp = s_i_age1_w_newp + s_i_age2_w_newp + s_i_age3_w_newp + s_i_age4_w_newp + s_i_age5_w_newp ;

*r_bir_w_infected_child_ = rate_birth_with_infected_child_;

* ================================================================================= ;


* discount rate (from year_interv which is 2028  ); 
* discount rate is 3%; 
* The following can be changed if we want instead 10% discount rate - see below for use of discount_adj_5_3 ;

discount_adj_5_3 = discount * (1.03**(cald - 2028  )) / (1.05**(cald - 2028  )) ;

* ================================================================================= ;





* dalys and life years;

* ================================================================================= ;

ly = s_ly * sf;   *life years;
dly = s_dly * sf; *discounted life years;

s_ddaly = s_dead_ddaly + s_live_ddaly;

s_ddaly_gbd = s_dyll_GBD + s_live_ddaly;


dead_ddaly_ntd = s_dead_ddaly_ntd * sf * 4 * (0.0022 / 0.0058); 
*  0.21% is 0.30% minus background rate in hiv uninfected 0.08% ;
*  0.58%  is 0.67% updated Zash data from ias2018 minus background rate in hiv uninfected 0.09% ;

ddaly = s_ddaly * sf * 4;

ddaly_gbd = s_ddaly_gbd * sf * 4;


* sensitivity analysis;
* dead_ddaly_ntd = dead_ddaly_ntd * (0.0061 / 0.0022) ; 

s_mtct = s_birth_with_inf_child + s_child_infected_breastfeeding ;

ddaly_yll_mtct = s_mtct * sf * 4 * 5   * discount ; * 5  yll dalys per infected child ;  

ddaly_mtct = ddaly_yll_mtct + (s_ddaly_mtct * sf * 4); * adding the yll to the live dalys;

dead_ddaly_odabe = s_dead_ddaly_oth_dol_adv_birth_e * sf * 4; * odabe ;

ddaly_non_aids_pre_death = s_ddaly_non_aids_pre_death * sf * 4; * napd;

ddaly_ad_ntd_mtct = ddaly + dead_ddaly_ntd + ddaly_mtct ;

ddaly_ad_ntd_mtct_odabe = ddaly + dead_ddaly_ntd + ddaly_mtct + dead_ddaly_odabe ;

ddaly_ntd_mtct_napd = ddaly + dead_ddaly_ntd + ddaly_mtct + ddaly_non_aids_pre_death;

ddaly_ntd_mtct_odab_napd = ddaly + dead_ddaly_ntd + ddaly_mtct + dead_ddaly_odabe + ddaly_non_aids_pre_death;

ddaly_all = ddaly_ntd_mtct_odab_napd;

ddaly_ad_mtct = ddaly + ddaly_mtct;

* NOTE !: ;

ddaly = ddaly_ad_mtct ;

ddaly_5p = ddaly * discount_adj_5_3 ;

* ================================================================================= ;



* costs ;

* ================================================================================= ;

* all costs expressed as $ millions per year in 2018 USD;

* ts1m - 12 instead of 4; 

dzdv_cost = s_dcost_zdv * sf * 4 / 1000;
dten_cost = s_dcost_ten * sf * 4 / 1000;
d3tc_cost = s_dcost_3tc * sf * 4 / 1000; 
dnev_cost = s_dcost_nev * sf * 4 / 1000;
dlpr_cost = s_dcost_lpr * sf * 4 / 1000;
ddar_cost = s_dcost_dar * sf * 4 / 1000;
dtaz_cost = s_dcost_taz * sf * 4 / 1000;
defa_cost = s_dcost_efa * sf * 4 / 1000;
ddol_cost = s_dcost_dol * sf * 4 / 1000;
dcab_cost = s_dcost_cab * sf * 4 / 1000;
dlen_cost = s_dcost_len * sf * 4 / 1000;
dami_cost = s_dcost_ami * sf * 4 / 1000;	*JAS Nov2026;

if s_dart_cost=. then s_dart_cost=0;
if s_dcost_prep_oral=. then s_dcost_prep_oral=0;

if s_dcost_prep_visit=. then s_dcost_prep_visit=0;
if s_dcost_prep_ac_adh=. then s_dcost_prep_ac_adh=0;	* QUERY - cant see this in model code - typo? changed to prep_ac_adh ;
if s_dcost_circ=. then s_dcost_circ=0;
if s_dcost_condom_dn=. then s_dcost_condom_dn=0;

s_dcost_prep = s_dcost_prep_oral + s_dcost_prep_cab +  s_dcost_prep_len + s_dcost_prep_ami ;
s_dcost_prep_visit = s_dcost_prep_visit_oral + s_dcost_prep_visit_cab + s_dcost_prep_visit_len + s_dcost_prep_visit_ami   ;


* ts1m - 12 instead of 4; 
dvis_cost = s_dvis_cost * sf * 4 / 1000;

dvis_cost_no_lencab = s_dvis_cost_no_lencab * sf * 4 / 1000;	* NB - these 2 should sum to dvis_cost JAS Nov2026 ;
dvis_cost_lencab = s_dvis_cost_lencab * sf * 4 / 1000;

dart_1_cost = s_dart_1_cost * sf * 4 / 1000;	* NB - these 3 should sum to dart_cost JAS Nov2026 ;
dart_2_cost = s_dart_2_cost * sf * 4 / 1000;
dart_3_cost = s_dart_3_cost * sf * 4 / 1000;
dart_cost = s_dart_cost * sf * 4 / 1000;
dvl_cost = s_dvl_cost * sf * 4 / 1000;
dcd4_cost = s_dcd4_cost * sf * 4 / 1000;
dadc_cost = s_dadc_cost * sf * 4 / 1000; 
dnon_tb_who3_cost = s_dnon_tb_who3_cost * sf * 4 / 1000;
dtb_cost = s_dtb_cost * sf * 4 / 1000;   
dtest_cost = s_dtest_cost * sf * 4 / 1000;
dcost_self_test = s_dcost_self_test * sf * 4 / 1000;
dcot_cost = s_dcot_cost * sf * 4 / 1000;
dres_cost = s_dres_cost * sf * 4 / 1000;
d_t_adh_int_cost = s_d_t_adh_int_cost * sf * 4 / 1000;  
dcost_prep = s_dcost_prep * sf * 4 / 1000; 
dcost_prep_cab = s_dcost_prep_cab * sf * 4 / 1000; 	* NB - these 4 should sum to dcost_prep JAS Nov2026 ;
dcost_prep_len = s_dcost_prep_len * sf * 4 / 1000; 
dcost_prep_ami = s_dcost_prep_ami * sf * 4 / 1000; 
dcost_prep_oral = s_dcost_prep_oral * sf * 4 / 1000; 
dcost_prep_visit  = s_dcost_prep_visit * sf * 4 / 1000; 	
dcost_prep_visit_cab  = s_dcost_prep_visit_cab * sf * 4 / 1000; 	 	* NB - these 4 should sum to dcost_prep_visit JAS Nov2026 ;
dcost_prep_visit_len  = s_dcost_prep_visit_len * sf * 4 / 1000; 	
dcost_prep_visit_ami  = s_dcost_prep_visit_ami * sf * 4 / 1000; 	
dcost_prep_visit_oral  = s_dcost_prep_visit_oral * sf * 4 / 1000; 	 
dcost_prep_ac_adh = s_dcost_prep_ac_adh * sf * 4 / 1000; 	* QUERY - cant see this in model code - typo? changed to prep_ac_adh. add to dcost total?;

dtb_lam_cost =  s_dtb_lam_cost  * sf * 4 / 1000;  
dtb_proph_cost = s_dtb_proph_cost * sf * 4 / 1000;  
dcrag_cost =  s_dcrag_cost  * sf * 4 / 1000;  
dcrypm_proph_cost = s_dcrypm_proph_cost * sf * 4 / 1000;  
dsbi_proph_cost = s_dsbi_proph_cost  * sf * 4 / 1000; 

dcost_sw_program = s_dcost_sw_program * sf / 1000;

* dcost_lencab_return = s_cost_lencab_return * discount * sf * 0.2 / 1000;  * $10 for offer of return;
dcost_lencab_return = 0; * since assume $60 per year for clinic costs for lencab which seems on high side especially given possibility of injections in community, 
dont think we need to have an extra cost here.


* note this below can be used if outputs are from program beyond 1-1-20;	* QUERY - this line repeated? ;
  dcost_non_aids_pre_death = s_dcost_non_aids_pre_death * sf * 4 / 1000;
  dcost_non_aids_pre_death = s_dcost_non_aids_pre_death * sf * 4 / 1000; * each death from dcause 2 gives 0.25 dalys and costs 1 ($1000) ;

dfullvis_cost = s_dfull_vis_cost * sf * 4 / 1000;		* Note - this excludes additional cost of lencab treatment. There is also vis_cost_sv and full_vis_cost_sv ;
dcost_circ = s_dcost_circ * sf * 4 / 1000; 
dcost_condom_dn = s_dcost_condom_dn * sf * 4 / 1000; 	* Note - removed * 0.25 because adjustment is now in model program JAS Nov2026;
dswitchline_cost = s_dcost_switch_line * sf * 4 / 1000;
if dswitchline_cost=. then dswitchline_cost=0;
if s_dcost_drug_level_test=. then s_dcost_drug_level_test=0;
dcost_drug_level_test = s_dcost_drug_level_test * sf * 4 / 1000;

dcost_child_hiv = (s_birth_with_inf_child + s_child_infected_breastfeeding) * 1 * discount * sf * 4 / 1000; * unit cost of 1000 applied (hence the 1);

dclin_cost = dadc_cost+dnon_tb_who3_cost+dcot_cost+dtb_cost;

* hypertension costs; * todo: make sure this hypertension code is integrated accurately;
htn_cost_scr = s_htn_cost_scr * 4 / 1000 * sf; 
htn_cost_drug = s_htn_cost_drug * 4 / 1000 * sf; 
htn_cost_clin = s_htn_cost_clin * 4 / 1000 * sf; 
htn_cost_cvd = s_htn_cost_cvd * 4 / 1000 * sf; 
htn_cost_total = (htn_cost_scr + htn_cost_drug + htn_cost_clin + htn_cost_cvd) ; 

dhtn_cost_scr = s_dhtn_cost_scr * 4 / 1000 * sf; 
dhtn_cost_drug = s_dhtn_cost_drug * 4 / 1000 * sf; 
dhtn_cost_clin = s_dhtn_cost_clin * 4 / 1000 * sf; 
dhtn_cost_cvd = s_dhtn_cost_cvd * 4 / 1000 * sf; 
dhtn_cost_total = (dhtn_cost_scr + dhtn_cost_drug + dhtn_cost_clin + dhtn_cost_cvd) ; 

* sens analysis;
dart_cost_y = dzdv_cost + dten_cost + d3tc_cost + dnev_cost + dlpr_cost + ddar_cost + dtaz_cost +  defa_cost + ddol_cost + dcab_cost + dlen_cost + dami_cost;

dcost = dart_cost_y + dadc_cost + dcd4_cost + dvl_cost + dvis_cost + dnon_tb_who3_cost + 
					dcot_cost + dtb_cost + dres_cost + dtest_cost + d_t_adh_int_cost + dswitchline_cost + 
					dcost_circ + dcost_condom_dn + dcost_child_hiv + dcost_non_aids_pre_death + dcost_drug_level_test
					+ dcost_prep_visit + dcost_prep + dcost_sw_program  + dcost_self_test ;

dcost_clin_care = dart_cost_y + dadc_cost + dcd4_cost + dvl_cost + dvis_cost + dnon_tb_who3_cost + dcot_cost + dtb_cost + dres_cost + d_t_adh_int_cost + 
				dswitchline_cost + dtb_lam_cost + dtb_proph_cost + dcrag_cost + dcrypm_proph_cost + dsbi_proph_cost ; 

dcost_clinical_care_hiv = dadc_cost + dnon_tb_who3_cost + dtb_cost + d_t_adh_int_cost + dswitchline_cost + dcot_cost + dcost_non_aids_pre_death + dres_cost;


cost_clin_care = dcost_clin_care / discount;
cost = dcost / discount;

dcost_5p = dcost * discount_adj_5_3;


* checks;

* proc print; 
* var run cald option dcost_prep_cab dcost_prep_len dcost_prep_ami  dcost_prep_oral   dcost_prep  dcost_prep_visit;

* ================================================================================= ;

* derived variables relating to population, not only those with hiv ;

if s_ai_naive_no_pmtct_c_nnm_ = . then s_ai_naive_no_pmtct_c_nnm_ = 0; 
if s_ai_naive_no_pmtct_c_pim_ = . then s_ai_naive_no_pmtct_c_pim_ = 0;
if s_ai_naive_no_pmtct_e_inm_ = . then s_ai_naive_no_pmtct_e_inm_ = 0;
if s_ai_naive_no_pmtct_c_rt184m_ = . then s_ai_naive_no_pmtct_c_rt184m_ = 0;
if s_ai_naive_no_pmtct_c_rt65m_ = . then s_ai_naive_no_pmtct_c_rt65m_ = 0;
if s_ai_naive_no_pmtct_c_rttams_ = . then s_ai_naive_no_pmtct_c_rttams_ = 0;

s_mcirc_1549m = s_mcirc_1519m + s_mcirc_2024m + s_mcirc_2529m + s_mcirc_3034m + s_mcirc_3539m + s_mcirc_4044m + s_mcirc_4549m ;
s_mcirc_3039m = s_mcirc_3034m + s_mcirc_3539m;
s_mcirc_4049m = s_mcirc_4044m + s_mcirc_4549m;

s_vmmc1549m = s_vmmc1519m + s_vmmc2024m + s_vmmc2529m + s_vmmc3034m + s_vmmc3539m + s_vmmc4044m + s_vmmc4549m ;
s_vmmc3039m = s_vmmc3034m + s_vmmc3539m;
s_vmmc4049m = s_vmmc4044m + s_vmmc4549m;

s_hiv1524m = s_hiv1519m + s_hiv2024m ;
s_hiv1524w = s_hiv1519w + s_hiv2024w ;

s_hivge15m = s_hiv1564m + s_hiv6569m + s_hiv7074m + s_hiv7579m + s_hiv8084m + s_hiv85plm ;
s_hivge15w = s_hiv1564w + s_hiv6569w + s_hiv7074w + s_hiv7579w + s_hiv8084w + s_hiv85plw ;
s_hivge15 = s_hivge15m + s_hivge15w ;

s_hiv65plm = s_hiv6569m + s_hiv7074m + s_hiv7579m + s_hiv8084m + s_hiv85plm ;
s_hiv65plw = s_hiv6569w + s_hiv7074w + s_hiv7579w + s_hiv8084w + s_hiv85plw ;

s_ageg65plm = s_ageg6569m + s_ageg7074m + s_ageg7579m + s_ageg8084m + s_ageg85plm ;
s_ageg65plw = s_ageg6569w + s_ageg7074w + s_ageg7579w + s_ageg8084w + s_ageg85plw ;

s_onart_m50pl = s_onart_m5054_ + s_onart_m5559_ + s_onart_m6064_ + s_onart_m6569_	+ s_onart_m7074_ + s_onart_m7579_ + s_onart_m8084_ + s_onart_m85pl_	;
s_onart_w50pl = s_onart_w5054_ + s_onart_w5559_ + s_onart_w6064_ + s_onart_w6569_	+ s_onart_w7074_ + s_onart_w7579_ + s_onart_w8084_ + s_onart_w85pl_	;

s_hiv = s_hivge15 ;
s_alive = s_alive_m + s_alive_w ;



* ================================================================================= ;
/* outputs for ami analysis */
* ================================================================================= ;

/* demography */
* n_alive;						n_alive = s_alive * sf;
* n_alive_w;					n_alive_w = s_alive_w * sf;
* n_alive_m;					n_alive_m = s_alive_m * sf;

* p_hard_reach;					p_hard_reach = s_hard_reach / s_alive;


/* hiv */
* n_hiv;						n_hiv = s_hivge15 * sf;
* n_hiv1549_;					n_hiv1549_ = s_hiv1549 * sf;
* n_hiv1564_;					n_hiv1564_ = s_hiv1564 * sf;
* n_hiv1549w;					n_hiv1549w = s_hiv1549w * sf;
* n_hiv1564w;					n_hiv1564w = s_hiv1564w * sf;
* n_hiv1549m;					n_hiv1549m = s_hiv1549m * sf;
* n_hiv1564m;					n_hiv1564m = s_hiv1564m * sf;


/* sexual behaviour */
* gender_r_newp;				gender_r_newp = s_m_newp / s_w_newp; log_gender_r_newp  = log(gender_r_newp);
* p_newp_ge1_;					p_newp_ge1_ = s_newp_ge1 / s_alive1564 ;
* p_newp_ge5_;					p_newp_ge5_ = s_newp_ge5 / s_alive1564 ;
* av_newp_ge1_;					av_newp_ge1_ = s_newp / s_newp_ge1 ;

* av number of newp amongst people with newp ge 1, exlcuding sw;
* av_newp_ge1_non_sw;			av_newp_ge1_non_sw = (s_newp - s_newp_sw) / (s_newp_ge1 - (s_sw_newp_cat2 + s_sw_newp_cat3 +s_sw_newp_cat4 +s_sw_newp_cat5));

* p_newp_ge1_age1549_;			p_newp_ge1_age1549_ = (s_w1549_newp_ge1 + s_m1549_newp_ge1) / (s_alive1549_w + s_alive1549_m) ;

* p_m_newp_ge1_age1549_;		p_m_newp_ge1_age1549_ = (s_m1549_newp_ge1) / (s_alive1549_m) ;
* p_w_newp_ge1_age1549_;		p_w_newp_ge1_age1549_ = (s_w1549_newp_ge1) / (s_alive1549_w) ;

* p_1524_newp_ge1_;				p_1524_newp_ge1_ = ( s_m1524_newp_ge1 + s_m1524_newp_ge1 ) 
									/ (s_ageg1517m + s_ageg1819m + s_ageg1519m + s_ageg2024m + s_ageg1517w + s_ageg1819w + s_ageg1519w + s_ageg2024w ) ;
* p_ep;							p_ep = s_ep / s_alive1564 ;


/* prevalence */
* prevalence1549_;				prevalence1549_ = (s_hiv1549w  + s_hiv1549m ) / (s_alive1549_w + s_alive1549_m);
* prevalence1549m;				prevalence1549m = s_hiv1549m  / s_alive1549_m ;
* prevalence1549w;				prevalence1549w = s_hiv1549w  / s_alive1549_w ;
* prevalence15pl;				prevalence15pl = s_hivge15 / s_alive;
* prevalence1524w;				prevalence1524w =  s_hiv1524w  / (s_ageg1519w + s_ageg2024w) ;
* prevalence1524m;				prevalence1524m =  s_hiv1524m  / (s_ageg1519m + s_ageg2024m) ;
* prevalence_sw;				prevalence_sw = s_hiv_sw / s_sw_1564; 
* prevalence_hiv_preg;			prevalence_hiv_preg = s_hiv_pregnant / s_pregnant ;
* prevalence_vg1000_;			if s_alive > 0 then prevalence_vg1000_ = s_vg1000 / s_alive;
* prevalence_vg1000_1549_;		prevalence_vg1000_1549_ = s_vg1000_1549 / (s_alive1549_w + s_alive1549_m);


/* incidence */
* n_infection;					n_infection  = s_primary * 4 * sf;
* n_infection_incl_mtct;		n_infection_incl_mtct = (s_primary + s_mtct) * 4 * sf;			* s_mtct defined above - MTCT during pregnancy or breastfeeding;
* n_new_inf1549m;				n_new_inf1549m = s_primary1549m * 4 * sf;
* n_new_inf1549w;				n_new_inf1549w = s_primary1549w * 4 * sf;
* n_new_inf1549_;				n_new_inf1549_ = s_primary1549 * 4 * sf;

* incidence1549_;				incidence1549_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);			* per 100 py;
* incidence1549w;				incidence1549w = 100 * (s_primary1549w * 4) / (s_alive1549_w  - s_hiv1549w  + s_primary1549w);
* incidence1549m;				incidence1549m = 100 * (s_primary1549m * 4) / (s_alive1549_m  - s_hiv1549m  + s_primary1549m);
* incidence1564_;               incidence1564_ = 100 * (s_primary * 4) / (s_alive1564  - s_hiv1564  + s_primary);
* incidence1524_;				incidence1524_ = 100 * ( (s_primary1519w + s_primary2024w + s_primary1519m + s_primary2024m) * 4) / 
									(s_ageg1519w + s_ageg2024w + s_ageg1519m + s_ageg2024m - s_hiv1519w - s_hiv2024w  - s_hiv1519m - s_hiv2024m 
										+ s_primary1519w + s_primary2024w+ s_primary1519m + s_primary2024m);
* incidence1524w;				incidence1524w = 100 * ( (s_primary1519w + s_primary2024w) * 4) / 
									(s_ageg1519w + s_ageg2024w - s_hiv1519w - s_hiv2024w + s_primary1519w + s_primary2024w);
* incidence1524m;				incidence1524m = 100 * ( (s_primary1519m + s_primary2024m) * 4) / 
									(s_ageg1519m + s_ageg2024m - s_hiv1519m - s_hiv2024m + s_primary1519m + s_primary2024m);
* incidence_sw;					if (s_sw_1564  - s_hiv_sw  + s_primary_sw) gt 0 then incidence_sw = 100 * (s_primary_sw * 4) / (s_sw_1564  - s_hiv_sw  + s_primary_sw);

** QUERY - add incidence in newborns (use s_give_birth_with_hiv, s_birth_with_inf_child, s_hiv_breastfeeding, s_child_infected_breastfeeding);


/* deaths */
* n_death;						n_death = s_dead * 4 * sf;
* n_death_hiv;					n_death_hiv = s_death_hiv * 4 * sf;
* n_death_hiv_w;				n_death_hiv_w = s_death_hiv_w * 4 * sf;
* n_death_hiv_m;				n_death_hiv_m = s_death_hiv_m * 4 * sf;
* n_dead_hivrel_onart;			n_dead_hivrel_onart = s_dead_hivrel_onart * 4 * sf ;

* aids_death_rate;				if s_hivge15 gt 0 then aids_death_rate = 100 * (s_death_hivrel * 4) / s_hivge15 ;	* per 100 py; * dcause=1;
* death_rate_onart;				if s_onart gt 0 then death_rate_onart = 100 * (s_dead_onart * 4) / s_onart ;

* death_rate_hiv; 				if s_hivge15 > 0 then death_rate_hiv = 100 * (s_death_hiv * 4) / s_hivge15;			* per 100 py; * rdcause=1;
* death_rate_hiv_w;				if s_hivge15w > 0 then death_rate_hiv_w = 100 * (s_death_hiv_w * 4) / s_hivge15w;
* death_rate_hiv_m;				if s_hivge15m > 0 then death_rate_hiv_m = 100 * (s_death_hiv_m * 4) / s_hivge15m;


/* pregnancy and births */
* n_give_birth_w_hiv;			n_give_birth_w_hiv = s_give_birth_with_hiv * 4 * sf;
* p_w_giv_birth_this_per;		p_w_giv_birth_this_per = s_pregnant / s_alive1564_w;
* n_mtct;						n_mtct = (s_birth_with_inf_child + s_child_infected_breastfeeding) * 4 * sf;
* n_birth_with_inf_child;		n_birth_with_inf_child = s_birth_with_inf_child * 4 * sf;
* p_mtct_birth;					if s_give_birth_with_hiv > 0 then p_mtct_birth = s_birth_with_inf_child / s_give_birth_with_hiv  ;
* p_mtct_breastfeeding;			if s_hiv_breastfeeding > 0 then p_mtct_breastfeeding = s_child_infected_breastfeeding * 4 / s_hiv_breastfeeding  ;	* QUERY - * 4 for annual proportion? ;
* p_mtct;						if (s_give_birth_with_hiv > 0 or s_hiv_breastfeeding > 0) then 
								p_mtct = (s_birth_with_inf_child + s_child_infected_breastfeeding * 4) / (s_give_birth_with_hiv + s_hiv_breastfeeding) ;


/* testing */
* n_tested;						n_tested = s_tested * 4 * sf ;				* QUERY - these were previously number tested per 3 months (without *4) but are now annual;
* n_tested_m;					n_tested_m = s_tested_m * 4 * sf ;
* n_tested_w;					n_tested_w = s_tested_f * 4 * sf ;
* n_tested_sw;					n_tested_sw = s_tested_sw * 4 * sf ;

* p_tested;						p_tested = s_tested / s_alive;				* QUERY - not * 4 because ppl can be retested? ;
* p_tested_incl_self;			p_tested_incl_self = (s_tested + s_self_tested) / s_alive;

* p_tested_past_year_1549m;		if s_alive1549_m - s_diag_m1549_ > 0 then p_tested_past_year_1549m = s_tested_4p_m1549_ /  (s_alive1549_m - s_diag_m1549_) ;
* p_tested_past_year_1549w;		if s_alive1549_w - s_diag_w1549_ > 0 then p_tested_past_year_1549w = s_tested_4p_w1549_ /  (s_alive1549_w - s_diag_w1549_) ;

* n_self_tested;				n_self_tested = s_self_tested * 4 * sf ;	* QUERY - * 4? ;

* test_prop_positive;			if s_tested gt 0 then test_prop_positive = s_diag_this_period / s_tested;


/* diagnosis */
* p_diag;						if s_hiv1564  > 0 then p_diag = s_diag / s_hiv     ;  
* p_diag_w;						if s_hivge15w  > 0 then p_diag_w = s_diag_w / s_hivge15w ;  p_diag_w = p_diag_w * 100;
* p_diag_m;						if s_hivge15m  > 0 then p_diag_m = s_diag_m / s_hivge15m ;  p_diag_m = p_diag_m * 100;
* p_diag_sw;					if s_sw_1564 > 0 then p_diag_sw = s_diag_sw / s_sw_1564; 

* prop_diag_infection_1yr;		prop_diag_infection_1yr = s_year_1_infection_diag / s_year_1_infection ;	* of people alive and within 1 year of infection, proportion diagnosed ;


/* art */
* n_onart;						n_onart   = s_onart * sf;
* n_onart_w;					n_onart_w = s_onart_w * sf;
* n_onart_m;					n_onart_m = s_onart_m * sf;

* p_onart;						if s_hivge15 gt 0 then p_onart = s_onart / s_hivge15; 
* p_onart_w;					if s_hivge15w gt 0 then p_onart_w = s_onart_w / s_hivge15w;
* p_onart_m;					if s_hivge15m gt 0 then p_onart_m = s_onart_m / s_hivge15m;
* p_onart_sw;					if s_onart_gt6m_iicu_sw gt 0 then p_onart_sw = s_onart_sw / s_onart_gt6m_iicu_sw;

* p_onart_diag;					if s_diag > 0 then p_onart_diag = s_onart_iicu / s_diag;
* p_onart_diag_w;				if s_diag_w > 0 then p_onart_diag_w = s_onart_w / s_diag_w;
* p_onart_diag_m;				if s_diag_m > 0 then p_onart_diag_m = s_onart_m / s_diag_m;
* p_onart_diag_sw;				if s_diag_sw > 0 then p_onart_diag_sw = s_onart_sw / s_diag_sw;

* n_art_initiation;				n_art_initiation = s_art_initiation * 4 * sf;
* n_restart;					n_restart = s_restart * 4 * sf;


/* cd4 and hiv-related conditions */
* n_adc;						n_adc = s_adc * 4 * sf;									
* n_pcp_p;						n_pcp_p = s_pcp_p * sf;
* n_cd4_lt200_;					n_cd4_lt200_ = (s_cd4_g1 + s_cd4_g2 + s_cd4_g3) * sf; 
* n_cd4_lt50_;					n_cd4_lt50_ = s_cd4_g1 * sf; 


/* viral suppression */

* p_onart_vl1000_;				if s_onart_gt6m_iicu   > 0 then p_onart_vl1000_ = s_vl1000_art_gt6m_iicu / s_onart_gt6m_iicu ;
* p_onart_vl1000_w;				if s_onart_gt6m_iicu_w   > 0 then p_onart_vl1000_w = s_vl1000_art_gt6m_iicu_w / s_onart_gt6m_iicu_w ; 
* p_onart_vl1000_m;				if s_onart_gt6m_iicu_m   > 0 then p_onart_vl1000_m = s_vl1000_art_gt6m_iicu_m / s_onart_gt6m_iicu_m ; 
* p_onart_vl1000_sw;			if s_onart_gt6m_iicu_sw > 0 then p_onart_vl1000_sw = s_vl1000_art_gt6m_iicu_sw / s_onart_gt6m_iicu_sw ;

* p_vl1000_art_12m;				if s_art_12m > 0 then p_vl1000_art_12m = s_vl1000_art_12m / s_art_12m ;
* p_vl1000_art_12m_onart;		if s_art_12m_onart > 0 then p_vl1000_art_12m_onart = s_vl1000_art_12m_onart / s_art_12m_onart ;

* p_vg1000_, p_vl1000_;			if s_hivge15  > 0 then p_vg1000_ = s_vg1000 / s_hivge15 ;  p_vl1000_ = 1- p_vg1000_ ;
* p_vg1000_w, p_vl1000_w;		if s_hivge15w  > 0 then p_vg1000_w = s_vg1000_w / s_hivge15w ;  p_vl1000_w = 1- p_vg1000_w ;
* p_vg1000_m, p_vl1000_m;		if s_hivge15m  > 0 then p_vg1000_m = s_vg1000_m / s_hivge15m ;  p_vl1000_m = 1- p_vg1000_m ;

* p_diag_vl1000_;				p_diag_vl1000_ = s_diag_vl1000 / s_diag;


/* sw and key pops*/
* n_sw_1564_;					n_sw_1564_ = s_sw_1564 * sf;
* n_sw_1549_;					n_sw_1549_ = s_sw_1549 * sf;
* prop_w_1549_sw;				if s_alive1549_w gt 0 then prop_w_1549_sw = s_sw_1549 / s_alive1549_w ;
* prop_w_1564_sw;				if s_alive1564_w gt 0 then prop_w_1564_sw = s_sw_1564 / s_alive1564_w ;
* prop_w_ever_sw;				if s_alive_w gt 0 then prop_w_ever_sw = s_ever_sw / s_alive_w ;
* prop_sw_program_visit;		prop_sw_program_visit = s_sw_program_visit / s_sw_1564 ;

* n_msm;						n_msm = s_msm * sf;
* n_pwid;						n_pwid = s_pwid * sf;
* n_plw;						n_plw = s_plw * sf;
* n_agyw;						n_agyw = (s_ageg1519w + s_ageg2024w) * sf;


/* vmmc */
* n_mcirc1549_;					n_mcirc1549_ = s_mcirc_1549m * 4 * sf;
* p_mcirc;						p_mcirc = s_mcirc / s_alive_m ;
* p_mcirc_1549m;				p_mcirc_1549m = s_mcirc_1549m / s_ageg1549m ;

* n_vmmc1549_;					n_vmmc1549_ = s_vmmc1549m * 4 * sf;
* p_vmmc;						p_vmmc = s_vmmc / s_alive_m ;
* p_vmmc_1549m;					p_vmmc_1549m = s_vmmc1549m / s_ageg1549m ;


/* dalys */
* QUERY - add daly outputs here? or are they above? ;


/* costs */
* see above ;
* cost;
* dcost;
* dcost_per_person;				dcost_per_person = dcost / s_alive;		* QUERY - check dcost is already * 4 * sf;


/* prep outputs*/

* number;
* n_prep_any;					n_prep_any = s_prep_any * sf;
* n_prep_oral;					n_prep_oral = s_prep_oral * sf;
* n_prep_cab;					n_prep_cab = s_prep_cab * sf;
* n_prep_len;					n_prep_len = s_prep_len * sf;
* n_prep_ami;					n_prep_ami = s_prep_ami * sf;

* n_prep_len_injection;			n_prep_len_injection = s_prep_len_injection * 4 * sf;		* number of injections given per year;

* n_prep_ever;					n_prep_ever = s_prep_any_ever * sf;

* n_prep_sw;					n_prep_sw = s_onprep_sw * sf;
* n_prep_msm;					n_prep_msm = s_onprep_msm * sf;
* n_prep_pwid;					n_prep_pwid = s_onprep_pwid * sf;
* n_prep_plw;					n_prep_plw = s_prep_any_plw * sf;
* n_prep_w_1524_;				n_prep_w_1524_ = s_prep_any_w_1524 * sf;

* proportion;
* prop_1564_onprep;				prop_1564_onprep =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564m_onprep;			prop_1564m_onprep =   max(s_onprep_m, 0) / (s_alive1564_m - s_hiv1564m) ;
* prop_1564w_onprep;			prop_1564w_onprep =   max(s_onprep_w, 0) / (s_alive1564_w - s_hiv1564w) ;

* prop_1549_onprep;				prop_1549_onprep =   max(s_prep_any, 0) / ((s_alive1549_w + s_alive1549_m) - s_hiv1549)  ;

* prop_w_1524_onprep;			prop_w_1524_onprep = s_onprep_1524w / ((s_ageg1519w + s_ageg2024w) - s_hiv1524w) ;
* prop_sw_onprep; 				if (s_sw_1564 - s_hiv_sw) gt 0 then prop_sw_onprep = max(s_onprep_sw, 0) / (s_sw_1564 - s_hiv_sw) ;

* prop_1564_hivneg_onprep;		prop_1564_hivneg_onprep =   max((s_prep_any -s_hiv1_prep_any), 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564) ;
* prop_hivneg_onprep;			prop_hivneg_onprep =   max((s_prep_any -s_hiv1_prep_any), 0) / (s_alive - s_hiv) ;

* prop_prep_oral ; 				if s_prep_any > 0 then prop_prep_oral = s_prep_oral / s_prep_any ;
* prop_prep_cab ; 				if s_prep_any > 0 then prop_prep_cab = s_prep_cab / s_prep_any ;
* prop_prep_len ; 				if s_prep_any > 0 then prop_prep_len = s_prep_len / s_prep_any ;
* prop_prep_ami ; 				if s_prep_any > 0 then prop_prep_ami = s_prep_ami / s_prep_any ;

* proportion of those on prep who have ge 1 newp in the period ;
* p_prep_newp ;					if s_prep_any > 0 then p_prep_newp = (s_newp_this_per_hivneg_m_prep + s_newp_this_per_hivneg_w_prep) / s_prep_any ; 

* p_prep_any_ever;				p_prep_any_ever = s_prep_any_ever / s_alive;


*initiations;
* n_prep_any_first_start;			n_prep_any_first_start = s_prep_any_first_start * 4 * sf; 				* first ever prep start;	* QUERY - check *4s? JAS Nov2026;
* n_prep_oral_first_start;			n_prep_oral_first_start = s_prep_oral_first_start * 4 * sf; 
* n_prep_cab_first_start;			n_prep_cab_first_start = s_prep_cab_first_start * 4 * sf; 
* n_prep_len_first_start;			n_prep_len_first_start = s_prep_len_first_start * 4 * sf; 
* n_prep_ami_first_start;			n_prep_ami_first_start = s_prep_ami_first_start * 4 * sf; 

* n_prep_any_start;					n_prep_any_start = s_prep_any_start * 4 * sf ;							* prep starts for any reason - first start / switching / restarting;
* n_prep_oral_start;				n_prep_oral_start = s_prep_oral_start * 4 * sf ;
* n_prep_cab_start;					n_prep_cab_start = s_prep_cab_start * 4 * sf ;
* n_prep_len_start;					n_prep_len_start = s_prep_len_start * 4 * sf ;
* n_prep_ami_start;					n_prep_ami_start = s_prep_ami_start * 4 * sf ;

* n_start_restart_prep_oral; 		n_start_restart_prep_oral = s_start_restart_prep_oral * 4 * sf ;		* start or restart following discontinuation by choice (not re-eligible);			* note truncated oral to ora for length;
* n_start_restart_prep_cab; 		n_start_restart_prep_cab = s_start_restart_prep_cab * 4 * sf ;
* n_start_restart_prep_len; 		n_start_restart_prep_len = s_start_restart_prep_len * 4 * sf ;
* n_start_restart_prep_ami; 		n_start_restart_prep_ami = s_start_restart_prep_ami * 4 * sf ;


* n_started_prep_any_hiv;			n_started_prep_any_hiv = s_started_prep_any_hiv * 4 * sf ;				* starting / switching / restarting for any reason with hiv;
* n_started_prep_ora_hiv;			n_started_prep_ora_hiv = s_started_prep_oral_hiv * 4 * sf ;				* note truncated oral to ora for length;
* n_started_prep_cab_hiv;			n_started_prep_cab_hiv = s_started_prep_cab_hiv * 4 * sf ;
* n_started_prep_len_hiv;			n_started_prep_len_hiv = s_started_prep_len_hiv * 4 * sf ;
* n_started_prep_ami_hiv;			n_started_prep_ami_hiv = s_started_prep_ami_hiv * 4 * sf ;

* n_start_rest_prep_ora_hiv; 		n_start_rest_prep_ora_hiv = s_start_restart_prep_oral_hiv * 4 * sf ;	* start or restart following discontinuation by choice (not re-eligible) with hiv;
* n_start_rest_prep_cab_hiv; 		n_start_rest_prep_cab_hiv = s_start_restart_prep_cab_hiv * 4 * sf ;
* n_start_rest_prep_len_hiv; 		n_start_rest_prep_len_hiv = s_start_restart_prep_len_hiv * 4 * sf ;
* n_start_rest_prep_ami_hiv; 		n_start_rest_prep_ami_hiv = s_start_restart_prep_ami_hiv * 4 * sf ;

* n_start_rest_prep_oral_1o;		n_start_rest_prep_oral_1o = s_start_restart_prep_oral_prim * 4 * sf ;	* 1o = primary;
* n_start_rest_prep_cab_1o;			n_start_rest_prep_cab_1o = s_start_restart_prep_cab_prim * 4 * sf ;
* n_start_rest_prep_len_1o; 		n_start_rest_prep_len_1o = s_start_restart_prep_len_prim * 4 * sf ;
* n_start_rest_prep_ami_1o; 		n_start_rest_prep_ami_1o = s_start_restart_prep_ami_prim * 4 * sf ;

* n_prep_start_xtest;				n_prep_start_xtest = s_prep_start_untested * 4 * sf;		* note xtest = untested;
* n_prep_start_xtest_pos; 			n_prep_start_xtest_pos = s_prep_start_untested_hivpos * 4 * sf;
* n_prep_rest_xtest;				n_prep_rest_xtest = s_prep_restart_untested * 4 * sf;	
* n_prep_rest_xtest_pos;			n_prep_rest_xtest_pos = s_prep_restart_untested_hivpos * 4 * sf;

* inc_prep_any_start;				inc_prep_any_start = s_prep_any_start * 4 / s_alive ;		* QUERY - inc among all 15+;;
* inc_prep_any_start_w;				inc_prep_any_start_w = s_prep_any_start_w * 4 / s_alive_w;
* inc_prep_any_start_m;				inc_prep_any_start_m = s_prep_any_start_m * 4 / s_alive_m;

* inc_prep_ami_start;				inc_prep_ami_start = s_prep_ami_start * 4 / s_alive ;
* inc_prep_ami_start_w;				inc_prep_ami_start_w = s_prep_ami_start_w * 4 / s_alive_w;
* inc_prep_ami_start_m;				inc_prep_ami_start_m = s_prep_ami_start_m * 4 / s_alive_m;


* switching;
* n_switch_prep_from_oral ; 	n_switch_prep_from_oral = s_switch_prep_from_oral  * 4 * sf;
* n_switch_prep_from_cab ;		n_switch_prep_from_cab = s_switch_prep_from_cab * 4 * sf ;
* n_switch_prep_from_len ;		n_switch_prep_from_len = s_switch_prep_from_len * 4 * sf ;
* n_switch_prep_from_ami ;		n_switch_prep_from_ami = s_switch_prep_from_ami * 4 * sf ;

* n_switch_prep_to_oral ; 		n_switch_prep_to_oral = s_switch_prep_to_oral * 4 * sf ;
* n_switch_prep_to_cab ;		n_switch_prep_to_cab = s_switch_prep_to_cab * 4 * sf ;
* n_switch_prep_to_len ;		n_switch_prep_to_len = s_switch_prep_to_len * 4 * sf ;
* n_switch_prep_to_ami ;		n_switch_prep_to_ami = s_switch_prep_to_ami * 4 * sf ;


* eligibility;
* p_elig_prep;   				p_elig_prep = s_prep_any_elig / (s_alive1564 - s_hiv1564);
* p_prep_elig_past_year;		p_prep_elig_past_year = s_prep_any_elig_past_year / ((s_alive1564_w + s_alive1564_m) - s_hiv1564);
* p_prep_elig_past_5year;		p_prep_elig_past_5year = s_prep_any_elig_past_5year / ((s_alive1564_w + s_alive1564_m) - s_hiv1564);
* prop_elig_on_prep;			if s_prep_any_elig > 0 then prop_elig_on_prep = s_prep_any / s_prep_any_elig ;
								if s_prep_any_elig = 0 then prop_elig_on_prep = 0;
* prop_elig_on_prep_ami;		if s_prep_any_elig > 0 then prop_elig_on_prep_ami = s_prep_ami / s_prep_any_elig ;
								if s_prep_any_elig = 0 then prop_elig_on_prep_ami = 0;

* p_elig_all_prep_criteria;		p_elig_all_prep_criteria = s_all_prep_criteria / s_prep_any_elig;
* p_elig_prep_cri_hivneg;		p_elig_prep_cri_hivneg = s_all_prep_criteria_hivneg / s_prep_elig_hivneg;
* p_elig_hivneg_onprep;			p_elig_hivneg_onprep = s_prep_elig_hivneg_onprep / s_prep_elig_hivneg;

* p_prep_elig_onprep_oral;		p_prep_elig_onprep_oral = s_prep_elig_onprep_oral / s_prep_elig_hivneg_onprep ;
* p_prep_elig_onprep_cab;		p_prep_elig_onprep_cab = s_prep_elig_onprep_cab / s_prep_elig_hivneg_onprep ;
* p_prep_elig_onprep_len;		p_prep_elig_onprep_len = s_prep_elig_onprep_len / s_prep_elig_hivneg_onprep ;
* p_prep_elig_onprep_ami;		p_prep_elig_onprep_ami = s_prep_elig_onprep_ami / s_prep_elig_hivneg_onprep ;

* n_elig_prep_w_1524_;			n_elig_prep_w_1524_ = s_elig_prep_any_w_1524  * sf;

* targeting / prevention;
* p_newp_this_per_prep;			p_newp_this_per_prep = s_newp_this_per_prep / s_newp_this_per_hivneg ;  * newp this per means at least one newp ;
* p_newp_prep;					p_newp_prep = s_prep_newp / (s_m_newp + s_w_newp) ;  	* proportion of all newp for which person is on prep;
* p_newp_prep_hivneg;			p_newp_prep_hivneg = s_prep_newp / s_newp_hivneg ;  	* proportion of all newp in hiv-ve people for which person is on prep;
* n_prep_primary_prevented;		n_prep_primary_prevented = s_prep_primary_prevented * sf;	* QUERY - check interpretation of prep_primary_prevented;
* p_prep_primary_prevented ; 	p_prep_primary_prevented = s_prep_primary_prevented /(s_prep_reinit_primary + s_prep_init_primary + s_prep_primary_prevented);	
	* QUERY - s_prep_init_primary and s_prep_reinit_primary not defined - does this mean started_prep_any_in_primary? 
	or the four s_start_restart_prep_*_prim (s_start_restart_prep_oral_prim	s_start_restart_prep_cab_prim	s_start_restart_prep_len_prim	s_start_restart_prep_ami_prim) ?;


* QUERY;
** add proportion at risk (sexually active) on any / ami prep ;
/*s_newp_this_per_prep (people with newp ge1 on any prep)*/
/*s_newp_this_per_prep_ami (people with newp ge1 on ami prep)*/
/*s_newp_this_per (people with newp ge1)*/




* hiv on prep;
* n_hiv1_prep;					n_hiv1_prep = s_hiv1_prep_any * sf;
* n_hiv1_prep_oral;				n_hiv1_prep_oral = s_hiv1_prep_oral * sf;
* n_hiv1_prep_cab;				n_hiv1_prep_cab = s_hiv1_prep_cab * sf;
* n_hiv1_prep_len;				n_hiv1_prep_len = s_hiv1_prep_len * sf;
* n_hiv1_prep_ami;				n_hiv1_prep_ami = s_hiv1_prep_ami * sf;

* p_hiv1_prep;					if s_prep_any gt 0 then p_hiv1_prep = s_hiv1_prep_any / s_prep_any ;
* p_hiv1_prep_oral;				if s_prep_oral gt 0 then p_hiv1_prep_oral = s_hiv1_prep_oral / s_prep_oral ;
* p_hiv1_prep_cab;				if s_prep_cab gt 0 then p_hiv1_prep_cab = s_hiv1_prep_cab / s_prep_cab ;
* p_hiv1_prep_len;				if s_prep_len gt 0 then p_hiv1_prep_len = s_hiv1_prep_len / s_prep_len ;
* p_hiv1_prep_ami;				if s_prep_ami gt 0 then p_hiv1_prep_ami = s_hiv1_prep_ami / s_prep_ami ;

* n_infected_on_prep_any; 		n_infected_on_prep_any = s_infected_on_prep_any * 4 * sf ;	* note this output refers to breakthrough infections only (not HIV+ people mistakenly starting prep);
* n_infected_on_prep_oral; 		n_infected_on_prep_oral = s_infected_on_prep_oral * 4 * sf ;
* n_infected_on_prep_cab; 		n_infected_on_prep_cab = s_infected_on_prep_cab * 4 * sf ;
* n_infected_on_prep_len; 		n_infected_on_prep_len = s_infected_on_prep_len * 4 * sf ;
* n_infected_on_prep_ami; 		n_infected_on_prep_ami = s_infected_on_prep_ami * 4 * sf ;

* incidence_prep_elig;			if s_prep_elig_hivneg > 0 then incidence_prep_elig = 100 * (s_primary_prep_elig * 4) / s_prep_elig_hivneg ;		* per 100 py;
* incidence_prep_elig_nu; 		if s_prep_elig_hivneg > 0 then incidence_prep_elig_nu = 100 * ((s_primary_prep_elig - s_primary_prep) * 4) / (s_prep_elig_hivneg - s_prep_any) ;
* incidence_onprep ; 			if s_prep_any > 0 then incidence_onprep  = 100 * (s_primary_prep * 4) / s_prep_any ;


/* split options */

** (A) prep_any_strategy;		* outputs: incidence, number on ami prep, total number on prep;
* incidence1549_A1_;			if change_prep_any_strategy=1 then incidence1549_A1_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_A2_;			if change_prep_any_strategy=2 then incidence1549_A2_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_A3_;			if change_prep_any_strategy=3 then incidence1549_A3_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_A4_;			if change_prep_any_strategy=4 then incidence1549_A4_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;

* n_prep_any_A1_;				if change_prep_any_strategy=1 then n_prep_any_A1_ = s_prep_any * sf;
* n_prep_any_A2_;				if change_prep_any_strategy=2 then n_prep_any_A2_ = s_prep_any * sf;
* n_prep_any_A3_;				if change_prep_any_strategy=3 then n_prep_any_A3_ = s_prep_any * sf;
* n_prep_any_A4_;				if change_prep_any_strategy=4 then n_prep_any_A4_ = s_prep_any * sf;

* n_prep_ami_A1_;				if change_prep_any_strategy=1 then n_prep_ami_A1_ = s_prep_ami * sf;
* n_prep_ami_A2_;				if change_prep_any_strategy=2 then n_prep_ami_A2_ = s_prep_ami * sf;
* n_prep_ami_A3_;				if change_prep_any_strategy=3 then n_prep_ami_A3_ = s_prep_ami * sf;
* n_prep_ami_A4_;				if change_prep_any_strategy=4 then n_prep_ami_A4_ = s_prep_ami * sf;

* prop_1564_onprep_A1_;			if change_prep_any_strategy=1 then prop_1564_onprep_A1_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_A2_;			if change_prep_any_strategy=2 then prop_1564_onprep_A2_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_A3_;			if change_prep_any_strategy=3 then prop_1564_onprep_A3_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_A4_;			if change_prep_any_strategy=4 then prop_1564_onprep_A4_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;

* prop_elig_on_prep_A1_;		if change_prep_any_strategy=1 and s_prep_any_elig > 0 then prop_elig_on_prep_A1_ = s_prep_any / s_prep_any_elig ;
								if change_prep_any_strategy=1 and s_prep_any_elig = 0 then prop_elig_on_prep_A1_ = 0;
* prop_elig_on_prep_A2_;		if change_prep_any_strategy=2 and s_prep_any_elig > 0 then prop_elig_on_prep_A2_ = s_prep_any / s_prep_any_elig ;
								if change_prep_any_strategy=2 and s_prep_any_elig = 0 then prop_elig_on_prep_A2_ = 0;
* prop_elig_on_prep_A3_;		if change_prep_any_strategy=3 and s_prep_any_elig > 0 then prop_elig_on_prep_A3_ = s_prep_any / s_prep_any_elig ;
								if change_prep_any_strategy=3 and s_prep_any_elig = 0 then prop_elig_on_prep_A3_ = 0;
* prop_elig_on_prep_A4_;		if change_prep_any_strategy=4 and s_prep_any_elig > 0 then prop_elig_on_prep_A4_ = s_prep_any / s_prep_any_elig ;
								if change_prep_any_strategy=4 and s_prep_any_elig = 0 then prop_elig_on_prep_A4_ = 0;


** (B) relative ami availability;
* incidence1549_B1_;			if change_prep_ami_avail=1 then incidence1549_B1_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_B2_;			if change_prep_ami_avail=2 then incidence1549_B2_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_B3_;			if change_prep_ami_avail=3 then incidence1549_B3_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_B4_;			if change_prep_ami_avail=4 then incidence1549_B4_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;

* n_prep_any_B1_;				if change_prep_ami_avail=1 then n_prep_any_B1_ = s_prep_any * sf;
* n_prep_any_B2_;				if change_prep_ami_avail=2 then n_prep_any_B2_ = s_prep_any * sf;
* n_prep_any_B3_;				if change_prep_ami_avail=3 then n_prep_any_B3_ = s_prep_any * sf;
* n_prep_any_B4_;				if change_prep_ami_avail=4 then n_prep_any_B4_ = s_prep_any * sf;

* n_prep_ami_B1_;				if change_prep_ami_avail=1 then n_prep_ami_B1_ = s_prep_ami * sf;
* n_prep_ami_B2_;				if change_prep_ami_avail=2 then n_prep_ami_B2_ = s_prep_ami * sf;
* n_prep_ami_B3_;				if change_prep_ami_avail=3 then n_prep_ami_B3_ = s_prep_ami * sf;
* n_prep_ami_B4_;				if change_prep_ami_avail=4 then n_prep_ami_B4_ = s_prep_ami * sf;

* prop_1564_onprep_B1_;			if change_prep_ami_avail=1 then prop_1564_onprep_B1_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_B2_;			if change_prep_ami_avail=2 then prop_1564_onprep_B2_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_B3_;			if change_prep_ami_avail=3 then prop_1564_onprep_B3_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_B4_;			if change_prep_ami_avail=4 then prop_1564_onprep_B4_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;

* prop_elig_on_prep_B1_;		if change_prep_ami_avail=1 and s_prep_any_elig > 0 then prop_elig_on_prep_B1_ = s_prep_any / s_prep_any_elig ;
								if change_prep_ami_avail=1 and s_prep_any_elig = 0 then prop_elig_on_prep_B1_ = 0;
* prop_elig_on_prep_B2_;		if change_prep_ami_avail=2 and s_prep_any_elig > 0 then prop_elig_on_prep_B2_ = s_prep_any / s_prep_any_elig ;
								if change_prep_ami_avail=2 and s_prep_any_elig = 0 then prop_elig_on_prep_B2_ = 0;
* prop_elig_on_prep_B3_;		if change_prep_ami_avail=3 and s_prep_any_elig > 0 then prop_elig_on_prep_B3_ = s_prep_any / s_prep_any_elig ;
								if change_prep_ami_avail=3 and s_prep_any_elig = 0 then prop_elig_on_prep_B3_ = 0;
* prop_elig_on_prep_B4_;		if change_prep_ami_avail=4 and s_prep_any_elig > 0 then prop_elig_on_prep_B4_ = s_prep_any / s_prep_any_elig ;
								if change_prep_ami_avail=4 and s_prep_any_elig = 0 then prop_elig_on_prep_B4_ = 0;


** (C) testing policy;			* outputs: incidence, number of tests, number of self-tests, number on ami prep, total number on prep;
* incidence1549_C0_;			if prep_testing_policy=0 then incidence1549_C0_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* incidence1549_C1_;			if prep_testing_policy=1 then incidence1549_C1_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;

* n_tested_C0_;					if prep_testing_policy=0 then n_tested_C0_ = s_tested * 4 * sf ;	* QUERY - these were previously number tested per 3 months but are now annual;
* n_tested_C1_;					if prep_testing_policy=1 then n_tested_C1_ = s_tested * 4 * sf ;	* QUERY - these were previously number tested per 3 months but are now annual;

* n_self_tested_C0_;			if prep_testing_policy=0 then n_self_tested_C0_ = s_self_tested * 4 * sf ;	* QUERY - * 4? ;
* n_self_tested_C1_;			if prep_testing_policy=1 then n_self_tested_C1_ = s_self_tested * 4 * sf ;	* QUERY - * 4? ;

* n_prep_start_xtest_C0_;		if prep_testing_policy=0 then n_prep_start_xtest_C0_ = s_prep_start_untested * 4 * sf;
* n_prep_start_xtest_C1_;		if prep_testing_policy=1 then n_prep_start_xtest_C1_ = s_prep_start_untested * 4 * sf;

* n_prep_start_xtest_pos_C0_;	if prep_testing_policy=0 then n_prep_start_xtest_pos_C0_ = s_prep_start_untested_hivpos * 4 * sf;
* n_prep_start_xtest_pos_C1_;	if prep_testing_policy=1 then n_prep_start_xtest_pos_C1_ = s_prep_start_untested_hivpos * 4 * sf;

* n_prep_rest_xtest_C0_;		if prep_testing_policy=0 then n_prep_rest_xtest_C0_ = s_prep_restart_untested * 4 * sf;	
* n_prep_rest_xtest_C1_;		if prep_testing_policy=1 then n_prep_rest_xtest_C1_ = s_prep_restart_untested * 4 * sf;	

* n_prep_rest_xtest_pos_C0_;	if prep_testing_policy=0 then n_prep_rest_xtest_pos_C0_ = s_prep_restart_untested_hivpos * 4 * sf;
* n_prep_rest_xtest_pos_C1_;	if prep_testing_policy=1 then n_prep_rest_xtest_pos_C1_ = s_prep_restart_untested_hivpos * 4 * sf;

* n_prep_any_C0_;				if prep_testing_policy=0 then n_prep_any_C0_ = s_prep_any * sf;
* n_prep_any_C1_;				if prep_testing_policy=1 then n_prep_any_C1_ = s_prep_any * sf;

* n_prep_ami_C0_;				if prep_testing_policy=0 then n_prep_ami_C0_ = s_prep_ami * sf;
* n_prep_ami_C1_;				if prep_testing_policy=1 then n_prep_ami_C1_ = s_prep_ami * sf;

* prop_1564_onprep_C0_;			if prep_testing_policy=0 then prop_1564_onprep_C0_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_1564_onprep_C1_;			if prep_testing_policy=1 then prop_1564_onprep_C1_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;

* prop_elig_on_prep_C0_;		if prep_testing_policy=0 and s_prep_any_elig > 0 then prop_elig_on_prep_C0_ = s_prep_any / s_prep_any_elig ;
								if prep_testing_policy=0 and s_prep_any_elig = 0 then prop_elig_on_prep_C0_ = 0;
* prop_elig_on_prep_C1_;		if prep_testing_policy=1 and s_prep_any_elig > 0 then prop_elig_on_prep_C1_ = s_prep_any / s_prep_any_elig ;
								if prep_testing_policy=1 and s_prep_any_elig = 0 then prop_elig_on_prep_C1_ = 0;


* defaults on all options;
* incidence1549_D0_;			if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 then incidence1549_D0_ = 100 * (s_primary1549 * 4) / (s_alive1549 - s_hiv1549  + s_primary1549);		* per 100 py;
* n_prep_any_D0_;				if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 then n_prep_any_D0_ = s_prep_any * sf;
* n_prep_ami_D0_;				if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 then n_prep_ami_D0_ = s_prep_ami * sf;
* prop_1564_onprep_D0_;			if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 then prop_1564_onprep_D0_ =   max(s_prep_any, 0) / ((s_alive1564_w + s_alive1564_m) - s_hiv1564)  ;
* prop_elig_on_prep_D0_;		if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 and s_prep_any_elig > 0 then prop_elig_on_prep_D0_ = s_prep_any / s_prep_any_elig ;
								if change_prep_any_strategy=1 and change_prep_ami_avail=1 and prep_testing_policy=0 and s_prep_any_elig = 0 then prop_elig_on_prep_D0_ = 0;



keep 

run cald option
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
n_prep_any_C0_ n_prep_any_C1_ n_prep_ami_C0_ n_prep_ami_C1_ prop_1564_onprep_C0_ prop_1564_onprep_C1_ prop_elig_on_prep_C0_ prop_elig_on_prep_C1_
incidence1549_D0_ n_prep_any_D0_ n_prep_ami_D0_ prop_1564_onprep_D0_ prop_elig_on_prep_D0_

;
run;

proc sort data=y;by run option;run;

proc contents; run;

* l.base is the long file after adding in newly defined variables and selecting only variables of interest - will read this in to graph program;


* todo:  check on when branching to options occurs;

/*proc freq; tables cald option; where cald=2026.00; run;*/
/*proc freq; tables cald option; where cald=2026.25; run;*/
/*proc freq; tables cald option; where cald=2026.50; run;*/
/*proc freq; tables cald option; where cald=2026.75; run;*/
/*proc freq; tables cald option; where cald=2027.00; run;*/
/*proc freq; tables cald option; where cald=2027.25; run;*/
/*proc freq; tables cald option; where cald=2027.50; run;*/
/*proc freq; tables cald option; where cald=2027.75; run;*/
/*proc freq; tables cald option; where cald=2028.00; run;*/
/*proc freq; tables cald option; where cald=2028.25; run;*/
/*proc freq; tables cald option; where cald=2028.50; run;*/



data    a.l_alimatravir; set y;  run;
proc freq data=a.l_alimatravir; table option; where cald=2030;run;

/*proc means data=a.alimatravir n nmiss sum; var s_prep_start_untested; class option; run;*/
/*proc means data=a.l_alimatravir n nmiss sum; var n_prep_start_xtest; class option; run;*/

/* STOP HERE TO GO TO GRAPHS FILE */




* ---------------------------------------------------------------------------------------------------------;


data y ; set a.l_alimatravir; 


  options nomprint;
  option nospool;

***Macro var used to calcuate cumulative means across specified periods and transpose to one line per run;
* user to decide what years and year ranges to include ;

%macro var(v=);

* &v ;

data e; set y; keep &v run cald option ;

proc means  noprint data=e; var &v; output out=y_19 mean= &v._19; by run ; where 2019.00 <= cald <= 2019.75; 
proc means  noprint data=e; var &v; output out=y_24 mean= &v._24; by run ; where 2024.00 <= cald <= 2024.75; 
proc means  noprint data=e; var &v; output out=y_25 mean= &v._25; by run ; where 2025.00 <= cald <= 2025.75; 
proc means  noprint data=e; var &v; output out=y_26 mean= &v._26; by run ; where 2026.00 <= cald <= 2026.75; 
proc means  noprint data=e; var &v; output out=y_27 mean= &v._27; by run ; where 2027.00 <= cald <= 2027.75; 


* note: it is critical that this starts at year_interv;
* note: it is critical that this starts at year_interv;
* note: it is critical that this starts at year_interv;
* note: it is critical that this starts at year_interv;
* note: it is critical that this starts at year_interv;


proc means noprint data=e; var &v; output out=y_3y mean= &v._3y; by run option ; where 2028   <= cald < 2031.00;   
proc means noprint data=e; var &v; output out=y_10y mean= &v._10y; by run option ; where 2028   <= cald < 2038.00;   
proc means noprint data=e; var &v; output out=y_20y mean= &v._20y; by run option ; where 2028   <= cald < 2048.00;   
proc means noprint data=e; var &v; output out=y_50y mean= &v._50y; by run option ; where 2028   <= cald < 2078.00;   
																				   
proc sort data=y_3y    ; by run; proc transpose data=y_3y  out=t_3y  prefix=&v._3y_  ; var &v._3y    ; by run; 																																																						
proc sort data=y_10y    ; by run; proc transpose data=y_10y  out=t_10y  prefix=&v._10y_  ; var &v._10y    ; by run; 																																																						
proc sort data=y_20y    ; by run; proc transpose data=y_20y  out=t_20y  prefix=&v._20y_  ; var &v._20y    ; by run; 																																																						
proc sort data=y_50y    ; by run; proc transpose data=y_50y  out=t_50y  prefix=&v._50y_  ; var &v._50y    ; by run; 																																																						

data &v ; merge y_19 y_24 y_25 y_26 y_27 t_3y t_10y t_20y  t_50y ; 
drop _NAME_ _TYPE_ _FREQ_;

%mend var; 

%var(v=n_alive); %var(v=p_w_giv_birth_this_per); %var(v=p_newp_ge1); %var(v=p_newp_ge5);   %var(v=gender_r_newp); 
%var(v=p_newp_sw); %var(v=prop_sw_newp0);  %var(v=p_newp_prep);
%var(v=n_tested_m);
%var(v=p_tested_past_year_1549m)  ; %var(v=p_tested_past_year_1549w)  ;   %var(v=p_tested_incl_self);
%var(v=p_mcirc) ; * %var(v=p_mcirc_1519m); * %var(v=p_mcirc_2024m);* %var(v=p_mcirc_2529m);
* %var(v=p_mcirc_3034m);* %var(v=p_mcirc_3539m);* %var(v=p_mcirc_4044m);* %var(v=p_mcirc_4549m); 
* %var(v=p_mcirc_5064m); * %var(v=p_mcirc_1549m);
* %var(v=p_vmmc); * %var(v=p_vmmc_1519m); * %var(v=p_vmmc_2024m);* %var(v=p_vmmc_2529m); * %var(v=p_vmmc_3039m);*  %var(v=p_vmmc_4049m);
* %var(v=p_vmmc_5064m); *  %var(v=p_vmmc_1549m);
%var(v=prop_w_1549_sw); %var(v=prop_w_1564_sw); %var(v=prop_w_ever_sw); %var(v=prop_sw_hiv); %var(v=prop_sw_program_visit); 
%var(v=prop_w_1524_onprep); %var(v=prop_1564_onprep);
%var(v=prop_sw_onprep); %var(v=prevalence1549m); %var(v=prevalence1549w); %var(v=prevalence1549); 
* %var(v=prevalence1519w); * %var(v=prevalence1519m); * %var(v=prevalence2024w); * %var(v=prevalence2024m); * %var(v=prevalence2529w);  	  
* %var(v=prevalence2529m); * %var(v=prevalence3034w);*  %var(v=prevalence3034m);* %var(v=prevalence3539w); * %var(v=prevalence3539m);  	  
* %var(v=prevalence4044w); *  %var(v=prevalence4044m); *  %var(v=prevalence4549w); *  %var(v=prevalence4549m);  
%var(v=prevalence_vg1000); %var(v=incidence1549);  %var(v=incidence1564);  %var(v=n_infection);  %var(v=incidence_onprep);
%var(v=prevalence1524w); *  %var(v=prevalence1524m); %var(v=prevalence_sw); %var(v=prevalence_vg1000_1549);
* %var(v=prevalence5054w); * %var(v=prevalence5054m); * %var(v=prevalence5559w); * %var(v=prevalence5559m); * %var(v=prevalence6064w); * %var(v=prevalence6064m); 
* %var(v=prevalence65plw); * %var(v=prevalence65plm); * %var(v=r_prev_sex_1549); * %var(v=prevalence_hiv_preg);
* %var(v=r_prev_1519w_4549w );  * %var(v=r_prev_2024w_4549w  );  * %var(v=r_prev_2529w_4549w );  * %var(v=r_prev_3034w_4549w  ); 
* %var(v=r_prev_3539w_4549w );  * %var(v=r_prev_4044w_4549w  );  * %var(v=r_prev_5054w_4549w );  * %var(v=r_prev_5559w_4549w );
* %var(v=r_prev_6064w_4549w );  * %var(v=r_prev_65plw_4549w  );  * %var(v=r_prev_1519m_4549w );  * %var(v=r_prev_2024m_4549w  );  * %var(v=r_prev_2529m_4549w );
* %var(v=r_prev_3034m_4549w );  * %var(v=r_prev_3539m_4549w  );  * %var(v=r_prev_4044m_4549w );  * %var(v=r_prev_4549m_4549w  );  * %var(v=r_prev_5054m_4549w );
* %var(v=r_prev_5559m_4549w );  * %var(v=r_prev_6064m_4549w );  * %var(v=r_prev_65plm_4549w );
%var(v=incidence1549w);  %var(v=incidence1549m);  %var(v=incidence_sw); 
%var(v=p_inf_vlsupp);  %var(v=p_inf_newp);  %var(v=p_inf_ep);  %var(v=p_inf_diag);  %var(v=p_inf_naive);   %var(v=p_inf_primary); 
%var(v=p_mtct); %var(v=p_diag); %var(v=p_diag_m); %var(v=p_diag_w); %var(v=p_diag_sw);  %var(v=p_mtct_birth);
* %var(v=p_diag_m1524); * %var(v=p_diag_w1524);
%var(v=p_ai_no_arv_c_nnm); %var(v=p_ai_no_arv_c_pim); %var(v=p_ai_no_arv_c_rt184m); %var(v=p_ai_no_arv_c_rt65m); %var(v=p_ai_no_arv_c_rttams); 
%var(v=p_ai_no_arv_e_inm); 
%var(v=p_artexp_diag); %var(v=p_onart_diag); %var(v=p_onart_diag_w); %var(v=p_onart_diag_m); %var(v=p_onart_diag_sw); %var(v=p_efa); %var(v=p_taz);
%var(v=p_ten); %var(v=p_zdv); %var(v=p_dol); %var(v=p_3tc); %var(v=p_lpr); %var(v=p_nev); %var(v=p_onart_vl1000);  %var(v=p_artexp_vl1000); %var(v=p_dar);
%var(v=p_vl1000); %var(v=p_vg1000_); %var(v=p_vl1000_m);  %var(v=p_vl1000_w);  %var(v=p_vl1000_m_1524);  %var(v=p_vl1000_w_1524);  
%var(v=p_vl1000_art_12m); %var(v=p_vl1000_art_12m_onart); 
* %var(v=p_onart_m); * %var(v=p_onart_w); 
%var(v=p_onart_vl1000_w); %var(v=p_onart_vl1000_m); %var(v= p_onart_vl1000_1524); * %var(v=p_onart_vl1000_sw);
* %var(v=prev_vg1000_newp_m); * %var(v=prev_vg1000_newp_w);  %var(v= p_startedline2) ;  %var(v=n_alive);  %var(v=n_alive_m);  %var(v=n_alive_w);
* %var(v=p_tle);  * %var(v=p_tld);  * %var(v=p_zld);  * %var(v=p_zla);  * %var(v=p_otherreg);   %var(v=p_drug_level_test); %var(v=p_linefail_ge1);
* %var(v=aids_death_rate);    %var(v=death_rate_onart);     %var(v=dcost);  %var(v=dcost_5p);  %var(v= dart_cost_y);  
  %var(v=dadc_cost);     %var(v=dcd4_cost);     %var(v=dvl_cost);     %var(v=dvis_cost);      %var(v=dcot_cost);     %var(v=dtb_cost);   
  %var(v=dres_cost);    %var(v=dtest_cost);     %var(v=d_t_adh_int_cost);     %var(v=dswitchline_cost);    %var(v=dtaz_cost);   %var(v=dcab_cost);   %var(v=dlen_cost); 
%var(v=dcost_drug_level_test);  
  %var(v=dclin_cost );  %var(v=dnon_tb_who3_cost); 
  %var(v=dcost_circ );    %var(v=dcost_condom_dn);
   %var(v=dcost_prep_oral);   %var(v=dcost_prep_cab);%var(v=dcost_prep_len); %var(v=dcost_prep_ami);
 %var(v=dcost_prep_visit );   %var(v=dcost_prep_visit_oral );   %var(v=dcost_prep_visit_cab );   %var(v=dcost_prep_visit_len ); %var(v=dcost_prep_visit_ami);     %var(v=dcost_prep );  
  %var(v=dcost_clin_care );    %var(v=dcost_non_aids_pre_death );    %var(v=dcost_child_hiv );    %var(v=dzdv_cost );     %var(v=dten_cost );     %var(v=d3tc_cost );   
  %var(v=dnev_cost );     %var(v=dlpr_cost );     %var(v=ddar_cost );       %var(v=defa_cost );     %var(v=ddol_cost );
%var(v=m15r);  %var(v=m25r);  %var(v=m35r);  %var(v=m45r);  %var(v=m55r);  %var(v=w15r);  %var(v=w25r);  %var(v=w35r);  %var(v=w45r);  %var(v=w55r)
* %var(v=r_efa_hiv);   %var(v=p_onart_cd4_l200);
* %var(v=p_dol_2vg1000_dolr1_adh0); * %var(v=p_dol_2vg1000_dolr1_adh1); * %var(v=p_dol_2vg1000_dolr0_adh0); * %var(v=p_dol_2vg1000_dolr0_adh1);
%var(v=p_onart_cd4_l500);  %var(v=prop_art_or_prep);  * %var(v=n_sw_1564); * %var(v=n_sw_1549);   %var(v=prop_sw_onprep);   %var(v=p_onart);
* %var(v=p_o_zdv_tox);   * %var(v=p_o_3tc_tox);   * %var(v=p_o_ten_tox);   * %var(v=p_o_taz_tox);   * %var(v=p_o_lpr_tox);   * %var(v=p_o_efa_tox);   
* %var(v=p_o_nev_tox);  * %var(v=p_o_dol_tox);   * %var(v=p_o_zdv_adh_hi);   * %var(v=p_o_3tc_adh_hi);   * %var(v=p_o_ten_adh_hi);  
* %var(v=p_o_taz_adh_hi);   * %var(v=p_o_lpr_adh_hi);   * %var(v=p_o_efa_adh_hi);   * %var(v=p_o_nev_adh_hi);   * %var(v=p_o_dol_adh_hi);  
* %var(v= p_o_tle_tox);   * %var(v=p_o_tld_tox);   * %var(v=p_o_zla_tox);   * %var(v=p_o_zld_tox);    * %var(v=p_o_tle_adh_hi);   * %var(v=p_o_tld_adh_hi);   
* %var(v=p_o_zla_adh_hi);   * %var(v=p_o_zld_adh_hi);    %var(v=p_adh_hi);    * %var(v=s_a_zld_if_reg_op_116);
* %var(v=p_nactive_ge2p75_xyz);  * %var(v=p_adh_hi_xyz_ot1);   * %var(v=p_adh_hi_xyz_ot2);   * %var(v=p_adh_hi_xyz_itt);   * %var(v=p_e_rt65m_xyz);   
%var(v=p_nactive_ge2p00_xyz);   %var(v=p_nactive_ge1p50_xyz); 
* %var(v=p_184m_ontle_vlg1000);  * %var(v=p_65m_ontle_vlg1000);  * %var(v=p_nnm_ontle_vlg1000);   * %var(v=p_184m_ontld_vlg1000);   * %var(v=p_65m_ontld_vlg1000);  
* %var(v=p_nnm_ontld_vlg1000);   * %var(v=p_inm_ontld_vlg1000);   * %var(v=p_inm_ontld_vlg1000);   
* %var(v=p_tams_ontle_vlg1000);  * %var(v=p_tams_ontld_vlg1000);    %var(v=p_k65m);   %var(v=p_m184m);
%var(v=death_rate_hiv); %var(v=death_rate_hiv_m); %var(v=death_rate_hiv_w);
%var(v=death_rate_hiv_all);%var(v=death_rate_hiv_all_m);%var(v=death_rate_hiv_all_w);
%var(v=p_iime); %var(v=n_iime); %var(v=n_infected_inm);  %var(v=p_pime); * %var(v=p_nnme);   *  %var(v=n_pregnant_ntd); *  %var(v=n_preg_odabe);
  %var(v=n_birth_with_inf_child);  %var(v=n_tested); %var(v=n_tested_sw); %var(v=test_prop_positive);
%var(v=p_vlg1000_onart_65m);   %var(v=p_vlg1000_onart_184m);   %var(v=p_elig_prep); %var(v=prop_elig_on_prep);   * %var(v= n_hiv1_prep);
* %var(v= n_hiv1_prep_cab); * %var(v= n_hiv1_prep_len); * %var(v= n_hiv1_prep_oral);
  %var(v= n_prep_any); * %var(v=n_covid); * %var(v=n_death_covid);  %var(v=n_death);   %var(v=n_death_hiv); %var(v=n_death_hiv_age_1524);  %var(v= n_hiv);
%var(v=p_prep_any_ever); %var(v=p_hiv1_prep);  %var(v=p_hiv1_prep_cab);  %var(v=p_hiv1_prep_len); %var(v=p_hiv1_prep_ami); %var(v=p_hiv1_prep_oral); %var(v=incidence1524w);   * %var(v=incidence1524m) ;
* %var(v=incidence2534w);   * %var(v=incidence2534m) ; * %var(v=incidence3544w);   * %var(v=incidence3544m) ;* %var(v=incidence4554w);   * %var(v=incidence4554m) ;
* %var(v=incidence5564w);   * %var(v=incidence5564m) ;  %var(v=incidence_sw);  * %var (v=n_mcirc1549_3m) ;* %var (v=n_vmmc1549_3m); 
* %var(v=n_new_inf1549m); * %var(v=n_new_inf1549w); * %var(v=n_new_inf1549);* %var(v=t_sw_newp) ;
* %var(v=p_hypert_1549); * %var(v=p_hypert_5059); * %var(v=p_hypert_6069); * %var(v=p_hypert_7079); * %var(v=p_hypert_ge80);
* %var(v=p_diagnosed_hypert_1549); * %var(v=p_diagnosed_hypert_5059); * %var(v=p_diagnosed_hypert_6069); * %var(v=p_diagnosed_hypert_7079); 
* %var(v=p_diagnosed_hypert_ge80);  * %var(v=p_on_anti_hypert_1549); * %var(v=p_on_anti_hypert_5059); * %var(v=p_on_anti_hypert_6069); 
* %var(v=p_on_anti_hypert_7079); * %var(v=p_on_anti_hypert_ge80); 
* %var(v=p_hypert180_1549);  * %var(v=p_hypert180_5059);  * %var(v=p_hypert180_6069);  * %var(v=p_hypert180_7079);  * %var(v=p_hypert180_ge80); 
* %var(v=p_on1drug_antihyp_1549);   * %var(v=p_on2drug_antihyp_1549);   * %var(v=p_on3drug_antihyp_1549);    * %var(v=p_on1drug_antihyp_5059);   
* %var(v=p_on2drug_antihyp_5059); 
* %var(v=p_on3drug_antihyp_5059);    * %var(v=p_on1drug_antihyp_6069);    * %var(v=p_on2drug_antihyp_6069);    * %var(v=p_on3drug_antihyp_6069);   
* %var(v=p_on1drug_antihyp_7079);    * %var(v=p_on2drug_antihyp_7079); 
* %var(v=p_on3drug_antihyp_7079);    * %var(v=p_on1drug_antihyp_ge80);    * %var(v=p_on2drug_antihyp_ge80);    * %var(v=p_on3drug_antihyp_ge80); 
* %var(v=p_ahd_re_enter_care_100);   * %var(v=p_ahd_re_enter_care_200); 
* %var(v=p_hypert_1549m);  * %var(v=p_hypert_5059m); * %var(v=p_hypert_6069m);  * %var(v=p_hypert_7079m);  * %var(v=p_hypert_ge80m);  
* %var(v=p_diagnosed_hypert_1549m); 
* %var(v=p_diagnosed_hypert_5059m);  * %var(v=p_diagnosed_hypert_6069m);  * %var(v=p_diagnosed_hypert_7079m);  * %var(v=p_diagnosed_hypert_ge80m);  
* %var(v=p_on_anti_hypert_1549m); * %var(v=p_on_anti_hypert_5059m);  * %var(v=p_on_anti_hypert_6069m);  * %var(v=p_on_anti_hypert_7079m);  
* %var(v=p_on_anti_hypert_ge80m);
* %var(v=p_hypert_1549w);  * %var(v=p_hypert_5059w); * %var(v=p_hypert_6069w);  * %var(v=p_hypert_7079w);  * %var(v=p_hypert_ge80w);  
* %var(v=p_diagnosed_hypert_1549w); 
* %var(v=p_diagnosed_hypert_5059w);  * %var(v=p_diagnosed_hypert_6069w);  * %var(v=p_diagnosed_hypert_7079w);  * %var(v=p_diagnosed_hypert_ge80w);  
* %var(v=p_on_anti_hypert_1549w); * %var(v=p_on_anti_hypert_5059w);  * %var(v=p_on_anti_hypert_6069w);  * %var(v=p_on_anti_hypert_7079w);  
* %var(v=p_on_anti_hypert_ge80w);
* %var(v=n_dead_hivpos_cause1 ); %var(v=rate_dead_hivpos_cause1); * %var(v=n_dead_hivpos_tb ); * %var(v=rate_dead_hivpos_tb); * %var(v=n_dead_hivpos_cause4 ); 
* %var(v=rate_dead_hivpos_cause4 );* %var(v=n_dead_hivpos_crypm ); * %var(v=rate_dead_hivpos_crypm); * %var(v=n_dead_hivpos_sbi ); * %var(v=rate_dead_hivpos_sbi);
* %var(v=n_dead_hivpos_oth_adc ); * %var(v=rate_dead_hivpos_oth_adc );* %var(v=n_dead_hivpos_cause2 ); * %var(v=rate_dead_hivpos_cause2 );
* %var(v=n_dead_hivpos_cause3 ); * %var(v=rate_dead_hivpos_cause3 );	* %var(v=n_dead_hivpos_cvd ); * %var(v=rate_dead_hivpos_cvd );
* %var(v=n_dead_cvd ); * %var(v=rate_dead_cvd );	* %var(v=n_dead_tb ); * %var(v=rate_dead_tb ); * %var(v=n_dead_hivneg_cvd ); * %var(v=rate_dead_hivneg_cvd);
* %var(v=n_dead_hivneg_tb ); * %var(v=rate_dead_hivneg_tb); * %var(v=n_dead_hivneg_cause2); * %var(v=rate_dead_hivneg_cause2 ); * %var(v=n_dead_hivneg_cause3 ); 
* %var(v=rate_dead_hivneg_cause3 );	* %var(v=n_dead_hivneg_cause4 ); * %var(v=rate_dead_hivneg_cause4 ); * %var(v=n_dead_hivneg_cause5 ); 
 %var(v=n_cd4_lt50);  %var(v=n_cd4_lt200);
* %var(v=rate_dead_hivneg_cause5 );  * %var(v=rate_dead_allage); * %var(v=rate_dead_hivneg_anycause); * %var(v=rate_dead_hivpos_anycause); 
* %var(v=rate_dead_cvd_3039m);	* %var(v=rate_dead_cvd_4049m); * %var(v=rate_dead_cvd_5059m); * %var(v=rate_dead_cvd_6069m); * %var(v=rate_dead_cvd_7079m); 
* %var(v=rate_dead_cvd_ge80m); * %var(v=rate_dead_cvd_3039w); 
* %var(v=rate_dead_cvd_4049w); * %var(v=rate_dead_cvd_5059w); * %var(v=rate_dead_cvd_6069w); * %var(v=rate_dead_cvd_7079w); * %var(v=rate_dead_cvd_ge80w); 
* %var(v=n_death_hivpos_anycause); * %var(v= n_death_2059_m);  * %var(v=n_death_2059_w);
* %var(v=p_age1549_hivneg );  * %var(v=p_age1549_hiv ); * %var(v=p_onart_m_age50pl ); * %var(v=p_onart_w_age50pl ); * %var(v=n_onart);
* %var(v=prevalence_hiv_preg); %var(v=p_onart_w); %var(v=p_onart_m); * %var(v=n_onart_w); * %var(v=n_onart_m);  %var(v=p_diag_w); %var(v=p_diag_m); 
%var(v=p_onart_vl1000);  * %var(v=n_new_inf1549m); * %var(v=n_new_inf1549w); 
%var(v=n_tested_w); %var(v=test_prop_positive);
%var(v=prop_prep_cab);  %var(v=prop_prep_len); %var(v=prop_prep_ami);   %var(v=ratio_cab_prep_on_tail);  %var(v=ratio_len_prep_on_tail);  

%var(v=prop_cab_res_o_cab);    %var(v=prop_cab_res_tail);      %var(v=prop_prep_cab_at_inf_diag);   %var(v=prop_prep_len_at_inf_diag); %var(v=prop_prep_ami_at_inf_diag);   
%var(v=of_all_o_cab_prop_dur_3m);

%var(v=of_all_o_cab_prop_dur_6m);   %var(v=p_prep_cab_hiv);  %var(v=p_prep_len_hiv);  %var(v=prop_cab_dol_res_attr_cab);   %var(v=n_cur_res_cab);  
%var(v=n_cur_res_dol);  
%var(v=n_emerge_inm_res_cab);  %var(v=n_switch_prep_from_oral); %var(v=n_switch_prep_from_cab);  %var(v=n_switch_prep_from_len); %var(v=n_switch_prep_from_ami);  %var(v=n_switch_prep_to_oral);  
%var(v=n_switch_prep_to_cab); %var(v=n_switch_prep_to_len); %var(v=n_switch_prep_to_ami);  %var(v=n_prep_any_first_start); %var(v=n_prep_oral_first_start);  %var(v=n_prep_cab_first_start);  %var(v=n_prep_len_first_start); %var(v=n_prep_ami_first_start); 
%var(v=n_prep_start_xtest); %var(v=n_prep_start_xtest_pos); %var(v=n_prep_rest_xtest);  %var(v=n_prep_rest_xtest_pos);
%var(v=n_prep_any); %var(v=prop_elig_on_prep); %var(v=p_elig_prep);  %var(v=prop_onprep_newpge1); %var(v=p_prep_elig_past_year); 
%var(v=p_prep_newp); %var(v=prop_sw_onprep);  %var(v=p_em_inm_res_ever_prep_cab);   %var(v=p_cabr_start_rest_prep_cab);
 %var(v=p_lenr_start_rest_prep_len);

%var(v=n_o_cab_at_3m);    %var(v=n_o_cab_at_6m);    %var(v=n_o_cab_at_9m);   %var(v=n_o_cab_at_ge12m); 
%var(v=ddaly); %var(v=ddaly_5p); %var(v=p_emerge_inm_res_cab);  %var(v=p_emerge_inm_res_cab_tail); %var(v=ddaly_ad_ntd_mtct);  %var(v=ddaly_ad_mtct); %var(v=ddaly_mtct);
%var(v=of_all_o_cab_prop_dur_9m); %var(v=of_all_o_cab_prop_dur_ge12m); %var(v=ddaly_gbd);
%var(v=s_em_inm_res_o_cab_off_3m);  %var(v=s_o_cab_or_o_cab_tm1_no_r);   %var(v=s_emerge_inm_res_cab_tail);   %var(v=s_cur_in_prep_cab_tail_no_r);  
%var(v=s_cur_in_prep_len_tail_no_r);
%var(v=p_emerge_inm_res_cab); %var(v=p_emerge_inm_res_cab_tail);
  %var(v=p_emerge_inm_res_cab_prim);  %var(v=n_prep_primary_prevented);   
%var(v=p_prep_primary_prevented); %var(v=p_u_vfail1_this_period); 
%var(v=n_art_initiation);  %var(v=n_restart);     %var(v=n_line1_fail_this_period);    %var(v=n_need_cd4m);
%var(v=p_elig_all_prep_criteria);  %var(v=p_elig_prep_cri_hivneg);  %var(v=p_elig_hivneg_onprep);  %var(v=p_prep_elig_onprep_cab);  %var(v=p_prep_elig_onprep_len); %var(v=p_prep_elig_onprep_ami);
%var(v=prop_1564_hivneg_onprep); %var(v=prop_hivneg_onprep); %var(v=pref_prep_oral_beta_s1);
%var(v=n_started_prep_cab_hiv); %var(v=n_started_prep_len_hiv); %var(v=n_started_prep_ami_hiv); %var(v=n_started_prep_any_hiv); 
%var(v=prop_prep_tot5yrs); %var(v=n_start_rest_prep_cab_hiv); %var(v=n_start_rest_prep_len_hiv); %var(v=n_start_rest_prep_ami_hiv); %var(v=n_prep_cab);%var(v=n_prep_len); %var(v=n_prep_ami);
%var(v=p_prep_adhg80);
%var(v=p_nactive_art_start_lt1p5);   %var(v=p_nactive_art_start_lt2);   %var(v=p_nactive_art_start_lt3); 
%var(v=n_ai_naive_no_pmtct_e_inm); 

%var(v=prop_artexp_elig_tldsw);  %var(v=prop_tldsw_uvl2);  %var(v=prop_tldsw_elig_vl1000); %var(v=prop_uvl2_vl1000); %var(v=prop_tldsw_o_dar); 
%var(v=p_adh_lt80_iicu_tldsw);   %var(v=p_onart_iicu_tldsw);   %var(v=p_onart_iicu_uvl2);   %var(v=p_adh_lt80_iicu_tldsw);   %var(v=p_adh_lt80_iicu_uvl2); 
%var(v=p_vis_tldsw); %var(v=p_vis_uvl2); %var(v=prop_r_dol_ge_p5_uvl2);

%var(v=prop_artexp_elig_tldsw1);  %var(v=prop_tldsw1_uvl21);  %var(v=prop_tldsw1_elig_vl1000); %var(v=prop_uvl21_vl1000); %var(v=prop_tldsw1_o_dar); 
%var(v=p_adh_lt80_iicu_tldsw1);   %var(v=p_onart_iicu_tldsw1);   %var(v=p_onart_iicu_uvl21);   %var(v=p_adh_lt80_iicu_tldsw1);   %var(v=p_adh_lt80_iicu_uvl21); 
%var(v=p_vis_tldsw1); %var(v=p_vis_uvl21); %var(v=prop_r_dol_ge_p5_uvl21);

%var(v=prop_artexp_elig_tldsw2);  %var(v=prop_tldsw2_uvl22);  %var(v=prop_tldsw2_elig_vl1000); %var(v=prop_uvl22_vl1000); %var(v=prop_tldsw2_o_dar); 
%var(v=p_adh_lt80_iicu_tldsw2);   %var(v=p_onart_iicu_tldsw2);   %var(v=p_onart_iicu_uvl22);   %var(v=p_adh_lt80_iicu_tldsw2);   %var(v=p_adh_lt80_iicu_uvl22); 
%var(v=p_vis_tldsw2); %var(v=p_vis_uvl22); %var(v=prop_r_dol_ge_p5_uvl22);  %var(v=p_dol_2vg1000_dolr1);  %var(v=hiv_death_rate_uvl2);
%var(v=p_hivpos_new_dol_r);  %var(v=n_incident_r_dol);  %var(v=n_dead_hivrel_onart); %var(v=p_cd4_lt200_uvl2); %var(v=n_uvl2_elig); %var(v=p_o_dar_uvl2);
%var(v=s_o_dol_2nd_vlg1000); %var(v=s_vl1000_art_gt6m_iicu);  %var(v=p_first_uvl2_dol_r);  %var(v= deathr_dol_r_uvl2);  %var(v=p_tldsw2_elig_tldsw);

%var(v=p_len);  %var(v=p_cab);  %var(v=p_len_1524);  %var(v=p_cab_1524);  %var(v=p_onart_1524);   %var(v=incidence1524);  %var(v=p_onart_vl1000_w_1524);   
%var(v=p_onart_vl1000_m_1524); %var(v=p_r_len);  %var(v=p_r_cab);  %var(v=p_r_len_1524);  %var(v=p_r_cab_1524); %var(v=n_started_lencab_vmgt1000);  
%var(v=n_started_lencab);  %var_v=n_started_lencab_offart); %var(v=p_len_vl1000); %var(v=p_cab_vl1000);
%var(v=n_started_lencab_offart); %var(v=p_started_lencab_vmgt1000)  %var(v=p_started_lencab_offart);  %var(v=dvis_cost_no_lencab) ;
%var(v=p_started_lencab_vls); %var(v=p_ever_len_o_len);  %var(v=n_offered_return_lencab);   %var(v=dvis_cost_lencab) ; %var(v=n_mtct);
%var(v=p_ever_len_v_failed);  %var(v=p_diag_vl1000);  %var(v=p_len_plw); %var(v=p_len_w); %var(v=p_len_m);  %var(v=p_onartvisit0_vl1000);
%var(v=p_onartvisit0);  %var(v=p_hard_reach);
%var(v=n_infection_incl_mtct);
%var(v=cost);  %var(v=prevalence15pl);  %var(v=n_self_tested); %var(v=dcost_self_test);
%var(v=n_prep_oral);
%var(v=n_pop_wide_tld_as_art) %var(v=n_pop_wide_tld_prep) %var(v=p_oral_pep_not_prep);  %var(v=dcost_sw_program);  %var(v=n_adc); %var(v=p_tested_incl_self);
%var(v=p_tested);

%var(v=p_diag_ehr);  %var(v=p_onart_diag_ehr);  %var(v=prop_elig_on_prep_ehr);  %var(v=p_onart_vl1000_ehr);



%var(v=p_hypert_1524); %var(v=p_hypert_2534); %var(v=p_hypert_3544); %var(v=p_hypert_4554); %var(v=p_hypert_5564); %var(v=p_hypert_ge65); 
%var(v=p_htn_true_1524); %var(v=p_htn_true_2534); %var(v=p_htn_true_3544); %var(v=p_htn_true_4554); %var(v=p_htn_true_5564); %var(v=p_htn_true_ge65); 
%var(v=p_dx_htn_true_1524); %var(v=p_dx_htn_true_2534); %var(v=p_dx_htn_true_3544); %var(v=p_dx_htn_true_4554); %var(v=p_dx_htn_true_5564); %var(v=p_dx_htn_true_ge65); 
%var(v=p_dx_htn_over_1524); %var(v=p_dx_htn_over_2534); %var(v=p_dx_htn_over_3544); %var(v=p_dx_htn_over_4554); %var(v=p_dx_htn_over_5564); %var(v=p_dx_htn_over_ge65); 
%var(v=p_diagnosed_hypert_1524); %var(v=p_diagnosed_hypert_2534); %var(v=p_diagnosed_hypert_3544); %var(v=p_diagnosed_hypert_4554); %var(v=p_diagnosed_hypert_5564); %var(v=p_diagnosed_hypert_ge65); 
%var(v=p_on_anti_hypert_1524); %var(v=p_on_anti_hypert_2534); %var(v=p_on_anti_hypert_3544); %var(v=p_on_anti_hypert_4554); %var(v=p_on_anti_hypert_5564); %var(v=p_on_anti_hypert_ge65); 
%var(v=p_hypert_control_1524); %var(v=p_hypert_control_2534); %var(v=p_hypert_control_3544); %var(v=p_hypert_control_4554); %var(v=p_hypert_control_5564); %var(v=p_hypert_control_ge65); 

%var(v=m_sbp_1519w); %var(v=m_sbp_2024w); %var(v=m_sbp_2529w); %var(v=m_sbp_3034w); %var(v=m_sbp_3539w); %var(v=m_sbp_4044w); %var(v=m_sbp_4549w); %var(v=m_sbp_5054w); %var(v=m_sbp_5559w); %var(v=m_sbp_6064w); %var(v=m_sbp_6569w); %var(v=m_sbp_7074w); %var(v=m_sbp_7579w); %var(v=m_sbp_ge80w);  
%var(v=m_sbp_1519m); %var(v=m_sbp_2024m); %var(v=m_sbp_2529m); %var(v=m_sbp_3034m); %var(v=m_sbp_3539m); %var(v=m_sbp_4044m); %var(v=m_sbp_4549m); %var(v=m_sbp_5054m); %var(v=m_sbp_5559m); %var(v=m_sbp_6064m); %var(v=m_sbp_6569m); %var(v=m_sbp_7074m); %var(v=m_sbp_7579m); %var(v=m_sbp_ge80m); 
%var(v=m_sbp_1519) ; %var(v=m_sbp_2024) ; %var(v=m_sbp_2529) ; %var(v=m_sbp_3034) ; %var(v=m_sbp_3539) ; %var(v=m_sbp_4044) ; %var(v=m_sbp_4549) ; %var(v=m_sbp_5054) ; %var(v=m_sbp_5559) ; %var(v=m_sbp_6064);  %var(v=m_sbp_6569);  %var(v=m_sbp_7074);  %var(v=m_sbp_7579);  %var(v=m_sbp_ge80); 

%var(v=p_hypert_1549); %var(v=p_hypert_1539); %var(v=p_hypert_4049); 
	%var(v=p_hypert_5059); %var(v=p_hypert_6069); %var(v=p_hypert_7079); %var(v=p_hypert_ge80);
%var(v=p_diagnosed_hypert_1549); %var(v=p_diagnosed_hypert_1539); %var(v=p_diagnosed_hypert_4049); 
	%var(v=p_diagnosed_hypert_5059); %var(v=p_diagnosed_hypert_6069); %var(v=p_diagnosed_hypert_7079); %var(v=p_diagnosed_hypert_ge80);  
%var(v=p_on_anti_hypert_1549); %var(v=p_on_anti_hypert_1539); %var(v=p_on_anti_hypert_4049);
	%var(v=p_on_anti_hypert_5059); %var(v=p_on_anti_hypert_6069); %var(v=p_on_anti_hypert_7079); %var(v=p_on_anti_hypert_ge80); 
%var(v=p_hypert180_1549);  %var(v=p_hypert180_1539); %var(v=p_hypert180_4049);
	%var(v=p_hypert180_5059);  %var(v=p_hypert180_6069);  %var(v=p_hypert180_7079);  %var(v=p_hypert180_ge80); 
%var(v=p_on1drug_antihyp_1549);   %var(v=p_on2drug_antihyp_1549);   %var(v=p_on3drug_antihyp_1549);
%var(v=p_on1drug_antihyp_1539);   %var(v=p_on2drug_antihyp_1539);   %var(v=p_on3drug_antihyp_1539);
%var(v=p_on1drug_antihyp_4049);   %var(v=p_on2drug_antihyp_4049);   %var(v=p_on3drug_antihyp_4049); 
%var(v=p_on1drug_antihyp_5059);   %var(v=p_on2drug_antihyp_5059); 	%var(v=p_on3drug_antihyp_5059);    
%var(v=p_on1drug_antihyp_6069);    %var(v=p_on2drug_antihyp_6069);  %var(v=p_on3drug_antihyp_6069);   
%var(v=p_on1drug_antihyp_7079);    %var(v=p_on2drug_antihyp_7079); 	%var(v=p_on3drug_antihyp_7079);    
%var(v=p_on1drug_antihyp_ge80);    %var(v=p_on2drug_antihyp_ge80);    %var(v=p_on3drug_antihyp_ge80); 
%var(v=p_hypert_1549m);  %var(v=p_hypert_1539m);  %var(v=p_hypert_4049m);  
	%var(v=p_hypert_5059m); %var(v=p_hypert_6069m);  %var(v=p_hypert_7079m);  %var(v=p_hypert_ge80m);  
%var(v=p_diagnosed_hypert_1549m); %var(v=p_diagnosed_hypert_1539m); %var(v=p_diagnosed_hypert_4049m);
	%var(v=p_diagnosed_hypert_5059m);  %var(v=p_diagnosed_hypert_6069m);  %var(v=p_diagnosed_hypert_7079m);  %var(v=p_diagnosed_hypert_ge80m);  
%var(v=p_on_anti_hypert_1549m); %var(v=p_on_anti_hypert_1539m); %var(v=p_on_anti_hypert_4049m);
	%var(v=p_on_anti_hypert_5059m);  %var(v=p_on_anti_hypert_6069m);  %var(v=p_on_anti_hypert_7079m);  %var(v=p_on_anti_hypert_ge80m);
%var(v=p_hypert_1549w);  %var(v=p_hypert_1539w); %var(v=p_hypert_4049w); 
	%var(v=p_hypert_5059w); %var(v=p_hypert_6069w);  %var(v=p_hypert_7079w);  %var(v=p_hypert_ge80w);  
%var(v=p_diagnosed_hypert_1549w); %var(v=p_diagnosed_hypert_1539w); %var(v=p_diagnosed_hypert_4049w);
	%var(v=p_diagnosed_hypert_5059w);  %var(v=p_diagnosed_hypert_6069w);  %var(v=p_diagnosed_hypert_7079w);  %var(v=p_diagnosed_hypert_ge80w);  
%var(v=p_on_anti_hypert_1549w); %var(v=p_on_anti_hypert_1539w); %var(v=p_on_anti_hypert_4049w); 
	%var(v=p_on_anti_hypert_5059w);  %var(v=p_on_anti_hypert_6069w);  %var(v=p_on_anti_hypert_7079w); %var(v=p_on_anti_hypert_ge80w);

%var(v=htn_cost_total); %var(v=htn_cost_scr); %var(v=htn_cost_drug); %var(v=htn_cost_clin); %var(v=htn_cost_cvd);
%var(v=dhtn_cost_total); %var(v=dhtn_cost_scr); %var(v=dhtn_cost_drug); %var(v=dhtn_cost_clin); %var(v=dhtn_cost_cvd);

%var(v=dcost); %var(v=ddaly);


%var(v=rate_ihd_one); 
%var(v=rate_ihd_one_4049m); %var(v=rate_ihd_one_5059m); %var(v=rate_ihd_one_6069m); %var(v=rate_ihd_one_7079m); %var(v=rate_ihd_one_ge80m);
%var(v=rate_ihd_one_4049w); %var(v=rate_ihd_one_5059w); %var(v=rate_ihd_one_6069w); %var(v=rate_ihd_one_7079w); %var(v=rate_ihd_one_ge80w); 
%var(v=rate_cva_one); 
%var(v=rate_cva_one_4049m); %var(v=rate_cva_one_5059m); %var(v=rate_cva_one_6069m); %var(v=rate_cva_one_7079m); %var(v=rate_cva_one_ge80m);
%var(v=rate_cva_one_4049w); %var(v=rate_cva_one_5059w); %var(v=rate_cva_one_6069w); %var(v=rate_cva_one_7079w); %var(v=rate_cva_one_ge80w); 
%var(v=rate_ihd_all); 
%var(v=rate_ihd_all_4049m); %var(v=rate_ihd_all_5059m); %var(v=rate_ihd_all_6069m); %var(v=rate_ihd_all_7079m); %var(v=rate_ihd_all_ge80m);
%var(v=rate_ihd_all_4049w); %var(v=rate_ihd_all_5059w); %var(v=rate_ihd_all_6069w); %var(v=rate_ihd_all_7079w); %var(v=rate_ihd_all_ge80w); 
%var(v=rate_cva_all); 
%var(v=rate_cva_all_4049m); %var(v=rate_cva_all_5059m); %var(v=rate_cva_all_6069m); %var(v=rate_cva_all_7079m); %var(v=rate_cva_all_ge80m);
%var(v=rate_cva_all_4049w); %var(v=rate_cva_all_5059w); %var(v=rate_cva_all_6069w); %var(v=rate_cva_all_7079w); %var(v=rate_cva_all_ge80w); 
%var(v=rate_ihd_one_modsev); 
%var(v=rate_ihd_one_modsev_4049m); %var(v=rate_ihd_one_modsev_5059m); %var(v=rate_ihd_one_modsev_6069m); %var(v=rate_ihd_one_modsev_7079m); %var(v=rate_ihd_one_modsev_ge80m);
%var(v=rate_ihd_one_modsev_4049w); %var(v=rate_ihd_one_modsev_5059w); %var(v=rate_ihd_one_modsev_6069w); %var(v=rate_ihd_one_modsev_7079w); %var(v=rate_ihd_one_modsev_ge80w); 
%var(v=rate_cva_one_modsev); 
%var(v=rate_cva_one_modsev_4049m); %var(v=rate_cva_one_modsev_5059m); %var(v=rate_cva_one_modsev_6069m); %var(v=rate_cva_one_modsev_7079m); %var(v=rate_cva_one_modsev_ge80m);
%var(v=rate_cva_one_modsev_4049w); %var(v=rate_cva_one_modsev_5059w); %var(v=rate_cva_one_modsev_6069w); %var(v=rate_cva_one_modsev_7079w); %var(v=rate_cva_one_modsev_ge80w); 
%var(v=rate_ihd_all_modsev); 
%var(v=rate_ihd_all_modsev_4049m); %var(v=rate_ihd_all_modsev_5059m); %var(v=rate_ihd_all_modsev_6069m); %var(v=rate_ihd_all_modsev_7079m); %var(v=rate_ihd_all_modsev_ge80m);
%var(v=rate_ihd_all_modsev_4049w); %var(v=rate_ihd_all_modsev_5059w); %var(v=rate_ihd_all_modsev_6069w); %var(v=rate_ihd_all_modsev_7079w); %var(v=rate_ihd_all_modsev_ge80w); 
%var(v=rate_cva_all_modsev); 
%var(v=rate_cva_all_modsev_4049m); %var(v=rate_cva_all_modsev_5059m); %var(v=rate_cva_all_modsev_6069m); %var(v=rate_cva_all_modsev_7079m); %var(v=rate_cva_all_modsev_ge80m);
%var(v=rate_cva_all_modsev_4049w); %var(v=rate_cva_all_modsev_5059w); %var(v=rate_cva_all_modsev_6069w); %var(v=rate_cva_all_modsev_7079w); %var(v=rate_cva_all_modsev_ge80w); 

%var(v=prev_ihd); 
%var(v=prev_ihd_4049m); %var(v=prev_ihd_5059m); %var(v=prev_ihd_6069m); %var(v=prev_ihd_7079m); %var(v=prev_ihd_ge80m);
%var(v=prev_ihd_4049w); %var(v=prev_ihd_5059w); %var(v=prev_ihd_6069w); %var(v=prev_ihd_7079w); %var(v=prev_ihd_ge80w); 
%var(v=prev_cva); 
%var(v=prev_cva_4049m); %var(v=prev_cva_5059m); %var(v=prev_cva_6069m); %var(v=prev_cva_7079m); %var(v=prev_cva_ge80m);
%var(v=prev_cva_4049w); %var(v=prev_cva_5059w); %var(v=prev_cva_6069w); %var(v=prev_cva_7079w); %var(v=prev_cva_ge80w); 

%var(v=pr_ever_prep_cab_res_cab);   %var(v=pr_ev_prep_cab_res_cab_hiv); 

%var(v=per_prep_during_past_2_yr_1);  %var(v=per_prep_during_past_2_yr_2);  %var(v=per_prep_during_past_2_yr_3);  %var(v=per_prep_during_past_2_yr_4); 
%var(v=per_prep_during_past_2_yr_5);  %var(v=per_prep_during_past_2_yr_6);  %var(v=per_prep_during_past_2_yr_7);  %var(v=per_prep_during_past_2_yr_8); 

%var(v=incidence_prep_elig);  %var(v=incidence_onprep);  %var(v=incidence_prep_elig_nu); 



/*

%var(v=rate_dead_cvd); %var(v=n_dead_cvd );
	%var(v=rate_dead_cvd_3039m); %var(v=rate_dead_cvd_4049m); %var(v=rate_dead_cvd_5059m); %var(v=rate_dead_cvd_6069m);
	%var(v=rate_dead_cvd_7079m); %var(v=rate_dead_cvd_ge80m); %var(v=rate_dead_cvd_3039w); %var(v=rate_dead_cvd_4049w);
	%var(v=rate_dead_cvd_5059w); %var(v=rate_dead_cvd_6069w); %var(v=rate_dead_cvd_7079w); %var(v=rate_dead_cvd_ge80w); 
	%var(v=rate_dead_hivneg_anycause); %var(v=rate_dead_hivpos_anycause);
	%var(v=n_dead_hivpos_cvd ); %var(v=rate_dead_hivpos_cvd );
	%var(v=n_dead_hivneg_cvd ); %var(v=rate_dead_hivneg_cvd);
	%var(v=n_dead_allage ); %var(v=n_dead_hivneg_anycause ); %var(v=n_dead_hivpos_anycause );
	
*/


data   a.wide_outputs; merge 

n_alive p_w_giv_birth_this_per p_newp_ge1 p_newp_ge5   gender_r_newp p_newp_sw prop_sw_newp0  p_newp_prep  dcost dcost_5p dart_cost_y
dcost_prep_visit dres_cost     dtest_cost    d_t_adh_int_cost    dswitchline_cost   dtaz_cost  dcab_cost  dlen_cost   dclin_cost  dcost_circ dcost_condom_dn 
ddaly_mtct
dzdv_cost dten_cost  d3tc_cost  dnev_cost  dlpr_cost  ddar_cost  defa_cost
 ddol_cost  dcab_cost  dlen_cost  cost
p_tested_incl_self  p_tested
dcost_prep_visit_oral dcost_prep_visit_cab dcost_prep_visit_len dcost_prep_visit_ami   dcost_prep  dcost_clin_care  dcost_non_aids_pre_death  dcost_child_hiv  dnon_tb_who3_cost
dadc_cost       dcd4_cost       dvl_cost       dvis_cost        dcot_cost       dtb_cost  dcost_drug_level_test n_hiv n_alive n_alive_m n_alive_w p_drug_level_test
n_tested_m p_tested_past_year_1549m   p_tested_past_year_1549w  p_mcirc  prop_w_1549_sw prop_w_1564_sw prop_w_ever_sw prop_sw_hiv 
prop_sw_program_visit prop_w_1524_onprep prop_1564_onprep prop_sw_onprep prevalence1549m prevalence1549w prevalence1549 
prevalence_vg1000 prevalence_vg1000_1549 incidence1549  incidence1564  prevalence1524w prevalence_sw incidence1549w  incidence1549m  incidence_sw incidence_onprep
p_inf_vlsupp  p_inf_newp  p_inf_ep  p_inf_diag  p_inf_naive   p_inf_primary p_mtct p_diag p_diag_m p_diag_w p_diag_sw  p_mtct_birth
p_ai_no_arv_c_nnm p_ai_no_arv_c_pim p_ai_no_arv_c_rt184m p_ai_no_arv_c_rt65m p_ai_no_arv_c_rttams  p_k65m  p_m184m
p_ai_no_arv_e_inm p_artexp_diag p_onart_diag p_onart_diag_w p_onart_diag_m p_onart_diag_sw p_efa p_taz
p_ten p_zdv p_dol p_3tc p_lpr p_nev p_dar p_onart_vl1000  p_artexp_vl1000 p_vl1000 p_vg1000_ p_vl1000_m  p_vl1000_w  p_vl1000_m_1524  p_vl1000_w_1524  p_onart_cd4_l200
p_vl1000_art_12m p_vl1000_art_12m_onart  p_onart_vl1000_w p_onart_vl1000_m  p_startedline2 p_linefail_ge1 m15r  m25r  m35r  m45r  m55r  w15r  
w25r  w35r  w45r  w55r p_onart_cd4_l500  prop_art_or_prep  prop_sw_onprep   p_onart p_nactive_ge2p00_xyz   p_nactive_ge1p50_xyz death_rate_hiv 
death_rate_hiv_m death_rate_hiv_w death_rate_hiv_all death_rate_hiv_all_m death_rate_hiv_all_w p_iime n_infected_inm n_iime
n_tested n_tested_sw test_prop_positive p_vlg1000_onart_65m   p_vlg1000_onart_184m   p_elig_prep prop_elig_on_prep  

p_prep_any_ever p_hiv1_prep p_hiv1_prep_cab p_hiv1_prep_len p_hiv1_prep_ami p_hiv1_prep_oral incidence1524w  incidence_sw p_onart_w p_onart_m  p_diag_w p_diag_m p_onart_vl1000 n_tested_w test_prop_positive
prop_prep_cab   ratio_cab_prep_on_tail    pr_ever_prep_cab_res_cab    pr_ev_prep_cab_res_cab_hiv 
prop_prep_len prop_prep_ami   ratio_len_prep_on_tail    prop_cab_res_o_cab    prop_cab_res_tail   
prop_prep_cab_at_inf_diag prop_prep_len_at_inf_diag prop_prep_ami_at_inf_diag   of_all_o_cab_prop_dur_3m of_all_o_cab_prop_dur_6m   p_prep_cab_hiv  p_prep_len_hiv  
prop_cab_dol_res_attr_cab   
n_cur_res_cab  n_cur_res_dol  n_emerge_inm_res_cab  n_switch_prep_from_oral n_switch_prep_from_cab  n_switch_prep_from_len n_switch_prep_from_ami  n_switch_prep_to_oral 
n_switch_prep_to_cab  n_switch_prep_to_len n_switch_prep_to_ami  
n_prep_any_first_start n_prep_oral_first_start  n_prep_cab_first_start n_prep_len_first_start n_prep_ami_first_start 
n_prep_start_xtest n_prep_start_xtest_pos n_prep_rest_xtest n_prep_rest_xtest_pos
n_prep_any prop_elig_on_prep p_elig_prep  prop_onprep_newpge1 
p_prep_elig_past_year p_prep_newp prop_sw_onprep  p_em_inm_res_ever_prep_cab  n_o_cab_at_3m    n_o_cab_at_6m    n_o_cab_at_9m   n_o_cab_at_ge12m 
ddaly ddaly_5p ddaly_gbd  p_emerge_inm_res_cab  p_emerge_inm_res_cab_tail of_all_o_cab_prop_dur_9m of_all_o_cab_prop_dur_ge12m  ddaly_ad_mtct
s_em_inm_res_o_cab_off_3m  s_o_cab_or_o_cab_tm1_no_r   s_emerge_inm_res_cab_tail   s_cur_in_prep_cab_tail_no_r  s_cur_in_prep_len_tail_no_r  p_emerge_inm_res_cab 
p_cabr_start_rest_prep_cab p_lenr_start_rest_prep_len  p_emerge_inm_res_cab_tail  n_death_hiv n_death_hiv_age_1524 death_rate_onart n_birth_with_inf_child  p_u_vfail1_this_period n_infection
p_emerge_inm_res_cab_prim  n_prep_primary_prevented  p_prep_primary_prevented ddaly_ad_ntd_mtct
dcost_prep  n_art_initiation  n_restart  dcost_prep_oral  dcost_prep_cab   dcost_prep_len dcost_prep_ami n_line1_fail_this_period  n_need_cd4m
p_elig_all_prep_criteria  p_elig_prep_cri_hivneg  p_elig_hivneg_onprep  p_prep_elig_onprep_cab  p_prep_elig_onprep_len p_prep_elig_onprep_ami prop_1564_hivneg_onprep prop_hivneg_onprep
pref_prep_oral_beta_s1 n_started_prep_cab_hiv  n_started_prep_len_hiv n_started_prep_ami_hiv n_started_prep_any_hiv   prop_prep_tot5yrs n_start_rest_prep_cab_hiv n_start_rest_prep_len_hiv n_start_rest_prep_ami_hiv 
n_prep_cab 
 n_start_rest_prep_len_hiv n_prep_len n_prep_ami 
n_prep_any

p_prep_adhg80 p_nactive_art_start_lt1p5 p_nactive_art_start_lt2  p_nactive_art_start_lt3 n_ai_naive_no_pmtct_e_inm
prop_artexp_elig_tldsw  prop_tldsw_uvl2 prop_tldsw_elig_vl1000 prop_uvl2_vl1000 prop_tldsw_o_dar
p_adh_lt80_iicu_tldsw   p_onart_iicu_tldsw   p_onart_iicu_uvl2   p_adh_lt80_iicu_tldsw   p_adh_lt80_iicu_uvl2 p_vis_tldsw p_vis_uvl2 prop_r_dol_ge_p5_uvl2

prop_artexp_elig_tldsw1  prop_tldsw1_uvl21 prop_tldsw1_elig_vl1000 prop_uvl21_vl1000 prop_tldsw1_o_dar prop_r_dol_ge_p5_uvl21
p_adh_lt80_iicu_tldsw1   p_onart_iicu_tldsw1   p_onart_iicu_uvl21   p_adh_lt80_iicu_tldsw1   p_adh_lt80_iicu_uvl21 p_vis_tldsw1 p_vis_uvl21

prop_artexp_elig_tldsw2  prop_tldsw2_uvl22 prop_tldsw2_elig_vl1000 prop_uvl22_vl1000 prop_tldsw2_o_dar prop_r_dol_ge_p5_uvl22
p_adh_lt80_iicu_tldsw2   p_onart_iicu_tldsw2   p_onart_iicu_uvl22   p_adh_lt80_iicu_tldsw2   p_adh_lt80_iicu_uvl22 p_vis_tldsw2 p_vis_uvl22
p_tldsw2_elig_tldsw
p_dol_2vg1000_dolr1 p_pime  p_hivpos_new_dol_r n_incident_r_dol  n_dead_hivrel_onart  p_cd4_lt200_uvl2 n_uvl2_elig hiv_death_rate_uvl2 p_o_dar_uvl2

s_o_dol_2nd_vlg1000  s_vl1000_art_gt6m_iicu  p_first_uvl2_dol_r  deathr_dol_r_uvl2

p_len p_cab p_len_1524 p_cab_1524 p_onart_1524  incidence1524 p_onart_vl1000_w_1524  p_onart_vl1000_m_1524 p_r_len p_r_cab p_r_len_1524 p_r_cab_1524 
p_onart_vl1000_1524 n_started_lencab_vmgt1000  n_started_lencab  p_adh_hi  n_started_lencab_offart p_len_vl1000 p_cab_vl1000 p_started_lencab_vmgt1000 p_started_lencab_offart  dvis_cost_no_lencab dvis_cost_lencab
p_started_lencab_vls  p_ever_len_o_len  n_offered_return_lencab  n_mtct p_ever_len_v_failed  p_diag_vl1000  p_len_plw  p_len_w  p_len_m prevalence15pl
n_prep_oral  n_infection_incl_mtct
n_pop_wide_tld_as_art n_pop_wide_tld_prep p_oral_pep_not_prep  p_onartvisit0_vl1000  p_onartvisit0 dcost_sw_program  n_self_tested n_adc dcost_self_test
p_tested_incl_self  p_hard_reach
p_diag_ehr  p_onart_diag_ehr  prop_elig_on_prep_ehr  p_onart_vl1000_ehr

/*

p_hypert_1524 p_hypert_2534 p_hypert_3544 p_hypert_4554 p_hypert_5564 p_hypert_ge65
p_htn_true_1524 p_htn_true_2534 p_htn_true_3544 p_htn_true_4554 p_htn_true_5564 p_htn_true_ge65
p_dx_htn_true_1524 p_dx_htn_true_2534 p_dx_htn_true_3544 p_dx_htn_true_4554 p_dx_htn_true_5564 p_dx_htn_true_ge65
p_dx_htn_over_1524 p_dx_htn_over_2534 p_dx_htn_over_3544 p_dx_htn_over_4554 p_dx_htn_over_5564 p_dx_htn_over_ge65
p_diagnosed_hypert_1524 p_diagnosed_hypert_2534 p_diagnosed_hypert_3544 p_diagnosed_hypert_4554 p_diagnosed_hypert_5564 p_diagnosed_hypert_ge65
p_on_anti_hypert_1524 p_on_anti_hypert_2534 p_on_anti_hypert_3544 p_on_anti_hypert_4554 p_on_anti_hypert_5564 p_on_anti_hypert_ge65
p_hypert_control_1524 p_hypert_control_2534 p_hypert_control_3544 p_hypert_control_4554 p_hypert_control_5564 p_hypert_control_ge65
p_hypert_1549 p_hypert_1539 p_hypert_4049 
	p_hypert_5059 p_hypert_6069  p_hypert_7079  p_hypert_ge80  
p_diagnosed_hypert_1549 p_diagnosed_hypert_1539 p_diagnosed_hypert_4049
	p_diagnosed_hypert_5059  p_diagnosed_hypert_6069  p_diagnosed_hypert_7079  p_diagnosed_hypert_ge80  
p_on_anti_hypert_1549 p_on_anti_hypert_1539 p_on_anti_hypert_4049 
	p_on_anti_hypert_5059  p_on_anti_hypert_6069  p_on_anti_hypert_7079  p_on_anti_hypert_ge80  
p_hypert_1549m  p_hypert_1539m  p_hypert_4049m  
	p_hypert_5059m p_hypert_6069m  p_hypert_7079m  p_hypert_ge80m  
p_diagnosed_hypert_1549m p_diagnosed_hypert_1539m p_diagnosed_hypert_4049m
	p_diagnosed_hypert_5059m  p_diagnosed_hypert_6069m  p_diagnosed_hypert_7079m  p_diagnosed_hypert_ge80m  
p_on_anti_hypert_1549m p_on_anti_hypert_1539m p_on_anti_hypert_4049m 
	p_on_anti_hypert_5059m  p_on_anti_hypert_6069m  p_on_anti_hypert_7079m  p_on_anti_hypert_ge80m
p_hypert_1549w  p_hypert_1539w p_hypert_4049w
	p_hypert_5059w p_hypert_6069w  p_hypert_7079w  p_hypert_ge80w  
p_diagnosed_hypert_1549w p_diagnosed_hypert_1539w p_diagnosed_hypert_4049w
	p_diagnosed_hypert_5059w  p_diagnosed_hypert_6069w  p_diagnosed_hypert_7079w  p_diagnosed_hypert_ge80w  
p_on_anti_hypert_1549w p_on_anti_hypert_1539w p_on_anti_hypert_4049w
	p_on_anti_hypert_5059w  p_on_anti_hypert_6069w  p_on_anti_hypert_7079w  p_on_anti_hypert_ge80w
p_hypert180_1549 p_hypert180_1539 p_hypert180_4049
	p_hypert180_5059 p_hypert180_6069 p_hypert180_7079 p_hypert180_ge80
p_on1drug_antihyp_1549 p_on2drug_antihyp_1549 p_on3drug_antihyp_1549
p_on1drug_antihyp_1539 p_on2drug_antihyp_1539 p_on3drug_antihyp_1539
p_on1drug_antihyp_4049 p_on2drug_antihyp_4049 p_on3drug_antihyp_4049 
p_on1drug_antihyp_5059  p_on2drug_antihyp_5059 p_on3drug_antihyp_5059  
p_on1drug_antihyp_6069  p_on2drug_antihyp_6069  p_on3drug_antihyp_6069  
p_on1drug_antihyp_7079  p_on2drug_antihyp_7079 p_on3drug_antihyp_7079  
p_on1drug_antihyp_ge80  p_on2drug_antihyp_ge80  p_on3drug_antihyp_ge80  


m_sbp_1519w m_sbp_2024w m_sbp_2529w m_sbp_3034w m_sbp_3539w m_sbp_4044w m_sbp_4549w m_sbp_5054w m_sbp_5559w m_sbp_6064w m_sbp_6569w m_sbp_7074w m_sbp_7579w m_sbp_ge80w  
m_sbp_1519m m_sbp_2024m m_sbp_2529m m_sbp_3034m m_sbp_3539m m_sbp_4044m m_sbp_4549m m_sbp_5054m m_sbp_5559m	m_sbp_6064m m_sbp_6569m m_sbp_7074m m_sbp_7579m m_sbp_ge80m 
m_sbp_1519  m_sbp_2024  m_sbp_2529  m_sbp_3034  m_sbp_3539  m_sbp_4044  m_sbp_4549  m_sbp_5054  m_sbp_5559	m_sbp_6064  m_sbp_6569  m_sbp_7074  m_sbp_7579  m_sbp_ge80 

rate_ihd_one 
rate_ihd_one_4049m rate_ihd_one_5059m rate_ihd_one_6069m rate_ihd_one_7079m rate_ihd_one_ge80m
rate_ihd_one_4049w rate_ihd_one_5059w rate_ihd_one_6069w rate_ihd_one_7079w rate_ihd_one_ge80w 
rate_cva_one 
rate_cva_one_4049m rate_cva_one_5059m rate_cva_one_6069m rate_cva_one_7079m rate_cva_one_ge80m
rate_cva_one_4049w rate_cva_one_5059w rate_cva_one_6069w rate_cva_one_7079w rate_cva_one_ge80w 
rate_ihd_all 
rate_ihd_all_4049m rate_ihd_all_5059m rate_ihd_all_6069m rate_ihd_all_7079m rate_ihd_all_ge80m
rate_ihd_all_4049w rate_ihd_all_5059w rate_ihd_all_6069w rate_ihd_all_7079w rate_ihd_all_ge80w 
rate_cva_all 
rate_cva_all_4049m rate_cva_all_5059m rate_cva_all_6069m rate_cva_all_7079m rate_cva_all_ge80m
rate_cva_all_4049w rate_cva_all_5059w rate_cva_all_6069w rate_cva_all_7079w rate_cva_all_ge80w 
rate_ihd_one_modsev 
rate_ihd_one_modsev_4049m rate_ihd_one_modsev_5059m rate_ihd_one_modsev_6069m rate_ihd_one_modsev_7079m rate_ihd_one_modsev_ge80m
rate_ihd_one_modsev_4049w rate_ihd_one_modsev_5059w rate_ihd_one_modsev_6069w rate_ihd_one_modsev_7079w rate_ihd_one_modsev_ge80w 
rate_cva_one_modsev 
rate_cva_one_modsev_4049m rate_cva_one_modsev_5059m rate_cva_one_modsev_6069m rate_cva_one_modsev_7079m rate_cva_one_modsev_ge80m
rate_cva_one_modsev_4049w rate_cva_one_modsev_5059w rate_cva_one_modsev_6069w rate_cva_one_modsev_7079w rate_cva_one_modsev_ge80w 
rate_ihd_all_modsev 
rate_ihd_all_modsev_4049m rate_ihd_all_modsev_5059m rate_ihd_all_modsev_6069m rate_ihd_all_modsev_7079m rate_ihd_all_modsev_ge80m
rate_ihd_all_modsev_4049w rate_ihd_all_modsev_5059w rate_ihd_all_modsev_6069w rate_ihd_all_modsev_7079w rate_ihd_all_modsev_ge80w 
rate_cva_all_modsev 
rate_cva_all_modsev_4049m rate_cva_all_modsev_5059m rate_cva_all_modsev_6069m rate_cva_all_modsev_7079m rate_cva_all_modsev_ge80m
rate_cva_all_modsev_4049w rate_cva_all_modsev_5059w rate_cva_all_modsev_6069w rate_cva_all_modsev_7079w rate_cva_all_modsev_ge80w 

prev_ihd 
prev_ihd_4049m prev_ihd_5059m prev_ihd_6069m prev_ihd_7079m prev_ihd_ge80m
prev_ihd_4049w prev_ihd_5059w prev_ihd_6069w prev_ihd_7079w prev_ihd_ge80w 
prev_cva 
prev_cva_4049m prev_cva_5059m prev_cva_6069m prev_cva_7079m prev_cva_ge80m
prev_cva_4049w prev_cva_5059w prev_cva_6069w prev_cva_7079w prev_cva_ge80w 

*/

/*

rate_dead_cvd n_dead_cvd 
rate_dead_cvd_3039m	rate_dead_cvd_4049m rate_dead_cvd_5059m rate_dead_cvd_6069m rate_dead_cvd_7079m rate_dead_cvd_ge80m rate_dead_cvd_3039w 
rate_dead_cvd_4049w rate_dead_cvd_5059w rate_dead_cvd_6069w rate_dead_cvd_7079w rate_dead_cvd_ge80w 
rate_dead_hivneg_anycause rate_dead_hivpos_anycause
n_dead_hivpos_cvd  rate_dead_hivpos_cvd 
n_dead_hivneg_cvd  rate_dead_hivneg_cvd

*/

pr_ever_prep_cab_res_cab  pr_ev_prep_cab_res_cab_hiv

htn_cost_total htn_cost_scr htn_cost_drug htn_cost_clin htn_cost_cvd
dhtn_cost_total dhtn_cost_scr dhtn_cost_drug dhtn_cost_clin dhtn_cost_cvd


/* todo: reconcile these below with existing code above */

 dcost ddaly  

/*

n_dead_allage n_dead_hivneg_anycause n_dead_hivpos_anycause

*/

 per_prep_during_past_2_yr_1 per_prep_during_past_2_yr_2 per_prep_during_past_2_yr_3 per_prep_during_past_2_yr_4
per_prep_during_past_2_yr_5 per_prep_during_past_2_yr_6 per_prep_during_past_2_yr_7 per_prep_during_past_2_yr_8

incidence_prep_elig incidence_onprep incidence_prep_elig_nu

;





proc sort; by run; run;

***Macro par used to add in values of all sampled parameters - values before intervention;
data f; set y; 
if cald=2027;


/* todo: add hypertension cvd parameters */


keep 

run cald 

sf sex_beh_trans_matrix_m sex_beh_trans_matrix_w sex_age_mixing_matrix_m sex_age_mixing_matrix_w p_rred_p
p_hsb_p newp_factor eprate conc_ep ch_risk_diag ch_risk_diag_newp  n_alive n_alive_m n_alive_w
ych_risk_beh_newp ych2_risk_beh_newp ych_risk_beh_ep exp_setting_lower_p_vl1000
external_exp_factor rate_exp_set_lower_p_vl1000 prob_pregnancy_base fold_change_w
fold_change_yw fold_change_sti tr_rate_undetec_vl super_infection_pop  super_inf_res  an_lin_incr_test
date_test_rate_plateau incr_test_rate_sympt max_freq_testing
test_targeting fx gx adh_pattern prob_loss_at_diag pr_art_init 
rate_lost prob_lost_art rate_return rate_restart rate_int_choice prob_strong_pref_lencab date_prep_len_intro
clinic_not_aw_int_frac res_trans_factor_nn rate_loss_persistence incr_rate_int_low_adh
poorer_cd4rise_fail_nn poorer_cd4rise_fail_ii rate_res_ten
fold_change_mut_risk adh_effect_of_meas_alert pr_switch_line prob_vl_meas_done
red_adh_tb_adc red_adh_tox_pop add_eff_adh_nnrti altered_adh_sec_line
prob_return_adc prob_lossdiag_adctb prob_lossdiag_non_tb_who3e higher_newp_less_engagement
fold_tr fold_tr_newp switch_for_tox 
circ_inc_rate p_hard_reach_w hard_reach_higher_in_men
p_hard_reach_m inc_cat  base_rate_sw base_rate_stop_sexwork    rred_a_p
rr_int_tox   nnrti_res_no_effect  double_rate_gas_tox_taz   
incr_mort_risk_dol_weightg   sw_trans_matrix
zero_tdf_activity_k65r  zero_3tc_activity_m184  red_adh_multi_pill_pop   greater_disability_tox	  greater_tox_zdv

prep_ami_efficacy dur_prep_ami_scaleup add_prob_prep_b_ami annual_testing_prep_ami rate_choose_stop_prep_ami add_pref_prep_ami pref_prep_ami_beta_s1
prep_ami_effect_res_partner prep_ami_adh_uplift

effect_visit_prob_diag_l  tb_base_prob_diag_l crypm_base_prob_diag_l tblam_eff_prob_diag_l  crag_eff_prob_diag_l sbi_base_prob_diag_l
rel_rate_death_tb_diag_e rel_rate_death_oth_adc_diag_e rel_rate_death_crypm_diag_e  rel_rate_death_sbi_diag_e
incr_death_rate_tb incr_death_rate_oth_adc incr_death_rate_crypm incr_death_rate_sbi  cm_1stvis_return_vlmg1000  
crag_cd4_l200 crag_cd4_l100  tblam_cd4_l200  tblam_cd4_l100    effect_tb_proph   effect_crypm_proph  effect_sbi_proph

effect_sw_prog_prep_any  prob_prep_any_restart_choice 
  rate_test_startprep_any    rate_choose_stop_prep_oral
prep_any_strategy   prob_prep_any_visit_counsel  rate_test_onprep_any  prep_willingness_threshold  
prob_prep_any_restart_choice  
prob_prep_oral_b  rel_prep_oral_adh_younger prep_oral_efficacy    
higher_future_prep_oral_cov  prob_prep_cab_b  prob_prep_len_b prob_prep_ami_b  prep_cab_efficacy prep_len_efficacy
rate_choose_stop_prep_cab   prep_cab_effect_inm_partner  
rate_choose_stop_prep_len rate_choose_stop_prep_ami   prep_len_effect_cam_partner 
res_trans_factor_ii   rr_res_cab_dol 
rel_pr_inm_cab_prep_tail_primary  hivtest_type_1_init_prep_cab   hivtest_type_1_prep_cab
sens_ttype1_prep_cab_primary sens_ttype1_prep_cab_inf3m sens_ttype1_prep_cab_infge6m
sens_ttype3_prep_cab_primary sens_ttype3_prep_cab_inf3m sens_ttype3_prep_cab_infge6m
rel_pr_cam_len_prep_tail_primary  hivtest_type_1_init_prep_len   hivtest_type_1_prep_len
sens_ttype1_prep_len_primary sens_ttype1_prep_len_inf3m sens_ttype1_prep_len_infge6m
sens_ttype3_prep_len_primary sens_ttype3_prep_len_inf3m sens_ttype3_prep_len_infge6m

effect_sw_prog_prep_any prob_prep_any_restart_choice dol_higher_potency  cab_time_to_lower_threshold_g
sens_tests_prep_cab  pr_inm_cab_prep_primary
sens_tests_prep_len  pr_cam_len_prep_primary
pref_prep_cab_beta_s1  testt1_prep_cab_eff_on_res_prim 
pref_prep_cablen_beta_s1  testt1_prep_len_eff_on_res_prim  
incr_res_risk_cab_inf_3m  reg_option_107_after_cab
p_emerge_inm_res_cab_notpr rate_self_test self_test_targeting
rr_return_pop_wide_tld rr_interrupt_pop_wide_tld   
p_nactive_art_start_lt1p5 p_nactive_art_start_lt2  p_nactive_art_start_lt3  res_level_dol_cab_mut  pr_res_dol
lencab_uptake lencab_uptake_vlg1000  rate_return_for_lencab  date_prep_cab_intro pr_res_len  by rr_mort_tdf_prep prep_dependent_prev_vg1000

 prob_pos_self_test_conf

prob_sbp_increase sbp_cal_eff prob_test_sbp_undiagnosed prob_test_sbp_diagnosed prob_htn_link
prob_imm_htn_tx_s1 prob_imm_htn_tx_s2 prob_start_htn_tx_s1 prob_start_htn_tx_s2 prob_restart_htn_tx_s1 prob_restart_htn_tx_s2 prob_test_sbp_comm prob_htn_link 
prob_visit_htn_v1 prob_visit_htn_v2 prob_visit_htn_v3 prob_visit_htn_v4 prob_visit_htn_v5 

;

%macro par(p=);

* &p ;
proc means noprint data=f; var &p ; output out=y_ mean= &p; by run ; where cald = 2027; run;
data &p ; set  y_ ; drop _TYPE_ _FREQ_;run;

%mend par; 

%par(p=sf); 
%par(p=sex_beh_trans_matrix_m ); %par(p=sex_beh_trans_matrix_w ); %par(p=sex_age_mixing_matrix_m ); %par(p=sex_age_mixing_matrix_w ); %par(p=p_rred_p );
%par(p=p_hsb_p ); %par(p=newp_factor ); %par(p=eprate ) %par(p=conc_ep ); %par(p=ch_risk_diag ); %par(p=ch_risk_diag_newp );
%par(p=ych_risk_beh_newp ); %par(p=ych2_risk_beh_newp ); %par(p=ych_risk_beh_ep ); %par(p=exp_setting_lower_p_vl1000 );
%par(p=external_exp_factor ); %par(p=rate_exp_set_lower_p_vl1000 ); %par(p=prob_pregnancy_base ); %par(p=fold_change_w );
%par(p=fold_change_yw ); %par(p=fold_change_sti ); %par(p=tr_rate_undetec_vl); %par(p=super_infection_pop ); %par(p= super_inf_res ); 
%par(p=an_lin_incr_test );
%par(p=date_test_rate_plateau );  %par(p=incr_test_rate_sympt ); %par(p=max_freq_testing );
%par(p=test_targeting ); %par(p=fx );  %par(p=gx );  %par(p=adh_pattern ); %par(p=prob_loss_at_diag ); %par(p=pr_art_init ); 
%par(p=rate_lost ); %par(p=prob_lost_art ); %par(p=rate_return ); %par(p=rate_restart ); %par(p=rate_int_choice ); %par(p=date_prep_len_intro);
%par(p=prep_ami_efficacy ); %par(p=dur_prep_ami_scaleup ); %par(p=add_prob_prep_b_ami ); %par(p=annual_testing_prep_ami );
%par(p=rate_choose_stop_prep_ami ); %par(p=add_pref_prep_ami ); %par(p=pref_prep_ami_beta_s1 ); %par(p=prep_ami_effect_res_partner );
%par(p=prep_ami_adh_uplift );
%par(p=clinic_not_aw_int_frac ); %par(p=res_trans_factor_nn ); %par(p=rate_loss_persistence ); %par(p=incr_rate_int_low_adh );
%par(p=poorer_cd4rise_fail_nn ); %par(p=poorer_cd4rise_fail_ii ); %par(p=rate_res_ten );  
%par(p=fold_change_mut_risk ); %par(p=adh_effect_of_meas_alert ); %par(p=pr_switch_line ); %par(p=prob_vl_meas_done );
%par(p=red_adh_tb_adc ); %par(p=red_adh_tox_pop ); %par(p=add_eff_adh_nnrti ); %par(p=altered_adh_sec_line );
%par(p=prob_return_adc ); %par(p=prob_lossdiag_adctb ); %par(p=prob_lossdiag_non_tb_who3e); %par(p=higher_newp_less_engagement );
%par(p=fold_tr ); %par(p=fold_tr_newp); %par(p=switch_for_tox ); %par(p=rate_test_startprep_any ); 
%par(p=circ_inc_rate ); %par(p=p_hard_reach_w ); %par(p=hard_reach_higher_in_men );
%par(p=p_hard_reach_m ); %par(p=inc_cat ); %par(p= base_rate_sw );  %par(p= base_rate_stop_sexwork );    %par(p= rred_a_p );
%par(p= rr_int_tox );     %par(p= nnrti_res_no_effect );  %par(p= double_rate_gas_tox_taz );   
%par(p= incr_mort_risk_dol_weightg ); %par(p=prep_any_strategy ); %par(p=reg_option_107_after_cab);

%par(p=effect_visit_prob_diag_l);  %par(p=tb_base_prob_diag_l); %par(p=crypm_base_prob_diag_l); %par(p=tblam_eff_prob_diag_l);  
%par(p=crag_eff_prob_diag_l);%par(p=sbi_base_prob_diag_l); %par(p=rel_rate_death_tb_diag_e); %par(p=rel_rate_death_oth_adc_diag_e); 
%par(p=rel_rate_death_crypm_diag_e);%par(p=rel_rate_death_sbi_diag_e);  %par(p=incr_death_rate_tb); %par(p=incr_death_rate_oth_adc);
%par(p=incr_death_rate_crypm); %par(p=incr_death_rate_sbi);%par(p=cm_1stvis_return_vlmg1000);  %par(p=crag_cd4_l200); %par(p=crag_cd4_l100);  
%par(p=tblam_cd4_l200);  %par(p=tblam_cd4_l100);    %par(p=effect_tb_proph);   %par(p=effect_crypm_proph);  %par(p=effect_sbi_proph);

 %par(p=sw_trans_matrix);
%par(p=zero_tdf_activity_k65r );  %par(p=zero_3tc_activity_m184 ); 
%par(p=red_adh_multi_pill_pop );   %par(p=greater_disability_tox );	   %par(p=greater_tox_zdv ); 

%par(p=effect_sw_prog_prep_any);  %par(p=prob_prep_any_restart_choice);  
%par(p=prob_prep_any_visit_counsel);  %par(p=rate_test_onprep_any); %par(p=prep_willingness_threshold);  
%par(p=prob_prep_any_restart_choice);  
%par(p=prob_prep_oral_b);  %par(p=rel_prep_oral_adh_younger); %par(p=prep_oral_efficacy);    
%par(p=rate_choose_stop_prep_oral);  %par(p=higher_future_prep_oral_cov);  %par(p=prob_prep_cab_b);  %par(p=prep_cab_efficacy);
 %par(p=prob_prep_len_b); %par(p=prob_prep_ami_b);  %par(p=prep_len_efficacy);
%par(p=rate_choose_stop_prep_cab);   %par(p=prep_cab_effect_inm_partner);  
%par(p=rate_choose_stop_prep_len); %par(p=rate_choose_stop_prep_ami);   %par(p=prep_len_effect_cam_partner); 
%par(p=res_trans_factor_ii);   %par(p=rr_res_cab_dol); %par(p=dol_higher_potency); %par(p=cab_time_to_lower_threshold_g); 

%par(p=rel_pr_inm_cab_prep_tail_primary);      %par(p=hivtest_type_1_init_prep_cab);   %par(p=hivtest_type_1_prep_cab);
 %par(p=sens_ttype1_prep_cab_primary);  %par(p=sens_ttype1_prep_cab_inf3m);  %par(p=sens_ttype1_prep_cab_infge6m);
 %par(p=sens_ttype3_prep_cab_primary);  %par(p=sens_ttype3_prep_cab_inf3m);  %par(p=sens_ttype3_prep_cab_infge6m);
 %par(p=sens_tests_prep_cab);  %par(p=pr_inm_cab_prep_primary); %par(p=pr_cam_len_prep_primary);
%par(p=pref_prep_cab_beta_s1); %par(p=testt1_prep_cab_eff_on_res_prim);  
%par(p=rel_pr_inm_len_prep_tail_primary);      %par(p=hivtest_type_1_init_prep_len);   %par(p=hivtest_type_1_prep_len);
 %par(p=sens_ttype1_prep_len_primary);  %par(p=sens_ttype1_prep_len_inf3m);  %par(p=sens_ttype1_prep_len_infge6m);
 %par(p=sens_ttype3_prep_len_primary);  %par(p=sens_ttype3_prep_len_inf3m);  %par(p=sens_ttype3_prep_len_infge6m);
 %par(p=sens_tests_prep_len);  %par(p=pr_inm_len_prep_primary);
%par(p=pref_prep_cablen_beta_s1); %par(p=testt1_prep_len_eff_on_res_prim);  
%par(p=incr_res_risk_cab_inf_3m);  %par(p=rate_self_test);
%par(p=p_emerge_inm_res_cab_notpr);  %par(p=date_prep_cab_intro);
%par(p=rr_return_pop_wide_tld); %par(p=rr_interrupt_pop_wide_tld);  
   %par(p=res_level_dol_cab_mut); %par(p=pr_res_dol);
%par(p=lencab_uptake); %par(p=lencab_uptake_vlg1000);  %par(p=rate_return_for_lencab);  %par(p=prob_strong_pref_lencab); %par(p=pr_res_len)
%par(p=rr_mort_tdf_prep); %par(p=prep_dependent_prev_vg1000);  %par(p=self_test_targeting);
 %par(p=prob_pos_self_test_conf);
%par(p=prob_sbp_increase sbp_cal_eff);  %par(p=prob_test_sbp_undiagnosed);  %par(p=prob_test_sbp_diagnosed);  %par(p=prob_htn_link); 
%par(p=prob_imm_htn_tx_s1);  %par(p=prob_imm_htn_tx_s2);  %par(p=prob_start_htn_tx_s1);  %par(p=prob_start_htn_tx_s2);  %par(p=prob_restart_htn_tx_s1);  %par(p=prob_restart_htn_tx_s2);  
%par(p=prob_test_sbp_comm);  %par(p=prob_htn_link); %par(p=prob_visit_htn_v1);  %par(p=prob_visit_htn_v2);  %par(p=prob_visit_htn_v3);  %par(p=prob_visit_htn_v4);  %par(p=prob_visit_htn_v5);  



data a.wide_par2; merge 

sf sex_beh_trans_matrix_m sex_beh_trans_matrix_w sex_age_mixing_matrix_m sex_age_mixing_matrix_w p_rred_p
p_hsb_p newp_factor eprate conc_ep ch_risk_diag ch_risk_diag_newp
ych_risk_beh_newp ych2_risk_beh_newp ych_risk_beh_ep exp_setting_lower_p_vl1000
external_exp_factor rate_exp_set_lower_p_vl1000 prob_pregnancy_base fold_change_w
fold_change_yw fold_change_sti tr_rate_undetec_vl super_infection_pop  super_inf_res  an_lin_incr_test
date_test_rate_plateau incr_test_rate_sympt max_freq_testing
test_targeting fx gx adh_pattern prob_loss_at_diag pr_art_init 
rate_lost prob_lost_art rate_return rate_restart rate_int_choice date_prep_len_intro
clinic_not_aw_int_frac res_trans_factor_nn rate_loss_persistence incr_rate_int_low_adh
poorer_cd4rise_fail_nn poorer_cd4rise_fail_ii rate_res_ten
fold_change_mut_risk adh_effect_of_meas_alert pr_switch_line prob_vl_meas_done
red_adh_tb_adc red_adh_tox_pop add_eff_adh_nnrti altered_adh_sec_line
prob_return_adc prob_lossdiag_adctb prob_lossdiag_non_tb_who3e higher_newp_less_engagement
fold_tr fold_tr_newp switch_for_tox  
circ_inc_rate p_hard_reach_w hard_reach_higher_in_men
p_hard_reach_m inc_cat  base_rate_sw base_rate_stop_sexwork    rred_a_p
rr_int_tox   nnrti_res_no_effect  double_rate_gas_tox_taz   
incr_mort_risk_dol_weightg   sw_trans_matrix
zero_tdf_activity_k65r  zero_3tc_activity_m184  red_adh_multi_pill_pop   greater_disability_tox	  greater_tox_zdv

prep_ami_efficacy dur_prep_ami_scaleup add_prob_prep_b_ami annual_testing_prep_ami rate_choose_stop_prep_ami add_pref_prep_ami pref_prep_ami_beta_s1
prep_ami_effect_res_partner prep_ami_adh_uplift

effect_visit_prob_diag_l  tb_base_prob_diag_l crypm_base_prob_diag_l tblam_eff_prob_diag_l  crag_eff_prob_diag_l sbi_base_prob_diag_l
rel_rate_death_tb_diag_e rel_rate_death_oth_adc_diag_e rel_rate_death_crypm_diag_e  rel_rate_death_sbi_diag_e
incr_death_rate_tb incr_death_rate_oth_adc incr_death_rate_crypm incr_death_rate_sbi  cm_1stvis_return_vlmg1000  
crag_cd4_l200 crag_cd4_l100  tblam_cd4_l200  tblam_cd4_l100    effect_tb_proph   effect_crypm_proph  effect_sbi_proph

effect_sw_prog_prep_any  prob_prep_any_restart_choice 
  rate_test_startprep_any    rate_choose_stop_prep_oral
prep_any_strategy   prob_prep_any_visit_counsel  rate_test_onprep_any  prep_willingness_threshold  
prob_prep_any_restart_choice  
prob_prep_oral_b  rel_prep_oral_adh_younger prep_oral_efficacy    
higher_future_prep_oral_cov  prob_prep_cab_b  prep_cab_efficacy prob_prep_len_b prob_prep_ami_b  prep_len_efficacy
  res_trans_factor_ii  rr_res_cab_dol  

rate_choose_stop_prep_cab   prep_cab_effect_inm_partner
rel_pr_inm_cab_prep_tail_primary    hivtest_type_1_init_prep_cab   hivtest_type_1_prep_cab
sens_ttype1_prep_cab_primary sens_ttype1_prep_cab_inf3m sens_ttype1_prep_cab_infge6m
sens_ttype3_prep_cab_primary sens_ttype3_prep_cab_inf3m sens_ttype3_prep_cab_infge6m

rate_choose_stop_prep_len rate_choose_stop_prep_ami   prep_len_effect_cam_partner
rel_pr_inm_len_prep_tail_primary    hivtest_type_1_init_prep_len   hivtest_type_1_prep_len
sens_ttype1_prep_len_primary sens_ttype1_prep_len_inf3m sens_ttype1_prep_len_infge6m
sens_ttype3_prep_len_primary sens_ttype3_prep_len_inf3m sens_ttype3_prep_len_infge6m

effect_sw_prog_prep_any prob_prep_any_restart_choice dol_higher_potency  cab_time_to_lower_threshold_g
sens_tests_prep_cab  pr_inm_cab_prep_primary sens_tests_prep_len  pr_cam_len_prep_primary

pref_prep_cab_beta_s1  testt1_prep_cab_eff_on_res_prim  

pref_prep_cablen_beta_s1  testt1_prep_len_eff_on_res_prim   rate_self_test

incr_res_risk_cab_inf_3m  reg_option_107_after_cab
rr_return_pop_wide_tld rr_interrupt_pop_wide_tld   
 date_prep_cab_intro 

p_emerge_inm_res_cab_notpr res_level_dol_cab_mut  pr_res_dol  lencab_uptake lencab_uptake_vlg1000  prob_strong_pref_lencab  rate_return_for_lencab

pr_res_len prep_dependent_prev_vg1000  self_test_targeting

 prob_pos_self_test_conf

prob_sbp_increase sbp_cal_eff prob_test_sbp_undiagnosed prob_test_sbp_diagnosed prob_htn_link
prob_imm_htn_tx_s1 prob_imm_htn_tx_s2 prob_start_htn_tx_s1 prob_start_htn_tx_s2 prob_restart_htn_tx_s1 prob_restart_htn_tx_s2 prob_test_sbp_comm prob_htn_link 
prob_visit_htn_v1 prob_visit_htn_v2 prob_visit_htn_v3 prob_visit_htn_v4 prob_visit_htn_v5 

;

run;
proc sort; by run;run;


* To get one row per run;



  data  a.w_alimatravir   ; 
  merge a.wide_outputs   a.wide_par2    ;
  by run;






   libname a "C:\Users\w3sth\Dropbox (UCL)\hiv synthesis ssa unified program\output files\alimatravir_2\";


data f; set a.w_alimatravir ;


if prevalence1549w_24 < 0.35 ;
if prevalence1549m_24 < 0.25 ;
if incidence1549m_24 < 1.5;
if incidence1549w_24 < 2.5;
if max(incidence1549m_24, incidence1549w_24) > 0.05;
if p_diag_m_24 > 0.70;
if p_diag_w_24 > 0.75;
if p_onart_diag_m_24 > 0.80;
if p_onart_diag_w_24 > 0.85;
if p_onart_vl1000_m_24 > 0.75;
if p_onart_vl1000_w_24 > 0.80;


/*

ods html;
proc print noobs; var run; run;
ods html close;

*/

d_p_tested_incl_self_10y_2 = p_tested_incl_self_10y_2 -  p_tested_incl_self_10y_1; 

d_p_diag_10y_2_1 = p_diag_10y_2 - p_diag_10y_1;

d_p_onart_diag_10y_2_1 = p_onart_diag_10y_2 - p_onart_diag_10y_1;

d_p_onart_vl1000_10y_2_1 = p_onart_vl1000_10y_2 - p_onart_vl1000_10y_1;

d_prop_1564_onprep_10y_2 = prop_1564_onprep_10y_2 - prop_1564_onprep_10y_1 ;

d_p_diagnosed_hypert_1549_10y_2 = p_diagnosed_hypert_1549_10y_2 - p_diagnosed_hypert_1549_10y_1;


d_n_death_hiv_10y_2_1 = n_death_hiv_10y_2 - n_death_hiv_10y_1;
r_n_death_hiv_10y_2_1 = n_death_hiv_10y_2 / n_death_hiv_10y_1;
d_n_death_hiv_50y_2_1 = n_death_hiv_50y_2 - n_death_hiv_50y_1;
r_n_death_hiv_50y_2_1 = n_death_hiv_50y_2 / n_death_hiv_50y_1;
d_n_death_hiv_10y_3_1 = n_death_hiv_10y_3 - n_death_hiv_10y_1;
r_n_death_hiv_10y_3_1 = n_death_hiv_10y_3 / n_death_hiv_10y_1;
d_n_death_hiv_50y_3_1 = n_death_hiv_50y_3 - n_death_hiv_50y_1;
r_n_death_hiv_50y_3_1 = n_death_hiv_50y_3 / n_death_hiv_50y_1;


* sensitivity analysis around cost;
* dcab_cost_50y_2 = dcab_cost_50y_2 * 0.50;
* dlen_cost_50y_2 = dlen_cost_50y_2 * 0.50;

dart_cost_y_50y_1 = dzdv_cost_50y_1 + dten_cost_50y_1 + d3tc_cost_50y_1 + dnev_cost_50y_1 + dlpr_cost_50y_1 + ddar_cost_50y_1 + dtaz_cost_50y_1 +  defa_cost_50y_1
+ ddol_cost_50y_1 + dcab_cost_50y_1 + dlen_cost_50y_1;

dart_cost_y_50y_2 = dzdv_cost_50y_2 + dten_cost_50y_2 + d3tc_cost_50y_2 + dnev_cost_50y_2 + dlpr_cost_50y_2 + ddar_cost_50y_2 + dtaz_cost_50y_2 +  defa_cost_50y_2
+ ddol_cost_50y_2 + dcab_cost_50y_2 + dlen_cost_50y_2;


* checked that this the same as dcost_50y_1 etc so over-writing so can change individual costs;
 

dcost_50y_1 = dart_cost_y_50y_1 + dadc_cost_50y_1 + dcd4_cost_50y_1 + dvl_cost_50y_1 + dvis_cost_50y_1 + dnon_tb_who3_cost_50y_1 + 
					dcot_cost_50y_1 + dtb_cost_50y_1 + dres_cost_50y_1 + dtest_cost_50y_1 + d_t_adh_int_cost_50y_1 + dswitchline_cost_50y_1 + 
					dcost_circ_50y_1 + dcost_condom_dn_50y_1 + dcost_child_hiv_50y_1 + dcost_non_aids_pre_death_50y_1 + dcost_drug_level_test_50y_1
					+ dcost_prep_visit_50y_1 + dcost_prep_50y_1 + dcost_sw_program_50y_1  + dcost_self_test_50y_1
					 ;			

dcost_50y_2 = dart_cost_y_50y_2 + dadc_cost_50y_2 + dcd4_cost_50y_2 + dvl_cost_50y_2 + dvis_cost_50y_2 + dnon_tb_who3_cost_50y_2 + 
					dcot_cost_50y_2 + dtb_cost_50y_2 + dres_cost_50y_2 + dtest_cost_50y_2 + d_t_adh_int_cost_50y_2 + dswitchline_cost_50y_2 + 
					dcost_circ_50y_2 + dcost_condom_dn_50y_2 + dcost_child_hiv_50y_2 + dcost_non_aids_pre_death_50y_2 + dcost_drug_level_test_50y_2
					+ dcost_prep_visit_50y_2 + dcost_prep_50y_2  + dcost_sw_program_50y_2 + dcost_self_test_50y_2
					 ;


d_dcost_50y_2_1 = dcost_50y_2 - dcost_50y_1;
d_dcost_10y_2_1 = dcost_10y_2 - dcost_10y_1;
d_dcost_20y_2_1 = dcost_20y_2 - dcost_20y_1;

d_ddaly_50y_2_1 = ddaly_50y_1 - ddaly_50y_2; * dalys averted;
d_ddaly_10y_2_1 = ddaly_10y_1 - ddaly_10y_2; * dalys averted;
d_ddaly_20y_2_1 = ddaly_20y_1 - ddaly_20y_2; * dalys averted;


d_dcost_5p_50y_2_1 = dcost_5p_50y_2 - dcost_5p_50y_1;

d_ddaly_5p_50y_2_1 = ddaly_5p_50y_1 - ddaly_5p_50y_2; * dalys averted;


dalys_averted_2_1=0; if d_ddaly_50y_2_1 > 0 then dalys_averted_2_1=1;

d_ddaly_gbd_50y_2_1 = ddaly_gbd_50y_1 - ddaly_gbd_50y_2; * dalys averted;

netdaly500_1 = ddaly_50y_1 + (dcost_50y_1 / 0.0005);
netdaly500_2 = ddaly_50y_2 + (dcost_50y_2 / 0.0005);

min_netdaly500 = min(netdaly500_1, netdaly500_2);


d_netdaly500_2_1 = netdaly500_1 - netdaly500_2; * net dalys averted ;

netdaly_gbd500_1 = ddaly_gbd_50y_1 + (dcost_50y_1 / 0.0005);
netdaly_gbd500_2 = ddaly_gbd_50y_2 + (dcost_50y_2 / 0.0005);

min_netdaly_gbd500 = min(netdaly_gbd500_1, netdaly_gbd500_2);

d_netdaly_gbd500_2_1 = netdaly_gbd500_1 - netdaly_gbd500_2; * net daly_gbds averted ;

netdaly300_1 = ddaly_50y_1 + (dcost_50y_1 / 0.0003);
netdaly300_2 = ddaly_50y_2 + (dcost_50y_2 / 0.0003);

netdaly300_10y_1 = ddaly_10y_1 + (dcost_10y_1 / 0.0003);
netdaly300_10y_2 = ddaly_10y_2 + (dcost_10y_2 / 0.0003);
netdaly300_20y_1 = ddaly_20y_1 + (dcost_20y_1 / 0.0003);
netdaly300_20y_2 = ddaly_20y_2 + (dcost_20y_2 / 0.0003);

netdaly300_5p_1 = ddaly_5p_50y_1 + (dcost_5p_50y_1 / 0.0003);
netdaly300_5p_2 = ddaly_5p_50y_2 + (dcost_5p_50y_2 / 0.0003);

min_netdaly300 = min(netdaly300_1, netdaly300_2);
min_netdaly300_1_2 = min(netdaly300_1, netdaly300_2);

if netdaly300_1 = min_netdaly300_1_2 then lowest_netdaly300_1_2=1;
if netdaly300_2 = min_netdaly300_1_2 then lowest_netdaly300_1_2=2;

d_netdaly300_2_1 = netdaly300_1 - netdaly300_2; * net dalys averted ;
d_netdaly300_5p_2_1 = netdaly300_5p_1 - netdaly300_5p_2; * net dalys averted ;
d_netdaly300_10y_2_1 = netdaly300_10y_1 - netdaly300_10y_2; * net dalys averted ;
d_netdaly300_20y_2_1 = netdaly300_20y_1 - netdaly300_20y_2; * net dalys averted ;

ce_300_1_2 = 0; if lowest_netdaly300_1_2 = 2 then ce_300_1_2 = 1; x_ce_300_1_2 = 1 - ce_300_1_2;

netdaly150_1 = ddaly_50y_1 + (dcost_50y_1 / 0.00015);
netdaly150_2 = ddaly_50y_2 + (dcost_50y_2 / 0.00015);

min_netdaly150 = min(netdaly150_1, netdaly150_2);
min_netdaly150_1_2 = min(netdaly150_1, netdaly150_2);

d_netdaly150_2_1 = netdaly150_1 - netdaly150_2; * net dalys averted ;

if netdaly150_1 = min_netdaly150_1_2 then lowest_netdaly150_1_2=1;
if netdaly150_2 = min_netdaly150_1_2 then lowest_netdaly150_1_2=2;

ce_150_1_2 = 0; if lowest_netdaly150_1_2 = 2 then ce_150_1_2 = 1; x_ce_150_1_2 = 1 - ce_150_1_2;

if netdaly500_1 = min_netdaly500 then lowest_netdaly=1;
if netdaly500_2 = min_netdaly500 then lowest_netdaly=2;

if netdaly500_1 = min_netdaly500_1_2 then lowest_netdaly500_1_2=1;
if netdaly500_2 = min_netdaly500_1_2 then lowest_netdaly500_1_2=2;

ce_500_1_2 = 0; if lowest_netdaly500_1_2 = 2 then ce_500_1_2 = 1; x_ce_500_1_2 = 1 - ce_500_1_2;

if netdaly_gbd500_1 = min_netdaly_gbd500 then lowest_netdaly_gbd=1;
if netdaly_gbd500_2 = min_netdaly_gbd500 then lowest_netdaly_gbd=2;

if netdaly300_1 = min_netdaly300 then lowest_netdaly300=1;
if netdaly300_2 = min_netdaly300 then lowest_netdaly300=2;

if netdaly150_1 = min_netdaly150 then lowest_netdaly150=1;
if netdaly150_2 = min_netdaly150 then lowest_netdaly150=2;

min_ddaly_50y = min(ddaly_50y_1, ddaly_50y_2);
min_ddaly_50y_1_2 = min(ddaly_50y_1, ddaly_50y_2);

if ddaly_50y_1 = min_ddaly_50y then lowest_ddaly=1;
if ddaly_50y_2 = min_ddaly_50y then lowest_ddaly=2;

if ddaly_50y_1 = min_ddaly_50y_1_2 then lowest_ddaly_1_2=1;
if ddaly_50y_2 = min_ddaly_50y_1_2 then lowest_ddaly_1_2=2;

min_dcost_50y = min(dcost_50y_1, dcost_50y_2);
min_dcost_50y_1_2 = min(dcost_50y_1, dcost_50y_2);

if dcost_50y_1 = min_dcost_50y then lowest_dcost=1;
if dcost_50y_2 = min_dcost_50y then lowest_dcost=2;

if dcost_50y_1 = min_dcost_50y_1_2 then lowest_dcost_1_2=1;
if dcost_50y_2 = min_dcost_50y_1_2 then lowest_dcost_1_2=2;

dcost_clinical_care_hiv_50y_1 = dadc_cost_50y_1 + dnon_tb_who3_cost_50y_1 + dtb_cost_50y_1 + d_t_adh_int_cost_50y_1 + dswitchline_cost_50y_1 + dcot_cost_50y_1
+ dcost_non_aids_pre_death_50y_1 + dres_cost_50y_1;
dcost_clinical_care_hiv_50y_2 = dadc_cost_50y_2 + dnon_tb_who3_cost_50y_2 + dtb_cost_50y_2 + d_t_adh_int_cost_50y_2 + dswitchline_cost_50y_2 + dcot_cost_50y_2
+ dcost_non_aids_pre_death_50y_2 + dres_cost_50y_2;
dcost_clinical_care_hiv_50y_3 = dadc_cost_50y_3 + dnon_tb_who3_cost_50y_3 + dtb_cost_50y_3 + d_t_adh_int_cost_50y_3 + dswitchline_cost_50y_3 + dcot_cost_50y_3
+ dcost_non_aids_pre_death_50y_3 + dres_cost_50y_3;

d_prop_elig_on_prep_3y_1_2 = prop_elig_on_prep_3y_2 - prop_elig_on_prep_3y_1;
d_p_onart_diag_3y_1_2 = p_onart_diag_3y_2 - p_onart_diag_3y_1;
d_p_diag_3y_1_2 = p_diag_3y_2 - p_diag_3y_1;
d_p_onart_vl1000_3y_1_2 = p_onart_vl1000_3y_2 - p_onart_vl1000_3y_1;

d_n_self_tested_10y_2_1 = n_self_tested_10y_2 - n_self_tested_10y_1 ;

d_n_tested_10y_2_1 = n_tested_10y_2 - n_tested_10y_1 ;
d_n_tested_3y_2_1 = n_tested_3y_2 - n_tested_3y_1 ;

d_p_diag_10y_2_1 = p_diag_10y_2 - p_diag_10y_1;

d_p_onart_diag_10y_2_1 = p_onart_diag_10y_2 - p_onart_diag_10y_1;
d_p_onart_diag_10y_3_1 = p_onart_diag_10y_3 - p_onart_diag_10y_1;

d_p_onart_vl1000_10y_2_1 = p_onart_vl1000_10y_2 - p_onart_vl1000_10y_1;

d_p_diag_ehr_10y_2_1 = p_diag_ehr_10y_2 - p_diag_ehr_10y_1;
d_p_onart_diag_ehr_10y_2_1 = p_onart_diag_ehr_10y_2 - p_onart_diag_ehr_10y_1;
d_p_onart_vl1000_ehr_10y_2_1 = p_onart_vl1000_ehr_10y_2 - p_onart_vl1000_ehr_10y_1;

d_p_vl1000_10y_2_1 = p_vl1000_10y_2 - p_vl1000_10y_1;

d_prevalence_vg1000_10y_2_1 = prevalence_vg1000_10y_2 - prevalence_vg1000_10y_1;

r_prevalence_vg1000_10y_2_1 = prevalence_vg1000_10y_2 / prevalence_vg1000_10y_1;

d_n_death_hiv_10y_2_1 = n_death_hiv_10y_2 - n_death_hiv_10y_1 ;

r_n_death_hiv_10y_2_1 = n_death_hiv_10y_2 / n_death_hiv_10y_1 ;

r_incidence1549_10y_2_1 = incidence1549_10y_2 / incidence1549_10y_1 ;

r_mtct_prop_10y_2_1 = mtct_prop_10y_2 / mtct_prop_10y_1 ;

r_n_mtct_10y_2_1 = n_mtct_10y_2 / n_mtct_10y_1 ;

p_diag_w_25 = p_diag_w_25 / 100;
p_diag_m_25 = p_diag_m_25 / 100;

if incidence1549m_25 < 0.15 then incidence1549m_25_g=1;
if 0.15 <= incidence1549m_25 < 0.30 then incidence1549m_25_g=2;
if 0.30 <= incidence1549m_25 < 0.45 then incidence1549m_25_g=3;
if 0.45 <= incidence1549m_25 < 0.60 then incidence1549m_25_g=4;
if 0.60 <= incidence1549m_25 < 0.75 then incidence1549m_25_g=5;
if 0.75 <= incidence1549m_25        then incidence1549m_25_g=6;

if prevalence1549_25 < 0.05 then prevalence1549_25_g=1;
if 0.05 <= prevalence1549_25 < 0.10 then prevalence1549_25_g=2;
if 0.10 <= prevalence1549_25 < 0.15 then prevalence1549_25_g=3;
if 0.15 <= prevalence1549_25 < 0.20 then prevalence1549_25_g=4;
if 0.20 <= prevalence1549_25        then prevalence1549_25_g=5;

if p_diag_m_25 < 0.70 then p_diag_m_25_g=1;
if 0.70 <= p_diag_m_25 < 0.75 then p_diag_m_25_g=2;
if 0.75 <= p_diag_m_25 < 0.80 then p_diag_m_25_g=3;
if 0.80 <= p_diag_m_25 < 0.85 then p_diag_m_25_g=4;
if 0.85 <= p_diag_m_25 < 0.90 then p_diag_m_25_g=5;
if 0.90 <= p_diag_m_25        then p_diag_m_25_g=6;

if p_onart_diag_m_25 < 0.70 then p_onart_diag_m_25_g=1;
if 0.70 <= p_onart_diag_m_25 < 0.75 then p_onart_diag_m_25_g=2;
if 0.75 <= p_onart_diag_m_25 < 0.80 then p_onart_diag_m_25_g=3;
if 0.80 <= p_onart_diag_m_25 < 0.85 then p_onart_diag_m_25_g=4;
if 0.85 <= p_onart_diag_m_25 < 0.90 then p_onart_diag_m_25_g=5;
if 0.90 <= p_onart_diag_m_25 < 0.95 then p_onart_diag_m_25_g=6;
if 0.95 <= p_onart_diag_m_25        then p_onart_diag_m_25_g=7;

if p_onart_vl1000_m_25 < 0.80 then p_onart_vl1000_m_25_g=1;
if 0.80 <= p_onart_vl1000_m_25 < 0.85 then p_onart_vl1000_m_25_g=2;
if 0.85 <= p_onart_vl1000_m_25 < 0.90 then p_onart_vl1000_m_25_g=3;
if 0.90 <= p_onart_vl1000_m_25 < 0.95 then p_onart_vl1000_m_25_g=4;
if 0.95 <= p_onart_vl1000_m_25        then p_onart_vl1000_m_25_g=5;


if incidence1549w_25 < 0.15 then incidence1549w_25_g=1;
if 0.15 <= incidence1549w_25 < 0.30 then incidence1549w_25_g=2;
if 0.30 <= incidence1549w_25 < 0.45 then incidence1549w_25_g=3;
if 0.45 <= incidence1549w_25 < 0.60 then incidence1549w_25_g=4;
if 0.60 <= incidence1549w_25 < 0.75 then incidence1549w_25_g=5;
if 0.75 <= incidence1549w_25        then incidence1549w_25_g=6;

if p_diag_25 < 0.75 then p_diag_25_g=1;
if 0.75 <= p_diag_25 < 0.80 then p_diag_25_g=2;
if 0.80 <= p_diag_25 < 0.85 then p_diag_25_g=3;
if 0.85 <= p_diag_25 < 0.90 then p_diag_25_g=4;
if 0.90 <= p_diag_25        then p_diag_25_g=5;

if p_onart_diag_25 < 0.80 then p_onart_diag_25_g=1;
if 0.80 <= p_onart_diag_25 < 0.85 then p_onart_diag_25_g=2;
if 0.85 <= p_onart_diag_25 < 0.90 then p_onart_diag_25_g=3;
if 0.90 <= p_onart_diag_25 < 0.95 then p_onart_diag_25_g=4;
if 0.95 <= p_onart_diag_25        then p_onart_diag_25_g=5;

if p_onart_vl1000_25 < 0.80 then p_onart_vl1000_25_g=1;
if 0.80 <= p_onart_vl1000_25 < 0.85 then p_onart_vl1000_25_g=2;
if 0.85 <= p_onart_vl1000_25 < 0.90 then p_onart_vl1000_25_g=3;
if 0.90 <= p_onart_vl1000_25 < 0.95 then p_onart_vl1000_25_g=4;
if 0.95 <= p_onart_vl1000_25        then p_onart_vl1000_25_g=5;

if prevalence_vg1000_25 < 0.005 then prevalence_vg1000_25_g=1;
if 0.005 <= prevalence_vg1000_25 < 0.010 then prevalence_vg1000_25_g=2;
if 0.010 <= prevalence_vg1000_25 < 0.015 then prevalence_vg1000_25_g=3;
if 0.015 <= prevalence_vg1000_25 < 0.020 then prevalence_vg1000_25_g=4;
if 0.020 <= prevalence_vg1000_25 < 0.025 then prevalence_vg1000_25_g=5;
if 0.025 <= prevalence_vg1000_25 < 0.030 then prevalence_vg1000_25_g=6;
if 0.030 <= prevalence_vg1000_25 < 0.035 then prevalence_vg1000_25_g=7;
if 0.035 <= prevalence_vg1000_25 < 0.040 then prevalence_vg1000_25_g=8;
if 0.040 <= prevalence_vg1000_25        then prevalence_vg1000_25_g=9;

if p_diag_vl1000_25 < 0.80 then p_diag_vl1000_25_g=1;
if 0.80 <= p_diag_vl1000_25 < 0.85 then p_diag_vl1000_25_g=2;
if 0.85 <= p_diag_vl1000_25 < 0.90 then p_diag_vl1000_25_g=3;
if 0.90 <= p_diag_vl1000_25 < 0.93 then p_diag_vl1000_25_g=4;
if 0.93 <= p_diag_vl1000_25        then p_diag_vl1000_25_g=5;

if p_diag_25 < 0.80 then p_diag_25_g=1;
if 0.80 <= p_diag_25 < 0.85 then p_diag_25_g=2;
if 0.85 <= p_diag_25 < 0.90 then p_diag_25_g=3;
if 0.90 <= p_diag_25        then p_diag_25_g=4;

if p_onart_vl1000_25 < 0.85 then p_onart_vl1000_25_g=1;
if 0.85 <= p_onart_vl1000_25 < 0.90 then p_onart_vl1000_25_g=2;
if 0.90 <= p_onart_vl1000_25 < 0.95 then p_onart_vl1000_25_g=3;
if 0.95 <= p_onart_vl1000_25        then p_onart_vl1000_25_g=4;


if p_onart_diag_25 < 0.85 then p_onart_diag_25_g=1;
if 0.85 <= p_onart_diag_25 < 0.90 then p_onart_diag_25_g=2;
if 0.90 <= p_onart_diag_25 < 0.95 then p_onart_diag_25_g=3;
if 0.95 <= p_onart_diag_25        then p_onart_diag_25_g=4;


if incidence1549_25 < 0.15 then incidence1549_25_g=1;
if 0.15 <= incidence1549_25 < 0.30 then incidence1549_25_g=2;
if 0.30 <= incidence1549_25 < 0.45 then incidence1549_25_g=3;
if 0.45 <= incidence1549_25 < 0.60 then incidence1549_25_g=4;
if 0.60 <= incidence1549_25 < 0.75 then incidence1549_25_g=5;
if 0.75 <= incidence1549_25        then incidence1549_25_g=6;

if p_vl1000_25 < 0.80 then p_vl1000_25_g=1;
if 0.80 <= p_vl1000_25 < 0.85 then p_vl1000_25_g=2;
if 0.85 <= p_vl1000_25 < 0.90 then p_vl1000_25_g=3;
if 0.90 <= p_vl1000_25 < 0.95 then p_vl1000_25_g=4;
if 0.95 <= p_vl1000_25        then p_vl1000_25_g=5;

d_prop_elig_on_prep_10y_2 = prop_elig_on_prep_10y_2 - prop_elig_on_prep_10y_1;

d_prop_elig_on_prep_ehr_10y_2 = prop_elig_on_prep_ehr_10y_2 - prop_elig_on_prep_ehr_10y_1;

d_prop_1564_onprep_10y_2 = prop_1564_onprep_10y_2 - prop_1564_onprep_10y_1 ;

d_prop_elig_on_prep_50y_1_2 = prop_elig_on_prep_50y_2 - prop_elig_on_prep_50y_1;

prevalence1549_percent_25 = prevalence1549_25 * 100;

p_diag_percent_25 = p_diag_25 * 100;  
p_onart_diag_percent_25 = p_onart_diag_25 * 100; 
p_onart_vl1000_percent_25 = p_onart_vl1000_25 * 100;


n_tested_all_10y_1 = n_tested_10y_1 + n_self_tested_10y_1;
n_tested_all_10y_2 = n_tested_10y_2 + n_self_tested_10y_2;

d_n_tested_all_10y_2 = n_tested_all_10y_2 - n_tested_all_10y_1 ;

_incr_pref_prep_oral_comm_tld = incr_pref_prep_oral_comm_tld * 100;
_rr_interrupt_comm_tld = rr_interrupt_comm_tld * 10;
_rr_return_comm_tld = rr_return_comm_tld ;
_effect_comm_tld_hard_reach = effect_comm_tld_hard_reach * 10; 

_prob_pos_self_test_conf   = prob_pos_self_test_conf * 100;
_rate_self_test = rate_self_test * 100 ;

ratio_targeting_self_regular = log(self_test_targeting / test_targeting);

cost_decline = cost_3y_2 / cost_19 ;

cost_per_person_10y_2 = cost_10y_2 / n_alive_10y_2 ;



ods html;
title 'Characteristics of the setting scenarios in 2025 (median, 90% range)';
ods noproctitle;
proc means data=f   n p50  p5  p95 min max ;  
var prevalence1549w_25 prevalence1549m_25 prevalence1549_25 incidence1549m_25 incidence1549w_25 incidence1549_25 
p_diag_25 p_diag_w_25 p_diag_m_25 
p_onart_diag_25 p_onart_diag_w_25  p_onart_diag_m_25  
p_onart_vl1000_25 p_onart_vl1000_m_25 p_onart_vl1000_w_25
p_vl1000_25 p_vl1000_w_25 p_vl1000_m_25 
prevalence_vg1000_25   
p_onart_cd4_l200_25
p_onart_vl1000_w_1524_25 p_onart_vl1000_m_1524_25  
s_alive_25
p_hard_reach_25
incidence_prep_elig_25 incidence_onprep_25 incidence_prep_elig_nu_25
;
run;


proc means data=f median p5 p95 mean lclm uclm;
var

p_tested_incl_self_10y_1 p_tested_incl_self_10y_2  
n_tested_10y_1 n_tested_10y_2
p_diag_10y_1  p_diag_10y_2  

prevalence_vg1000_10y_2  prevalence_vg1000_10y_1

r_n_death_hiv_10y_2_1                                                           

incidence1549_10y_2  incidence1549_10y_1 r_incidence1549_10y_2_1 

r_n_mtct_10y_2_1

prop_elig_on_prep_10y_1 prop_elig_on_prep_10y_2  d_prop_elig_on_prep_10y_2 

prop_1564_onprep_10y_1 prop_1564_onprep_10y_2

prop_prep_cab_10y_1 prop_prep_cab_10y_2
prop_prep_len_10y_1 prop_prep_len_10y_2
prop_prep_ami_10y_1 prop_prep_ami_10y_2

n_prep_oral_10y_1 n_prep_oral_10y_2 
n_prep_cab_10y_1 n_prep_cab_10y_2
n_prep_len_10y_1 n_prep_len_10y_2
n_prep_ami_10y_1 n_prep_ami_10y_2


d_prop_1564_onprep_10y_2

;
 where date_prep_len_intro = 3000;
run;


title '';
proc means data=f mean lclm uclm;
var 

r_n_death_hiv_50y_2_1 

dcost_50y_1 dcost_50y_2 
d_dcost_50y_2_1 

ddaly_50y_1 ddaly_50y_2 
d_ddaly_50y_2_1  

netdaly300_1 netdaly300_2 
netdaly150_1 netdaly150_2 

;
run;
ods html close;


















