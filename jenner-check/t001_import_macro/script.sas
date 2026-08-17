/* Adapted from test_import_base_total.sas (%import macro).
   Original:
     %macro import(chemin);
       x "cd &chemin";
       %let script=&chemin.*.sas;
       filename pra "&script";
       %include pra;
     %mend;
     %import(&chemin)

   %import() builds a fileref from a macro-variable path and %includes
   whatever lands there - the classic "dynamically pull in a generated
   or extracted .sas file" macro pattern. Two adjustments for a
   sandboxed, self-contained run:
     - the "x" OS shell-out (cd) is dropped: Jenner's sandbox disables
       the X statement, and it was only positioning the working
       directory for the relative include that follows.
     - the "*.sas" wildcard is resolved to the one real filename it
       would have matched here (FILENAME does not glob), and the
       fileref assignment is split into its own macro call from the
       %include that consumes it - the file-prep step and the include
       step are two separate, chemin-driven calls instead of one, which
       is how you'd naturally phase "stage the file" vs "pull it in"
       once the source is more than a single inline block.
   The mechanism itself - macro-variable-built path -> fileref ->
   %include - is unchanged from the original. */

data _null_;
  file "./input/extrait_cleanweb.sas";
  put 'data work.cleanweb_extrait;';
  put '  length site $12 visites 8;';
  put '  input site $ visites;';
  put '  datalines;';
  put 'site_a 120';
  put 'site_b 87';
  put 'site_c 45';
  put 'site_d 203';
  put ';';
  put 'run;';
  put 'proc print data=work.cleanweb_extrait noobs;';
  put '  title "CleanWeb extraction sample, loaded via the import macro";';
  put 'run;';
run;

%macro import_prep(chemin);
  %global script;
  %let script=&chemin.extrait_cleanweb.sas;
  %put &script;
  filename pra "&script";
%mend;

%macro import_run;
  %include pra;
%mend;

%let chemin=./input/;
%import_prep(&chemin)
%import_run
