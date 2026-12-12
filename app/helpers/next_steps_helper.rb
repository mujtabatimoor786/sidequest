module NextStepsHelper
  # key => [button on the banner, short label in the events list]
  NEXT_STEP_LABELS = {
    share_days:    ["Mark my days",      "Add your days"],
    choose_ideas:  ["Choose ideas",      "Choose ideas"],
    start_vote:    ["Go to ideas",       "Start the vote"],
    suggest:       ["Suggest an idea",   nil],
    vote:          ["Vote now",          "Vote now"],
    close_vote:    ["Go to the vote",    "Close the vote"],
    wait_for_plan: ["See the votes",     nil],
    plan:          ["See the plan",      nil]
  }.freeze

  def next_step_path(step)
    case step.key
    when :share_days                          then event_availability_path(step.event)
    when :choose_ideas, :start_vote, :suggest then event_ideas_path(step.event)
    when :vote, :close_vote, :wait_for_plan   then event_poll_path(step.event)
    when :plan                                then event_plan_path(step.event)
    end
  end

  def next_step_button(step) = NEXT_STEP_LABELS.fetch(step.key).first

  # In lists: what you have to do, or else how far the event is
  def next_step_chip(step)
    return status_chip(step.event) unless step.your_turn?

    content_tag(:span, NEXT_STEP_LABELS.fetch(step.key).last, class: "chip chip-turn")
  end
end
