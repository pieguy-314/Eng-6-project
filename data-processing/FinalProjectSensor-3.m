classdef FinalProjectSensor < handle
    properties (Access = private)
        mobiledevconnection
        TiltL = false
        TiltR = false
        TiltF = false
        Shake = false
        timerObj

    end
    properties
       gesture
    end

    methods
        function obj = FinalProjectSensor()
            obj.mobiledevconnection = mobiledev;
            obj.mobiledevconnection.AccelerationSensorEnabled = 1;
            obj.mobiledevconnection.Logging = 1;
            obj.timerObj = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.5, ...
                'TimerFcn', @(~,~) obj.onTimer())
            start(obj.timerObj)
        end
        function isTiltR(obj)
            if isempty(obj.mobiledevconnection.Acceleration)
                return
            end
            accel = obj.mobiledevconnection.Acceleration;
            ax = accel(1);
            
            tiltThreshold = 7;
            resetThreshold = 2;
       
            if abs(ax) < resetThreshold 
                obj.TiltL = false;
                obj.TiltR = false;
                return;
            end
            if ax > tiltThreshold
                obj.TiltR = false;
                obj.TiltL = true;
            elseif ax < -tiltThreshold
                obj.TiltL = false;
                obj.TiltR = true;
            end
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
        function getGesture(obj)
            if obj.TiltL
                obj.gesture = "tilt_left"
            elseif obj.TiltR
                obj.gesture = "tilt_right"
            elseif obj.TiltF
                obj.gesture = "flick"
            elseif obj.Shake
                obj.gesture = "shake"
            else
                obj.gesture = "none"

            end
        end

        
                

        
        function onTimer(obj)
       obj.isTiltR();
       obj.isTiltF();
       obj.isShake();
       if obj.Shake
           disp("Shake = true")
           obj.TiltF = false;
           obj.TiltR = false;
           obj.TiltL = false;
       end
       getGesture(obj)
       disp(obj.gesture)
       
        end
        function delete(obj)
            if ~isempty(obj.timerObj) && isvalid(obj.timerObj)
                stop(obj.timerObj)
                delete(obj.timerObj)
                obj.timerObj = [];
            end

            if ~isempty(obj.mobiledevconnection)
                obj.mobiledevconnection.Logging = 0;
                delete(obj.mobiledevconnection)
                obj.mobiledevconnection = [];
            end
        end

end
end

