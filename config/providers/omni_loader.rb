# frozen_string_literal: true

Hanami.app.register_provider :omni_loader do
  prepare { require "omni_loader" }

  start { register :omni_loader, OmniLoader.new.register(:json) }
end
