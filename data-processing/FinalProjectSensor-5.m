
classdef FinalProjectSensor < handle
    properties (Access = private)
        mobiledevconnection
        TiltL = false
        TiltR = false
        TiltF = false
        Shake = false

    end
    properties
        stop = false

    end
    methods
        function obj = FinalProjectSensor()
            obj.mobiledevconnection = mobiledev;
            obj.mobiledevconnection.AccelerationSensorEnabled = 1;
            obj.mobiledevconnection.Logging = 1;
            obj.onTimer()
          
        end
        function isTiltR(obj)
            if isempty(obj.mobiledevconnection.Acceleration)
                return
            end
            accel = obj.mobiledevconnection.Acceleration;
            ax = accel(1);

            obj.TiltL = ax > 7;
            obj.TiltR = ax < -7;
        end

        function isTiltF(obj)
            if isempty(obj.mobiledevconnection.Acceleration)
                return
            end
            accel = obj.mobiledevconnection.Acceleration;

            obj.TiltF = abs(accel(3)) > 7;
        end
        function isShake(obj)
            if isempty(obj.mobiledevconnection.Acceleration)
                return
            end
            accel = obj.mobiledevconnection.Acceleration;
            R = sqrt((accel(1)).^2 + (accel(2)).^2 + (accel(3)).^2);
            obj.Shake = R>13;
        end






        function onTimer(obj)
            while ~obj.stop
            obj.isTiltR();
            obj.isTiltF();
            obj.isShake();
            if obj.Shake
                disp("Shake = true")
                obj.TiltF = false;
                obj.TiltR = false;
                obj.TiltL = false;
            end
            if obj.TiltR
                disp("TiltR = true")
            end
            if obj.TiltL
                disp("TiltL = true")
            end
            if obj.TiltF
                disp("TiltF = true")
            end
            pause(0.5)
            end



        end
    end
end
