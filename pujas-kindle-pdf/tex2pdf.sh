#!/bin/bash
# Build one PDF for each puja in ../pujas. A PDF is skipped when nothing it was made from is newer.
# The list of files it was made from (kathas, purvanga, styles, ...) is the .fls file latexmk leaves.
needs_build() {   # $1 = puja source, $2 = PDF name without .pdf
[[ -s $2.pdf && -f $2.fls && -f $2.log ]] || return 0
grep -aq '^!' $2.log && return 0          # the last build had errors
for f in $1 puja-kindle-template.tex puja-footer-template.tex shloka.sty
do
[[ $f -nt $2.pdf ]] && return 0
done
while read -r f
do
[[ ! -e $f || $f -nt $2.pdf ]] && return 0
done < <(sed -n 's/^INPUT //p' $2.fls | grep -v '^/' | grep -vF "$2." | sort -u)
return 1
}

find ../pujas -name "*.tex" | grep -v old | grep -v MahaNyasah | grep -v rudra-prashnah | grep -v ekadashi.tex | while read fpath
do
fname=`basename $fpath`
echo "---------------------------------------------------------------"
echo "File path         : $fpath"
jobname=${fname/.tex/}-vidhanam
echo "PDF target        : $jobname.pdf"
if needs_build $fpath $jobname
then
echo Rebuilding $jobname.pdf... >&2
echo Rebuilding $jobname.pdf...
cat puja-kindle-template.tex $fpath > $jobname.tex
cat puja-footer-template.tex >> $jobname.tex
latexmk -xelatex -interaction=nonstopmode $jobname.tex -f < /dev/null
else
echo PDF up-to-date.
fi
done > tex2pdf.log
