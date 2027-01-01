#!/usr/bin/env fish
set script_dir (dirname (status --current-filename))
set installer "$script_dir/rusty-install.sh"
if not test -f "$installer"
  echo "rusty-install.sh must be beside this Fish entry point." >&2
  exit 1
end
command sh "$installer" $argv
