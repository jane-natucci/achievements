class EnqueueUserAchievementSyncsWorker
  include Sidekiq::Job

  sidekiq_options queue: :default

  # Runs once an hour. Each sync asks Steam about twenty times, so starting every user at once sent Steam thousands of
  # requests within a few minutes, and Steam blocked the server for it (December 2026). The syncs are spread evenly
  # over the hour instead, leaving the last few minutes free before the next round starts.
  SPREAD_OVER = 55.minutes

  def perform
    user_ids = User.order(:id).pluck(:id)
    gap = SPREAD_OVER / [ user_ids.size, 1 ].max

    user_ids.each_with_index do |user_id, index|
      SyncUserAchievementProgressWorker.perform_in(gap * index, user_id)
    end
  end
end
