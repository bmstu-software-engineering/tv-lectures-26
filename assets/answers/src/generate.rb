# frozen_string_literal: true
require 'yaml'

src = 'assets/lectures/src'
sections = {}
Dir.glob("#{src}/lecture_*/lecture_*.tex").sort.each do |path|
  lecture = File.basename(path, '.tex').delete_prefix('lecture_').to_i
  active = nil
  File.foreach(path).with_index(1) do |line, index|
    case line
    when /^% BEGIN: ([\w-]+)$/
      name = $1
      abort "#{path}:#{index}: nested or duplicate section #{name}" if active || sections.key?(name)
      active = name
      sections[name] = [lecture, +""]
    when /^% END: ([\w-]+)$/
      abort "#{path}:#{index}: unexpected end #{$1}" unless active == $1
      abort "#{path}:#{index}: empty section #{active}" if sections[active].last.strip.empty?
      active = nil
    else
      sections[active].last << line if active
    end
  end
  abort "#{path}: unclosed section #{active}" if active
end

config = YAML.safe_load(File.read(ARGV.fetch(0)))
cover = config.fetch('cover')
questions = config.fetch('questions')
preamble = File.read("#{src}/tv-lectures.tex").partition('\begin{document}').first
puts preamble
puts "\\newcommand{\\answerGroup}{#{config.fetch('group')}}"
puts "\\newcommand{\\answerSubject}{#{config.fetch('subject')}}"
%w[discipline assessment title module audience year].each do |key|
  puts "\\newcommand{\\cover#{key.capitalize}}{#{cover.fetch(key)}}"
end
puts File.read("#{__dir__}/answers.tex")
questions.each_with_index do |question, index|
  number = question.fetch('number')
  abort "Expected question #{index+1}" unless number == index+1
  parts = question.fetch('sections').map { |id| sections.fetch(id) }
  lectures = parts.map(&:first).uniq
  sources = lectures.empty? ? '' : "#{lectures.size == 1 ? 'Лекция' : 'Лекции'} № #{lectures.join(', ')}"
  puts '\begin{minipage}{\linewidth}' if parts.empty?
  puts "\\question{#{number}}{#{question.fetch('title')}}{#{sources}}"
  parts.each do |lecture, content|
    folder = format('lecture_%02d', lecture)
    puts "\\graphicspath{{../#{src}/#{folder}/imgs/}}", content, '\par\filbreak'
  end
  if parts.empty? || question.key?('missing')
    puts "\\pending{#{question['missing']}}"
  end
  puts(parts.empty? ? '\end{minipage}\par\bigskip' : '\clearpage')
end
puts '\end{document}'
