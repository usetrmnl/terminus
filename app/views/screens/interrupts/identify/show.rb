# frozen_string_literal: true

module Terminus
  module Views
    module Screens
      module Interrupts
        module Identify
          # The show view.
          class Show < Interrupts::Show
            expose :label,
                   default: Hanami.app[:i18n].translate("views.screens.interrupts.identify.label")

            expose :device
          end
        end
      end
    end
  end
end
