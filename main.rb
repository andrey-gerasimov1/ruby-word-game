# main.rb

DICTIONARY = %w[able belt bolt cast cash knot note near over salt wind].freeze
MAX_TURNS = 5

def pick_word
  DICTIONARY.sample
end

def valid_guess?(guess)
  DICTIONARY.include?(guess)
end

def hint(target, guess)
  guess.chars.each_with_index.map do |char, i|
    if char == target[i]
      "1"
    elsif target.include?(char)
      "0"
    else
      "-"
    end
  end.join
end

def play
  target = pick_word
  turns_left = MAX_TURNS

  puts "Welcome to Word Guess! You have #{MAX_TURNS} turns to guess the word."
  puts "The word is 4 letters long. Hints: 1=right spot, 0=wrong spot, -=not in word."
  print "\nPlease enter your first guess: "

  loop do
    guess = $stdin.gets.chomp.downcase

    if guess.empty? || !valid_guess?(guess)
      puts "Not a valid dictionary word, try again (turns remaining: #{turns_left}):"
      next
    end

    if guess == target
      puts "You got it! Amazing!"
      return
    end

    turns_left -= 1
    puts "Hint: #{hint(target, guess)}"

    if turns_left.zero?
      puts "You're out of turns, game over! The word was \"#{target}\"."
      return
    end

    print "Wrong guess! #{turns_left} turn#{"s" if turns_left != 1} remaining. Try again: "
  end
end

play if __FILE__ == $PROGRAM_NAME