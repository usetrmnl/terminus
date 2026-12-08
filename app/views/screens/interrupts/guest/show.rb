# frozen_string_literal: true

module Terminus
  module Views
    module Screens
      module Interrupts
        module Guest
          # The show view.
          class Show < Interrupts::Show
            expose :label,
                   default: Hanami.app[:i18n].translate("views.screens.interrupts.guest.label")
          end
        end
      end
    end
  end
end
