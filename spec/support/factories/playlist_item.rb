# frozen_string_literal: true

Factory.define :playlist_item, relation: :playlist_item do |factory|
  factory.association :playlist
  factory.association :screen
  factory.sequence(:position) { it }
  factory.repeat_type "none"

  factory.trait :with_playlist do |trait|
    trait.association :playlist
  end
end
