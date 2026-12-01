# Save the badges rendered by Jekyll so future builds reserve them, even if
# another company is added first in the file or an old decision is removed.
require "json"
require "nokogiri"

registry_path = "_data/rejection_company_icons.json"
registry = JSON.parse(File.read(registry_path))
wall = Nokogiri::HTML(File.read("_site/rejections/index.html"))
symbols = wall.css("symbol[id^='rw-icon-']").map { |symbol| symbol["id"].delete_prefix("rw-icon-") }
owners = registry.invert
abort "Several companies have the same reserved icon" unless owners.size == registry.size
abort "Reserved icons missing from the sprite: #{(owners.keys - symbols).join(', ')}" unless (owners.keys - symbols).empty?

cards = wall.css("#rw-grid article[data-company]")
cards.each do |card|
  company = card["data-company"].strip.downcase
  reference = card.at_css(".rw-medal-glyph use")
  abort "No unused rejection icon for #{company}. Add symbols to _includes/rejection-icons.svg." unless reference
  icon = reference["href"].delete_prefix("#rw-icon-")
  abort "Unknown icon #{icon} for #{company}" unless symbols.include?(icon)
  abort "Existing badge changed for #{company}" if registry.key?(company) && registry[company] != icon
  abort "Icon #{icon} already belongs to #{owners[icon]}" if owners.key?(icon) && owners[icon] != company
  registry[company] = icon
  owners[icon] = company
end

File.write(registry_path, JSON.pretty_generate(registry.sort.to_h) + "\n")
