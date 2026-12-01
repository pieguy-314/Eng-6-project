classdef FinalProjectSensor < handle
    properties (Access = private)
        mobiledevconnection
        TiltL = false
        TiltR = false
        TiltF = false
        Shake = false
        timerObj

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
       if obj.TiltR
           disp("TiltR = true")
       end
       if obj.TiltL
           disp("TiltL = true")
       end
       if obj.TiltF
           disp("TiltF = true")
       end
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
