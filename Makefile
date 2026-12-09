SHELL := /bin/bash -l

.PHONY: clean
	
.clean:
	rm -f vis/* Report.html

vis/states.png vis/state_group.png vis/contam_region.png: data/zipcheckup-water-quality.csv code/States.R
	Rscript code/States.R

vis/lead.png vis/contam.png: data/zipcheckup-water-quality.csv code/Chems.R
	Rscript code/Chems.R
	
project/Report.html: Report.Rmd data/zipcheckup-water-quality.csv vis/states.png vis/contam_region.png vis/lead.png vis/contam.png 
	Rscript -e 'rmarkdown::render("$<")'   