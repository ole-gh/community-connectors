#!/usr/bin/bash
S=0
HD=""
HD=`ls /dev/sd[a-z]* 2>/dev/null| grep -v [0-9]`
HD=$HD" "`ls /dev/nvme[0-9]*n[0-9]* 2>/dev/null|grep -v p`

#for size in `for i in "$HD"; do fdisk -l $i 2>/dev/null|grep "Disk "; done| cut -d"," -f2` 
for size in `for i in "$HD"; do fdisk -l $i 2>/dev/null; done |grep sectors$| cut -d"," -f2|sed 's:[a-z,A-Z]::g'` 
do
	S=$(($size+$S))
done
echo $S

