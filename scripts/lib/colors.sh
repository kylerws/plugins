# Reset
NORMAL=$'\033[0m'
NORM=$NORMAL

# Text attributes
BOLD=$'\033[1m'
DIM=$'\033[2m'
UNDERLINE=$'\033[4m'
HIDDEN=$'\033[8m'

# Standard colors
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
PURPLE=$'\033[0;35m'
CYAN=$'\033[0;36m'
LIGHTGRAY=$'\033[0;37m'

# Bright/bold colors
LRED=$'\033[1;31m'
LGREEN=$'\033[1;32m'
LYELLOW=$'\033[1;33m'
LBLUE=$'\033[1;34m'
LPURPLE=$'\033[1;35m'
LCYAN=$'\033[1;36m'
WHITE=$'\033[1;37m'

# Plain output when not writing to a terminal, or when NO_COLOR is set
if [ -n "${NO_COLOR:-}" ] || [ ! -t 1 ] || [ ! -t 2 ]; then
    NORMAL= NORM=
    BOLD= DIM= UNDERLINE= HIDDEN=
    RED= GREEN= YELLOW= BLUE= PURPLE= CYAN= LIGHTGRAY=
    LRED= LGREEN= LYELLOW= LBLUE= LPURPLE= LCYAN= WHITE=
fi
