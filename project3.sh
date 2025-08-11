#!/bin/bash

# BUG BOUNTY AUTOMATION
# PROJECT DOCUMENTAION
# SUBDOMAINS ENUMERATION   
# SORTING AND FILTERING
# RESOLVING DOMAINS / TARGETS
# DIRECTORY FUZZING

# TOOLS USED --> SUBLIST3R, SUBJACK, DIRBUSTER, ASSETFINDER, HTTPROBE, 
target=$1

REDCOLOR="\e[31m"
GREENCOLOR="\e[32m"

if [ ! -d  $target ]
then 
    mkdir target
fi

cd target

echo -e "$REDCOLOR [+] finding subdomains with sublist3r"
python3 /home/ketan/subwalker/tools/Sublist3r/sublist3r.py -d $target -t 25 -o subdomains.txt

echo -e "$REDCOLOR [+] finding subdomains with assetfinder"
/home/ketan/subwalker/tools/assetfinder/assetfinder -subs-only $target >> subdomains.txt
 
 echo -e "$REDCOLOR [+] sorting the subdomains"
cat subdomains.txt | sort | uniq >> subdomains

echo -e "$REDCOLOR [+] finding live subdomains with httprobe"
cat subdomains | httprobe > alive.txt

echo -e "$REDCOLOR [+] finding js files"
cat alive.txt | subjs > jsfiles

echo -e "$REDCOLOR [+] finding subdomains takeovers"
subjack -w subdomains -c /home/ketan/subjack/subjack/fingerprints.json -t 25 -ssl -o takeovers.txt

echo -e "$REDCOLOR [+] fuzzing directories"
while read -r line
do
    python3 /usr/lib/python3/dist-packages/dirsearch/dirsearch.py -u $line -w /usr/share/dirbuster/wordlists/directory-list-2.3-medium.txt -o directory_fuzzing.txt
done < alive.txt

echo -e "$GREENCOLOR[+] DONE!!"