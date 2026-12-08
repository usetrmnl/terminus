# frozen_string_literal: true

module Terminus
  module Views
    module Screens
      module Interrupts
        module Refresh
          # The show view.
          class Show < Interrupts::Show
            expose :label,
                   default: Hanami.app[:i18n].translate("views.screens.interrupts.refresh.label")

            expose :message,
                   default: Hanami.app[:i18n].translate("views.screens.interrupts.refresh.message")
          end
        end
      end
    end
  end
end
