class TestBroadcastJob < ApplicationJob
  queue_as :default

  def perform(message)
    ActionCable.server.broadcast("attack_channel", { message: message })
  end
end
