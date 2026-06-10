#!/usr/bin/env ruby
require_relative "lib/planner"

class CLI
  DIVIDER = "\e[90m#{"─" * 50}\e[0m"

  def initialize
    @planner = Planner.new
  end

  def run
    print_banner
    loop do
      print_menu
      input = prompt("Choose").strip
      handle(input)
    end
  end

  private

  def handle(input)
    case input
    when "1" then add_task
    when "2" then list_tasks
    when "3" then update_task
    when "4" then delete_task
    when "5" then add_idea
    when "6" then list_ideas
    when "7" then upvote_idea
    when "8" then manage_members
    when "9" then show_dashboard
    when "0" then quit
    else          puts "\e[31mUnknown option.\e[0m"
    end
  end

  # ── Tasks ──────────────────────────────────────────────────────────────────

  def add_task
    puts DIVIDER
    title    = prompt("Task title")
    assignee = prompt("Assign to (leave blank for unassigned)")
    assignee = "unassigned" if assignee.empty?

    priority = prompt("Priority — low / medium / high (default: medium)")
    priority = "medium" unless Task::PRIORITIES.include?(priority)

    task = @planner.add_task(title: title, assignee: assignee, priority: priority)
    puts "\n\e[32m✓ Task ##{task.id} added!\e[0m"
  end

  def list_tasks
    puts DIVIDER
    filter = prompt("Filter by status/assignee/priority (leave blank for all)")
    filter = nil if filter.empty?
    tasks  = @planner.tasks(filter: filter)

    if tasks.empty?
      puts "\e[90mNo tasks found.\e[0m"
    else
      puts "\n\e[1mTasks\e[0m"
      tasks.each { |t| puts "  #{t}" }
    end
  end

  def update_task
    list_tasks
    id     = prompt("\nTask ID to update").to_i
    puts "New status: todo / in_progress / done"
    status = prompt("Status")
    unless Task::STATUSES.include?(status)
      puts "\e[31mInvalid status.\e[0m" and return
    end
    task = @planner.update_task_status(id, status)
    task ? puts("\e[32m✓ Task ##{id} updated to '#{status}'.\e[0m") : puts("\e[31mTask not found.\e[0m")
  end

  def delete_task
    list_tasks
    id   = prompt("\nTask ID to delete").to_i
    task = @planner.delete_task(id)
    task ? puts("\e[32m✓ Task ##{id} deleted.\e[0m") : puts("\e[31mTask not found.\e[0m")
  end

  # ── Ideas ──────────────────────────────────────────────────────────────────

  def add_idea
    puts DIVIDER
    title       = prompt("Idea title")
    description = prompt("Short description (optional)")
    author      = prompt("Your name")
    author      = "anonymous" if author.empty?

    idea = @planner.add_idea(title: title, description: description, author: author)
    puts "\n\e[32m✓ Idea ##{idea.id} added!\e[0m"
  end

  def list_ideas
    puts DIVIDER
    ideas = @planner.ideas
    if ideas.empty?
      puts "\e[90mNo ideas yet. Add one!\e[0m"
    else
      puts "\n\e[1mIdeas (sorted by votes)\e[0m"
      ideas.each { |i| puts "  #{i}\n" }
    end
  end

  def upvote_idea
    list_ideas
    id   = prompt("\nIdea ID to upvote").to_i
    idea = @planner.upvote_idea(id)
    idea ? puts("\e[32m✓ Upvoted! '#{idea.title}' now has #{idea.votes} vote(s).\e[0m") : puts("\e[31mIdea not found.\e[0m")
  end

  # ── Members ────────────────────────────────────────────────────────────────

  def manage_members
    puts DIVIDER
    members = @planner.members
    if members.empty?
      puts "\e[90mNo members yet.\e[0m"
    else
      puts "\n\e[1mCo-founders\e[0m"
      members.each_with_index { |m, i| puts "  #{i + 1}. #{m}" }
    end
    name = prompt("\nAdd a member (leave blank to skip)")
    unless name.empty?
      added = @planner.add_member(name)
      added ? puts("\e[32m✓ #{name} added!\e[0m") : puts("\e[33m#{name} is already a member.\e[0m")
    end
  end

  # ── Dashboard ──────────────────────────────────────────────────────────────

  def show_dashboard
    puts DIVIDER
    s = @planner.stats
    puts "\n\e[1m📊 Firm Dashboard\e[0m\n\n"
    puts "  Tasks total   : #{s[:total]}"
    puts "  \e[32mDone          : #{s[:done]}\e[0m"
    puts "  \e[33mIn progress   : #{s[:active]}\e[0m"
    puts "  \e[90mTodo          : #{s[:todo]}\e[0m"
    puts "  Ideas on table: #{s[:ideas]}"
    puts "  Co-founders   : #{s[:members]}"

    if s[:total] > 0
      pct = (s[:done].to_f / s[:total] * 100).round
      bar = ("█" * (pct / 5)) + ("░" * (20 - pct / 5))
      puts "\n  Progress  [#{bar}] #{pct}%"
    end
    puts
  end

  # ── Helpers ────────────────────────────────────────────────────────────────

  def print_banner
    puts "\n\e[1m\e[36m"
    puts "  ╔══════════════════════════════╗"
    puts "  ║       FIRM PLANNER  🚀       ║"
    puts "  ╚══════════════════════════════╝"
    puts "\e[0m"
  end

  def print_menu
    puts DIVIDER
    puts "\n\e[1mWhat do you want to do?\e[0m\n\n"
    puts "  \e[36mTasks\e[0m          \e[36mIdeas\e[0m"
    puts "  1. Add task    5. Add idea"
    puts "  2. List tasks  6. List ideas"
    puts "  3. Update task 7. Upvote idea"
    puts "  4. Delete task"
    puts
    puts "  8. Members   9. Dashboard   0. Quit\n\n"
  end

  def prompt(label)
    print "  \e[90m#{label}:\e[0m "
    gets.chomp
  end

  def quit
    puts "\n\e[36mGood luck building the firm! 🚀\e[0m\n\n"
    exit
  end
end

CLI.new.run
