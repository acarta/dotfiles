#
# want ~/.local/bin at the FRONT of PATH (i.e. effectively overriding all others)
# export PATH="${HOME}/bin:${PATH}"
export PATH="${HOME}/anaconda3/bin:${PATH}"
export PATH="${HOME}/.local/bin:${PATH}"
#export PATH="${PATH}:/Applications/ArmGNUToolchain/14.2.rel1/arm-none-eabi/bin"

#export PATH="/opt/homebrew/opt/llvm/bin:$PATH"


export EDITOR="nvim"

# use latest clang; cleaner than copying into ~/.local?
export CC="$(which clang)"
export CXX="$(which clang++)"

export JULIA_NUM_THREADS="12"
