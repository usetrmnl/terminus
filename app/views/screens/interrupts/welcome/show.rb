# frozen_string_literal: true

module Terminus
  module Views
    module Screens
      module Interrupts
        module Welcome
          # The show view.
          class Show < Interrupts::Show
            expose :label,
                   default: Hanami.app[:i18n].translate("views.screens.interrupts.welcome.label")

            expose :device
          end
        end
      end
    end
  end
end
