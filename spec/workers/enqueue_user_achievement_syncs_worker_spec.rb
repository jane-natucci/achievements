require "rails_helper"

RSpec.describe EnqueueUserAchievementSyncsWorker do
  it "spreads the users' syncs evenly over the hour instead of starting them all at once" do
    users = create_list(:user, 4)
    allow(SyncUserAchievementProgressWorker).to receive(:perform_in)

    described_class.new.perform

    users.sort_by(&:id).each_with_index do |user, index|
      expect(SyncUserAchievementProgressWorker).to have_received(:perform_in).with(index * 825.seconds, user.id)
    end
  end

  it "ends the round before the next hour's round begins" do
    create_list(:user, 133)
    delays = []
    allow(SyncUserAchievementProgressWorker).to receive(:perform_in) { |delay, _| delays << delay }

    described_class.new.perform

    expect(delays.size).to eq(133)
    expect(delays.max).to be < 55.minutes
  end

  it "does nothing when there are no users" do
    allow(SyncUserAchievementProgressWorker).to receive(:perform_in)

    described_class.new.perform

    expect(SyncUserAchievementProgressWorker).not_to have_received(:perform_in)
  end
end
