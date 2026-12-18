# macOS text-system key bindings (~/Library/KeyBindings/DefaultKeyBinding.dict).
# Text fields swallow ctrl+o ("open line") and ctrl+i (tab) before the app's
# menu sees them. Turning them into no-ops lets Slack's Go > History > Back /
# Forward menu shortcuts (remapped to ctrl+o / ctrl+i in hosts/macbook-pro)
# fire even while the message composer has focus.
{...}: {
  targets.darwin.keybindings = {
    "^o" = "noop:";
    "^i" = "noop:";
  };
}
