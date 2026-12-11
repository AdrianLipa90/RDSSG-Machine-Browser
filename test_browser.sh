#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
V2=$(realpath "$1"); B=./pnv-avx2-browser; G=RDSSG_MACHINE_FIELD_V0_1.pnv
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fixture(){ as -o "$T/f.o" "$1"; objcopy -O binary -j .data "$T/f.o" "$2"; }
run(){ "$B" --rdssg-field "$G" "$1"; }
check(){ awk -v actual="$1" -v expected="$2" 'BEGIN{gsub(/MODES=[0-9]+ PLUS=\(|\) MINUS=\(|\)/," ",actual);gsub(/,/," ",actual);n=split(actual,a," ");m=split(expected,e," ");if(n!=4||m!=4)exit 1;for(i=1;i<=4;i++){d=a[i]-e[i];if(d<0)d=-d;if(d>1e-12)exit 1}}'; }
pass=0; neg=0
for source in jupiter_moons sun_pbh; do
 S="$V2/reference/$source.rdssg"; n=$(jq -er '.derived_phase36_12x3|length' "$S"); jq -er '.derived_phase36_12x3[].triplet[]' "$S" > "$T/q"; [[ $(wc -l < "$T/q") -eq $((3*n)) ]]
 for query in '.1 .2 .3 2' '.13 -.32 .59 2.7' '0 0 0 0' '.7 .1 .3 0' '0 0 0 2' '.1 .2 .3 -2' '1 -1 .5 10' '-.2 .8 .4 .75'; do
  read -r x y z t <<< "$query"
  { echo '.section .data'; echo ".quad $n"; echo ".double $x,$y,$z,$t"; sed 's/^/.double /' "$T/q"; for ((i=3*n;i<36;i++)); do echo '.double 0'; done; } > "$T/sample.S"
  fixture "$T/sample.S" "$T/sample.bin"; out=$(run "$T/sample.bin")
  ref=$(awk -v n="$n" -v x="$x" -v y="$y" -v z="$z" -v t="$t" '{q[NR-1]=$1}END{for(j=0;j<n;j++){a=q[3*j];b=q[3*j+1];c=q[3*j+2];s=1.8/(.15+sqrt(a*a+b*b+c*c));p=x*(s*a+.14)+y*(s*b+.26)+z*(s*c-.13)+q[j];w=.65+.35*cos(b);dt=t*(.28+.035*j);pr+=w*cos(p+dt);pi+=w*sin(p+dt);mr+=w*cos(p-dt);mi+=w*sin(p-dt)}printf "%.17g %.17g %.17g %.17g",pr/n,pi/n,mr/n,mi/n}' "$T/q")
  check "$out" "$ref"; pass=$((pass+1))
  if [[ $source == jupiter_moons && $query == '.1 .2 .3 2' ]]; then
   archived=$(jq -r '[.plus_i.re,.plus_i.im,.minus_i.re,.minus_i.im]|join(" ")' "$V2/examples/jupiter_hold_sample.json"); check "$out" "$archived"; echo "ARCHIVED_V2_MATCH $out"; cp "$T/sample.S" "$T/good.S"; cp "$T/sample.bin" "$T/good.bin"; pass=$((pass+1))
  fi
 done
done
# Earth/Moon contains zero modes. Do not create them.
[[ $(jq '.derived_phase36_12x3|length' "$V2/reference/earth_moon.rdssg") == 0 ]]
block(){ local st=0; "$@" > "$T/rejected" 2>&1 || st=$?; [[ $st == 23 ]]; grep -q '^BLOCKED:' "$T/rejected"; neg=$((neg+1)); }
for expr in 's/\.quad 6/.quad 0/' 's/\.quad 6/.quad 13/' 's/\.double .1,.2,.3,2/.double 1e101,.2,.3,2/' 's/\.double .1,.2,.3,2/.quad 0x7ff8000000000000,0,0,0/' '$s/\.double 0/.double 1/'; do
 sed "$expr" "$T/good.S" > "$T/bad.S"; fixture "$T/bad.S" "$T/bad.bin"; block "$B" --rdssg-field "$G" "$T/bad.bin"
done
head -c 327 "$T/good.bin" > "$T/short"; block "$B" --rdssg-field "$G" "$T/short"
cp "$T/good.bin" "$T/long"; printf '\0' >> "$T/long"; block "$B" --rdssg-field "$G" "$T/long"
cp "$G" "$T/tamper"; printf '\n' >> "$T/tamper"; block "$B" --rdssg-field "$T/tamper" "$T/good.bin"
sum=$(sha256sum "$T/good.bin"); a=$(run "$T/good.bin"); b=$(run "$T/good.bin"); [[ $a == "$b" && $sum == "$(sha256sum "$T/good.bin")" ]]; pass=$((pass+1))
printf 'FIELD_CHECKS=%d PASS NEGATIVE=%d PASS\n' "$pass" "$neg"
