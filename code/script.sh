# configuration
alias matlab=/usr/local/bin/matlab-2021b

# compile
gcc -Wall -O2 -o c_square c_square.c -lm

# 1. Option 1: pass data through files

matlab -batch "gennum" > intermediate.txt
cat intermediate.txt | ./c_square > results.txt
matlab -batch "analyze('results.txt')"

# 2. Option 2: piping and combining through &&

matlab -batch "gennum" | ./c_square > results.txt && matlab -batch "analyze('results.txt')"


