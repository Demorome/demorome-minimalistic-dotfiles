function fish_mode_prompt --description 'Displays the current mode'
    # To reuse the mode indicator use this function instead
    # fish_default_mode_prompt

    # Show the Vi-style mode in prompt.
  switch $fish_bind_mode
    case default
      set_color --bold red
      echo '[N]'
    case insert
      set_color --bold green
      echo '[I]'
    case replace_one
      set_color --bold green
      echo '[R]'
    case replace
      set_color --bold bryellow
      echo '[R]'
    case visual
      set_color --bold brmagenta
      echo '[V]'
    case operator f F t T
      set_color --bold cyan
      echo '[N]'
    case goto
      set_color --bold yellow
      echo '[GOTO]'
  #case mark
      # set_color --bold yellow
      # echo '[MARK]'
    case '*'
      set_color --bold red
      echo '[?]'
  end

  set_color --reset
  echo ' '
end
