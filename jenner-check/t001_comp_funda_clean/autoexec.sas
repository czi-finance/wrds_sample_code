/* cap input rows for the captured run */
options obs=100;

/* --------------------------------------------------------------------
   czi-finance/wrds_sample_code ships src/comp_funda_clean.sas as a
   macro that reads WRDS-hosted remote libraries (comp.names, comp.funda,
   comp.secm, comp.funda_fncd, compsegd.seg_customer) via a WRDS
   RSUBMIT/remote-signon session. Those libraries hold licensed WRDS
   data and cannot be redistributed, so this autoexec builds small mock
   datasets that match the column shapes and types the macro reads,
   under a local `comp` / `compsegd` libname instead of the remote one.
   The macro body itself (src/comp_funda_clean.sas) is included verbatim
   and unmodified below in script.sas.
   -------------------------------------------------------------------- */

libname comp "./input/comp";
libname compsegd "./input/compsegd";

/* comp.names: one row per company (gvkey), with static identifiers */
data comp.names;
  length gvkey $6 conm $40 sic $4 naics $6;
  input gvkey $ conm & $40. sic $ naics $;
  datalines;
184996 TESLA_INC 3711 336111
001045 AMERICAN_AIRLINES 4512 481111
012345 GENERIC_MOTORS 3711 336112
006066 GENERAL_MOTORS 3711 336111
001300 FORD_MOTOR_CO 3711 336111
;
run;

/* comp.funda: Fundamentals Annual -- one row per gvkey x fiscal year */
data comp.funda;
  length gvkey $6 indfmt $4 consol $1 popsrc $1 datafmt $3 fic $3 curncd $3 curcd $3;
  input gvkey $ datadate :yymmdd10. fyear
        indfmt $ consol $ popsrc $ datafmt $ fic $ curncd $ curcd $
        sich naicsh at sale csho prcc_f seq ceq lct lt
        dltt mib txditc txdb itcb pstk pstkrv pstkl lo
        dlc cogs xsga revt xint ebitda;
  format datadate yymmdd10.;
  datalines;
184996 2017-12-31 2017 INDL C D STD USA USD USD 3711 336111 28655 11759 168 21.02 5825 6068 4970 17178 5754 100 0 0 0 0 0 0 0 3111 2065 500 11759 210 3111
184996 2018-12-31 2018 INDL C D STD USA USD USD 3711 336111 29740 21461 172 66.56 4923 5314 5741 20470 9404 100 0 0 0 0 0 0 0 4001 2834 700 21461 190 4001
001045 2017-12-31 2017 INDL C D STD USA USD USD 4512 481111 51396 42207 728 48.6 5794 8266 12432 47968 15497 0 0 0 0 0 0 0 0 30596 4351 1200 42207 622 3298
001045 2018-12-31 2018 INDL C D STD USA USD USD 4512 481111 62960 44541 725 34.24 2814 5548 13236 54946 17858 0 0 0 0 0 0 0 0 30596 4351 1200 44541 500 2985
006066 2017-12-31 2017 INDL C D STD USA USD USD 3711 336111 212482 145588 1454 41.75 43836 43836 40809 149060 10951 700 0 0 0 0 0 0 0 122726 10693 12103 145588 900 12800
006066 2018-12-31 2018 INDL C D STD USA USD USD 3711 336111 227339 147049 1454 34.5 40323 40323 43188 155841 10390 500 0 0 0 0 0 0 0 125046 11674 12539 147049 880 10893
001300 2017-12-31 2017 INDL C D STD USA USD USD 3711 336111 257876 156776 3980 12.49 33977 33977 43420 199436 87887 5000 0 0 0 0 0 0 0 118810 12042 12007 156776 730 12082
001300 2018-12-31 2018 INDL C D STD USA USD USD 3711 336111 256540 160338 3980 8.5 34901 34901 45459 205337 87747 5300 0 0 0 0 0 0 0 122457 11533 12279 160338 700 9316
;
run;

/* comp.secm: Security Monthly -- monthly market cap inputs */
data comp.secm;
  length gvkey $6;
  input gvkey $ datadate :yymmdd10. prccm cshoq primiss $ fic $ curcdm $;
  format datadate yymmdd10.;
  datalines;
184996 2018-03-30 66.15 168 P USA USD
184996 2019-03-29 62.19 172 P USA USD
001045 2018-03-30 51.83 728 P USA USD
001045 2019-03-29 32.71 725 P USA USD
006066 2018-03-30 38.15 1454 P USA USD
006066 2019-03-29 37.24 1454 P USA USD
001300 2018-03-30 10.98 3980 P USA USD
001300 2019-03-29 8.53 3980 P USA USD
;
run;

/* comp.funda_fncd: footnotes for a handful of fundamentals items */
data comp.funda_fncd;
  length gvkey $6 indfmt $4 consol $1 popsrc $1 datafmt $3 at_fn $2 sale_fn $2;
  input gvkey $ datadate :yymmdd10. fyear indfmt $ consol $ popsrc $ datafmt $ at_fn $ sale_fn $;
  format datadate yymmdd10.;
  datalines;
184996 2017-12-31 2017 INDL C D STD . .
184996 2018-12-31 2018 INDL C D STD AB .
001045 2017-12-31 2017 INDL C D STD . .
001045 2018-12-31 2018 INDL C D STD . .
006066 2017-12-31 2017 INDL C D STD . .
006066 2018-12-31 2018 INDL C D STD . AB
001300 2017-12-31 2017 INDL C D STD . .
001300 2018-12-31 2018 INDL C D STD . .
;
run;

/* compsegd.seg_customer: government customer segment sales */
data compsegd.seg_customer;
  length gvkey $6 ctype $8;
  input gvkey $ datadate :yymmdd10. ctype $ salecs;
  format datadate yymmdd10.;
  datalines;
001045 2017-12-31 GOVDOM 620
001045 2018-12-31 GOVDOM 590
001300 2017-12-31 GOVSTATE 410
001300 2018-12-31 GOVLOC 205
;
run;
