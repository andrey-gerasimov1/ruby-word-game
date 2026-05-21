# spec/main_spec.rb

require "stringio"
require_relative "main"

RSpec.describe "Word Guess" do
  describe "#valid_guess?" do
    it "returns true for a word in the dictionary" do
      expect(valid_guess?("cast")).to be true
    end

    it "returns false for a word not in the dictionary" do
      expect(valid_guess?("bye")).to be false
    end

    it "returns false for an empty string" do
      expect(valid_guess?("")).to be false
    end

    it "is case-sensitive (game normalises input to downcase before calling)" do
      expect(valid_guess?("CAST")).to be false
    end
  end

  describe "#pick_word" do
    it "returns a word from the dictionary" do
      expect(DICTIONARY).to include(pick_word)
    end

    it "returns different words over multiple calls (probabilistic)" do
      results = Array.new(20) { pick_word }.uniq
      expect(results.length).to be > 1
    end
  end

  describe "#hint" do
    context "spec examples from the problem statement" do
      it "returns 111- for target=cast, guess=cash" do
        expect(hint("cast", "cash")).to eq("111-")
      end

      it "returns 01-1 for target=cast, guess=salt" do
        expect(hint("cast", "salt")).to eq("01-1")
      end
    end

    it "returns 1111 when guess equals target" do
      expect(hint("bolt", "bolt")).to eq("1111")
    end

    it "returns ---- when no characters are shared" do
      expect(hint("bolt", "near")).to eq("----")
    end

    it "marks a character in the wrong position as 0" do
      # 'a' in "cast" is at index 1; in "salt" it's at index 0 → wrong position
      expect(hint("cast", "able")).to eq("0---")
    end

    it "correctly scores a mixed guess — n right spot, e wrong spot" do
      # target=note, guess=near: n→1, e→0(e is in note at pos3), a→-, r→-
      expect(hint("note", "near")).to eq("10--")
    end

    it "handles a partially overlapping guess" do
      # target=able, guess=belt: b→0(b in able pos1), e→0(e in able pos3), l→1(l in able pos2), t→-
      expect(hint("able", "belt")).to eq("001-")
    end
  end

  describe "#play" do
    # Replace $stdin and capture $stdout around a play() call.
    def simulate(target, inputs)
      allow(self).to receive(:pick_word).and_return(target)

      fake_in = StringIO.new(inputs.join("\n") + "\n")
      captured = StringIO.new

      old_stdin  = $stdin
      old_stdout = $stdout

      $stdin  = fake_in
      $stdout = captured

      begin
        play
      ensure
        $stdin  = old_stdin
        $stdout = old_stdout
      end

      captured.string
    end

    it "congratulates the player on a correct guess" do
      output = simulate("cast", ["cast"])
      expect(output).to include("You got it! Amazing!")
    end

    it "ends the game after MAX_TURNS wrong guesses" do
      wrong_words = (DICTIONARY - ["cast"]).first(MAX_TURNS)
      output = simulate("cast", wrong_words)

      expect(output).to include("You're out of turns, game over!")
    end

    it "reveals the target word in the game-over message" do
      wrong_words = (DICTIONARY - ["cast"]).first(MAX_TURNS)
      output = simulate("cast", wrong_words)

      expect(output).to include('"cast"')
    end

    it "does not deduct a turn for a word not in the dictionary" do
      output = simulate("cast", ["xyz", "cast"])
      expect(output).to include("You got it! Amazing!")
    end

    it "does not deduct a turn for an empty guess" do
      output = simulate("cast", ["", "cast"])
      expect(output).to include("You got it! Amazing!")
    end

    it "shows remaining turns after a wrong guess" do
      wrong = (DICTIONARY - ["cast"]).first
      output = simulate("cast", [wrong, "cast"])

      expect(output).to match(/#{MAX_TURNS - 1} turn/)
    end

    it "displays a hint after each wrong guess" do
      wrong = (DICTIONARY - ["cast"]).first
      expected_hint = hint("cast", wrong)

      output = simulate("cast", [wrong, "cast"])

      expect(output).to include("Hint: #{expected_hint}")
    end

    it "accepts the correct word on the last turn" do
      wrong_words = (DICTIONARY - ["cast"]).first(MAX_TURNS - 1) + ["cast"]

      output = simulate("cast", wrong_words)

      expect(output).to include("You got it! Amazing!")
    end
  end
end