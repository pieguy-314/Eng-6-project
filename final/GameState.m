%Holds the full state of the game: 
% whose turn it is, current hands or dice, 
% scores, history. Exposes methods like applyMove,
% isGameOver, legalMoves.
% Has no knowledge of sensors or networking.

classdef GameState < handle
    properties (Access = public)
        Dice (1,5) double = [1, 1, 1, 1, 1]  % this is to show that the dice are numbered 1-5 and are a number
        HeldMask (1,5) logical = false(1, 5) % This shows that the user can be on a dice 1-5.
        SelectedDie (1,1) double = 1 % whether the die you are on is selected
        Scores (1,2) double = [0, 0] % what your score is
        CurrentPlayer (1,1) double = 1 % Current player gets assigned 1. But in general, player 1 = 1 ; player 2 = 2; spectator = 0
        RollsLeft (1,1) double = 3 % This shows you start each turn with 3 rolls
        GameOver (1,1) logical = false % This is to define the end of the game
        Winner (1,1) double = 0  % This is to define the winner
    end


methods
    % This is how to roll the dice as long as your rolles left > 0
    function roll(obj)
        if obj.GameOver || obj.RollsLeft <= 0
        return;
    end
    % This rolls only unheld dice
    for i = 1:5
        if ~obj.HeldMask(i)
            obj.Dice(i) = randi(6);
        end
    end
        % This is for how many rolls you have left is current rolls - 1
    obj.RollsLeft = obj.RollsLeft - 1;
    end

    % This is to define all the Yahtzee combos and how many points are
    % earned, which combo, and who scored it.
function [turnPoints, comboName, scoringPlayer] = evaluateAndScoreTurn(obj)
    % This is all the Yahtzee combos
    counts = histcounts(diceVals, 1:7);
    u = unique(diceVals);

    % All the same = 50 points
    if any(counts == 5)
        turnPoints = 50;
        comboName = "YAHTZEE!";
        % If in sequence 1-5 dice
    elseif isequal(u, 1:5) || isequal(u, 2:6)
        turnPoints = 40;
        comboName = "Large Straight!";
        % If in sequence 1-4 dice
    elseif all(ismember(1:4, u)) || all(ismember(2:5, u)) || all(ismember(3:6, u))
        turnPoints = 30;
        comboName = "Small Straight!";
        % 3 of a kind + 2 of a kind
    elseif any(counts == 3) && any(counts == 2)
        turnPoints = 25;
        comboName = "Full House!";
        % 4 of a kind
    elseif any(counts == 4)
        turnPoints = sum(diceVals) + 10;
        comboName = "4 of a Kind!";
        % 3 of a kind
    elseif any(counts == 3)
        turnPoints = sum(diceVals) + 5;
        comboName = "3 of a Kind!";
        % sum all random dice values
    else
        turnPoints = sum(diceVals);
        comboName = "Chance";
    end
    % Adding up all the points
    scoringPlayer = obj.CurrentPlayer;
    obj.Scores(scoringPlayer) = obj.Scores(scoringPlayer) + turnPoints;
% First player to hit a 100 points causes game over to happen and the
% winner to be declared.
    if obj.Scores(scoringPlayer) >= 100
        obj.GameOver = true;
        obj.Winner = scoringPlayer;
    end
end

% This is for the turn/rolling function as the players turn's switch
function advanceTurn(obj)
    if obj.GameOver % If player 1 is finished with the game, then reset the dice, they only have 1 dice selected, they now have 3 rolls.
        return;
    end
    obj.resetHolds();
    obj.SelectedDie = 1;
    obj.RollsLeft = 3;
    obj.CurrentPlayer = 3 - obj.CurrentPlayer;
end

% This is for how the player can move right and left for selecting a die.
function moveCursor(obj, direction)
    obj.SelectedDie = mod(obj.SelectedDie - 1 + direction, 5) + 1;
end

% This is used to see whether the player is flicking the die to keep the
% value or let it go.
function [didToggle, isNowHeld] = toggleHold(obj)
   % This is telling the code to not let any dice be held until you roll.
       if obj.RollsLeft == 3 || obj.GameOver
        didToggle = false;
        isNowHeld = false;
        return;
    end
% This goes back to declaring which dice are held and wont role again and
% which arent and are free to change.
    idx = obj.SelectedDie;
    obj.HeldMask(idx) = ~obj.HeldMask(idx);
% This tells the computer whether it is held or not
    didToggle = true;
    isNowHeld = obj.HeldMask(idx);
end

% This resets all the holds for the next player, allowing the next player
% to start with new dice numbers.
function resetHolds(obj)
    obj.HeldMask = false(1, 5);
end

function applyRemoteMove(obj, senderID, diceVals, totalScore, localRole)
    obj.Dice = diceVals;
    obj.Scores(senderID) = totalScore;

    if obj.Scores(senderID) >= 100
        obj.GameOver = true;
        obj.Winner = senderID;
        return;
    end

    obj.resetHolds();
    obj.SelectedDie = 1;
    obj.RollsLeft = 3;

% This is for a spectator
    if localRole == 0
        obj.CurrentPlayer = 3 - senderID;
    else % This is for player 1,2
        obj.CurrentPlayer = localRole;
    end
end
end
end
