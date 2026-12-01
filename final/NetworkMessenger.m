classdef NetworkMessenger < handle
    % Keeps thingspeak seperate from GUI and sensors
    
    properties
        ChannelID double
        WriteKey string
        ReadKey string
        PlayerID double                  % Player 1,2
        MinWriteInterval double = 16   % 16 seconds for 15 second free time buffer
        LastReadTime datetime = NaT      % Tracks newest ThingSpeak timestamp
        LastWriteTime datetime = NaT     % tracks last write for rate limit
    end
    
    methods
        function obj = NetworkMessenger(channelID, writeKey, readKey, playerID)
            % no gui or sensor dependencies for constructor
            obj.ChannelID =  channelID;
            obj.WriteKey  = strtrim(string(writeKey));
            obj.ReadKey   = strtrim(string(readKey));
            obj.PlayerID  = playerID;
            
            % prevents old games from replaying
            obj.syncToLatest();
        end
        
        function syncToLatest(obj)
            % Records the timestamp of the most recent entry currently on ThingSpeak
            try
                T = thingSpeakRead(obj.ChannelID, ...
                    'ReadKey', obj.ReadKey, ...
                    'NumPoints', 1, ...
                    'OutputFormat', 'timetable');
                if ~isempty(T)
                    obj.LastReadTime = T.Timestamps(end);
                end
            catch ME
                warning("NetworkMessenger:SyncFailed", ...
                    "Could not sync initial channel timestamp: %s", ME.message);
            end
        end
        
        function ready = canSend(obj)
            % Non blocking check so the GUI can show a cooldown status
            if isnat(obj.LastWriteTime)
                ready = true;
            else
                ready = seconds(datetime('now') - obj.LastWriteTime) >= obj.MinWriteInterval;
            end
        end
        
        function [success, statusMsg] = sendMove(obj, moveData)
            % snes numeric row vector to ThingSpeak
            % Field 1 = PlayerID, Fields 2..8 = moveData.
            success = false;
            statusMsg = "";
            
            if ~obj.canSend()
                waitLeft = obj.MinWriteInterval - seconds(datetime('now') - obj.LastWriteTime);
                statusMsg = sprintf("Rate limit active. Wait %.1f s before sending.", waitLeft);
                return;
            end
            
            moveData = double(moveData(:)'); % Force 1xN numeric row vector
            if numel(moveData) > 7
                error("NetworkMessenger:TooManyFields", ...
                    "moveData can have at most 7 numeric elements (Field 1 is reserved for PlayerID).");
            end
            
            payload = [obj.PlayerID, moveData];
            fields  = 1:numel(payload);
            
            try
                thingSpeakWrite(obj.ChannelID, payload, ...
                    'Fields', fields, ...
                    'WriteKey', obj.WriteKey);
                obj.LastWriteTime = datetime('now');
                success = true;
                statusMsg = "Move sent.";
            catch ME
                statusMsg = "ThingSpeak write error: " + string(ME.message);
                warning("NetworkMessenger:WriteFailed", "%s", statusMsg);
            end
        end
        
        function remoteMoves = checkForRemoteMoves(obj)
            % goes thru ThingSpeak for entries newer than LastReadTime from OTHER players.
            % Returns struct array with fields: .senderID, .data (1x7 double), .timestamp
            remoteMoves = struct('senderID', {}, 'data', {}, 'timestamp', {});
            
            try
                T = thingSpeakRead(obj.ChannelID, ...
                    'ReadKey', obj.ReadKey, ...
                    'NumPoints', 10, ...
                    'OutputFormat', 'timetable');
            catch ME
                warning("NetworkMessenger:ReadFailed", ...
                    "ThingSpeak read error: %s", ME.message);
                return;
            end
            
            if isempty(T)
                return;
            end
            
            vals  = T.Variables;
            times = T.Timestamps;
            
            for i = 1:height(T)
                entryTime = times(i);
                
                % Skip entries we already processed
                if ~isnat(obj.LastReadTime) && entryTime <= obj.LastReadTime
                    continue;
                end
                
                % Advance watermark to this entry's timestamp
                obj.LastReadTime = entryTime;
                obj.LastWriteTime = datetime('now');
                
                senderID = vals(i, 1);
                if isnan(senderID) || senderID == obj.PlayerID
                    continue; % Ignore blank ezntries or our own echoes
                end
                
                idx = numel(remoteMoves) + 1;
                remoteMoves(idx).senderID  = senderID;
                remoteMoves(idx).data      = vals(i, 2:end);
                remoteMoves(idx).timestamp = entryTime;
            end
        end
    end
end