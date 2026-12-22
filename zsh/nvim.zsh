# nvim.zsh — Neovim aliases and the todo list. Sourced from ~/.zshrc.

alias v='nvim'
alias vi='nvim'
alias vim='nvim'

# vf [query] — fuzzy-pick files (fd + fzf), open them in nvim
vf() {
  local -a files
  files=("${(@f)$(fd --type f --hidden --exclude .git | fzf --multi --query="$*")}")
  [[ -n ${files[1]} ]] && nvim "${files[@]}"
}

# vg <rg args> — open every ripgrep match in the nvim quickfix list
vg() {
  local hits
  hits=$(rg --vimgrep "$@") || return
  nvim -q <(print -r -- "$hits")
}


##### TODO LIST (~/todo.md, markdown checkboxes) #####

TODO_FILE="${TODO_FILE:-$HOME/todo.md}"

td() {
  local cmd=$1; (( $# )) && shift
  case $cmd in
    ('')         nvim "$TODO_FILE" ;;
    (add|a)
      (( $# )) || { echo "usage: td add <text>" >&2; return 1; }
      print -r -- "- [ ] $*" >> "$TODO_FILE" ;;
    (list|ls|l)
      [[ -f $TODO_FILE ]] || return 0
      # Open items: "- [ ] text" or a plain "- text"; "- [x]" is done
      awk '/^[[:space:]]*- / && !/^[[:space:]]*- \[[xX]\]/ {
        sub(/^[[:space:]]*- (\[ \] )?/, ""); printf "%3d  %s\n", ++n, $0
      }' "$TODO_FILE" ;;
    (*)
      cat >&2 <<'EOF'
usage: td              open ~/todo.md in nvim
       td add <text>   add an open item
       td list         list open items, numbered (also: ls, l)
EOF
      [[ $cmd == (help|-h|--help) ]] ;;
  esac
}

_td() { (( CURRENT == 2 )) && compadd add list ls help; }
(( $+functions[compdef] )) && compdef _td td
