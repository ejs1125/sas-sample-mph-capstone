/* Small simulated person-year table with the variable names used in ADRD_Code.sas.
   Part 1 repeats the crude-rate steps as written; part 2 uses dem_death in the rate. */
data alzdemd_analysis;
  call streaminit(2020);
  do id = 1 to 60;
    year = 2018 + mod(id, 3);
    age_group_coll = 1 + mod(id, 5);
    personyears = 0.5 + mod(id, 5) / 10;
    dem_death = (mod(id, 7) = 0);
    output;
  end;
run;

proc sql;
  create table annual_crude_agegroup as
    select year, age_group_coll, sum(dem_death) as dem_death, sum(personyears) as personyears
    from alzdemd_analysis
    group by year, age_group_coll;
quit;

data as_written;
  set annual_crude_agegroup;
  cruderate = (alzdem_death/personyears)*100000;
run;

data with_dem_death;
  set annual_crude_agegroup;
  cruderate = (dem_death/personyears)*100000;
run;

proc means data=as_written n nmiss mean maxdec=1;
  var cruderate;
  title "As written: alzdem_death/personyears";
run;

proc means data=with_dem_death n nmiss mean maxdec=1;
  var cruderate;
  title "With dem_death/personyears";
run;
