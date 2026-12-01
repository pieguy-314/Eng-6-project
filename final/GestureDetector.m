classdef GestureDetector < handle
    properties (Access = private)
        Sensor
        Resultant
    end
    properties
        TiltL = false
        TiltR = false
        TiltF = false
        Shake = false
        TimerG

    end
    methods
        function obj = GestureDetector()
            obj.Sensor = SensorDataAnalyzer();
            obj.TimerG = timer( ...
                "ExecutionMode","fixedSpacing", ...
                "Period",0.4, ...
                "TimerFcn",@(~,~)obj.FindGesture());
            start(obj.TimerG)
        end

        function FindGesture(obj)
            obj.TiltL = obj.Sensor.Ax > 5;
            obj.TiltR = obj.Sensor.Ax < -5;
            obj.TiltF = obj.Sensor.Az > 5;
            obj.Resultant = sqrt((obj.Sensor.Ax).^2 + (obj.Sensor.Ay).^2 + ...
                (obj.Sensor.Az).^2);
            obj.Shake = obj.Resultant > 15;
            if obj.Shake
                obj.TiltL = false;
                obj.TiltR = false;
                obj.TiltF = false;
            end
            obj.test()
        end
        function test(obj)
            if obj.TiltL
                disp("TiltL")
            end
            if obj.TiltR
                disp("TiltR")
            end
            if obj.TiltF
                disp("TiltF")
            end
            if obj.Shake
                disp("Shake")
            end
        end
        function delete(obj)
            if ~isempty(obj.TimerG) && isvalid(obj.TimerG)
                stop(obj.TimerG);
                delete(obj.TimerG);
                stop(obj.Sensor.Timer)
                delete(obj.Sensor.Timer)
            end
            end
    end
end




