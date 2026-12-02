# typed: false

require "test_helper"
require "rake"

class PlanRakeTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("plan:calendario_real")
    PlanWeek.delete_all
    PlanSeeder.call
  end

  def run_task
    task = Rake::Task["plan:calendario_real"]
    task.reenable
    capture_io { task.invoke }
  end

  test "ajusta el calendario real y es idempotente" do
    2.times { run_task }

    starts = PlanWeek.ordered.pluck(:code, :starts_on).to_h
    assert_equal Date.new(2026, 11, 15), starts["S1"]
    assert_equal Date.new(2026, 11, 30), starts["S2"]
    assert_equal Date.new(2026, 12, 7), starts["S3"]
    assert_equal Date.new(2027, 1, 11), starts["S8"]
    assert_equal Date.new(2026, 11, 29), PlanWeek.find_by!(code: "S1").ends_on
    assert_equal "S2", PlanWeek.current(Date.new(2026, 12, 1)).code
  end
end
