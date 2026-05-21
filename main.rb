DICTIONARY = %w[able belt bolt cast cash knot note near over salt wind].freeze
MAX_TURNS   = 5
WORD_LENGTH = DICTIONARY.first.length

HINT_CORRECT = "1"
HINT_PRESENT = "0"
HINT_ABSENT  = "-"

def pick_word
  DICTIONARY.sample
end

def valid_guess?(guess)
  DICTIONARY.include?(guess)
end

def hint(target, guess)
  guess.chars.each_with_index.map do |char, i|
    case
    when char == target[i]     then HINT_CORRECT
    when target.include?(char) then HINT_PRESENT
    else                            HINT_ABSENT
    end
  end.join
end

def read_guess(turns_left)
  loop do
    guess = gets.chomp.downcase
    return guess if valid_guess?(guess)
    puts "Not a valid dictionary word, try again (turns remaining: #{turns_left}):"
  end
end

def play
  target     = pick_word
  turns_left = MAX_TURNS

  puts "Welcome to Word Guess! You have #{MAX_TURNS} turns to guess the #{WORD_LENGTH}-letter word."
  puts "Hints: #{HINT_CORRECT}=right spot, #{HINT_PRESENT}=wrong spot, #{HINT_ABSENT}=not in word."
  print "\nEnter your first guess: "

  loop do
    guess = read_guess(turns_left)

    if guess == target
      puts "You got it! Amazing!"
      return
    end

    turns_left -= 1
    puts "Hint: #{hint(target, guess)}"

    if turns_left.zero?
      puts "You're out of turns! The word was \"#{target}\"."
      return
    end

    print "Wrong guess! #{turns_left} turn#{"s" if turns_left != 1} remaining. Try again: "
  end
end

play if __FILE__ == $PROGRAM_NAME
