# EVA Amber prompt for oh-my-zsh.
# Colors are ANSI slots, painted by the "EVA Amber" Terminal.app profile:
# yellow = amber, red = alarm, green = nominal, blue = info, 8 = dim, 15 = cream.

ZSH_THEME_GIT_PROMPT_PREFIX="%F{blue}⎇ "
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{red}◆%f"
ZSH_THEME_GIT_PROMPT_CLEAN=" %F{green}◆%f"

PROMPT='
%F{yellow}┏━%K{yellow}%F{black}%B 作戦部 %b%k%F{yellow}━▶%f %F{15}%~%f $(git_prompt_info)
%F{yellow}┗━%(?.%F{yellow}%B▶%b.%K{red}%F{black}%B 警告 %? %b%k%F{red}▶)%f '

RPROMPT='%F{8}現在時刻%f %F{yellow}%B%D{%H:%M:%S}%b%f'
