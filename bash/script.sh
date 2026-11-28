#!/usr/bin/env bash
name=$1
if [ -n $name ]; then
echo $name
fi
case $name in
a) echo a ;;
esac
