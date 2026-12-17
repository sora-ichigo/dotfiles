ignore_file = File.join(__dir__, "packages.ignore")
ignored = File.exist?(ignore_file) ? File.readlines(ignore_file, chomp: true).map { |line| line.sub(/#.*/, "").strip }.reject(&:empty?) : []
%i[brew cask].each do |type|
  define_singleton_method(type) do |name, options = {}|
    super(name, options) unless ignored.include?(name) || ignored.include?(name.split("/").last)
  end
end

tap "nikitabobko/tap"

cask "1password"
cask "1password-cli"
cask "nikitabobko/tap/aerospace"
cask "android-studio"
cask "aqua-voice"
cask "claude"
cask "discord"
cask "figma"
cask "font-hack-nerd-font"
cask "karabiner-elements"
cask "macskk"
cask "meetingbar"
cask "obsidian"
cask "raindropio"
cask "raycast"
cask "rex-app"
cask "shottr"
cask "postgres-app"

unless File.exist?("/usr/local/jamf/bin/jamf")
  cask "google-chrome"
  cask "slack"
end

brew "aqua"
brew "gh"
brew "ghq"
brew "git"
brew "libyaml"
brew "xcodes"

