CH_ID     =  3601500;           
WRITE_KEY = "YOUR WRITE KEY HERE";
READ_KEY  = "YOUR READ KEY HERE";   % Keep the quotes

% 2. Pretend to be Player 1 and Player 2 on the same channel
p1 = NetworkMessenger(CH_ID, WRITE_KEY, READ_KEY, 1);
p2 = NetworkMessenger(CH_ID, WRITE_KEY, READ_KEY, 2);

% 3. Player 1 sends a fake Yahtzee turn: [Die1..Die5, Category, Points]
[ok, msg] = p1.sendMove([6, 6, 6, 2, 2, 9, 25]);
fprintf("P1 send: %d (%s)\n", ok, msg);

pause(2); % Give ThingSpeak 2 seconds to save it

% 4. Player 1 checks (should be 0 because it ignores its own move)
p1Moves = p1.checkForRemoteMoves();
fprintf("P1 remote moves (expect 0): %d\n", numel(p1Moves));

% 5. Player 2 checks (should be 1 and print Player 1's dice/score)
p2Moves = p2.checkForRemoteMoves();
fprintf("P2 remote moves (expect 1): %d\n", numel(p2Moves));
if ~isempty(p2Moves)
    disp("P2 received:");
    disp(p2Moves(1).data);
end