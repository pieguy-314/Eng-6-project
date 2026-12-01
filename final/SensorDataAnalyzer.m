classdef SensorDataAnalyzer < handle
    properties (Access = private)
        mobiledevconnection
        rawdataArray
        rawdataTime
        
       
    end
    properties
        Ax
        Ay
        Az
        Timer

    end
    methods
        function obj = SensorDataAnalyzer()
            obj.mobiledevconnection = mobiledev;
            obj.mobiledevconnection.Logging = 1;
           h = msgbox("Connected");
            uiwait(h)
            obj.Timer = timer( ...
                "ExecutionMode","fixedSpacing", ...
                "Period",0.1, ...
                "TimerFcn",@(~,~)obj.SortData());
            start(obj.Timer)
            
           
        end
        function SortData(obj)
            [obj.rawdataArray,obj.rawdataTime] = accellog(obj.mobiledevconnection);
            obj.Ax = obj.rawdataArray(end, 1);
            obj.Ay = obj.rawdataArray(end, 2);
            obj.Az = obj.rawdataArray(end, 3);
        end
        
    
        
    end
end
