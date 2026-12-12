# Demo data for "Trending plans": opens the bowling night and adds two more open plans.
# Part of db:seed. It only adds, so it can also run alone on a database that has the demo users:
#   bin/rails runner db/seeds/open_plans.rb
usuals = Group.find_by(name: "The Usuals")
crew = Group.find_by(name: "Climbing Crew")
abort "Run bin/rails db:seed first." unless usuals && crew

usuals.events.confirmed.find_by(name: "Friday night out")&.update!(open_to_all: true)

[
  { group: crew, name: "Sunday outside", when: Date.current.next_occurring(:sunday), hour: 15, going: 4, votes: [3, 1],
    ideas: [["Sunset hike", "An easy trail with a view over the ocean.", 0, 180, "Sintra"],
            ["Beach volleyball", "Bring a towel and a jumper.", 5, 120, "Carcavelos"]] },
  { group: usuals, name: "Midweek music", when: Date.current.next_occurring(:wednesday) + 7, hour: 20, going: 5, votes: [3, 2],
    ideas: [["Live jazz night", "Small club, two sets, good snacks.", 15, 150, "Bairro Alto"],
            ["Karaoke", "Private room for the brave.", 18, 120, "Intendente"]] }
].each do |plan|
  next if plan[:group].events.exists?(name: plan[:name])

  Event.transaction do
    event = plan[:group].events.create!(name: plan[:name])
    people = event.participants.order(:id).to_a
    people.first(plan[:going]).each(&:going!)
    ideas = plan[:ideas].map do |name, description, price, minutes, location|
      event.activities.create!(name: name, description: description, price_per_person: price,
                               duration_minutes: minutes, location: location)
    end
    poll = Poll.create!(event: event, closes_at: 1.hour.ago)
    options = ideas.map { |idea| poll.poll_options.create!(activity: idea) }
    voters = people.dup
    plan[:votes].each_with_index do |count, index|
      voters.shift(count).each { |person| poll.poll_votes.create!(participant: person, poll_option: options[index]) }
    end
    event.update!(activity: ideas.first, status: :confirmed, location: ideas.first.location, open_to_all: true,
                  starts_at: plan[:when].in_time_zone.change(hour: plan[:hour]))
  end
end
