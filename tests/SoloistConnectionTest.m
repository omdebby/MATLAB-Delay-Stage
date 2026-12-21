
classdef SoloistConnectionTest < handle

    properties
        IPAddress
        Port
        Timeout = 5
        Terminator = "LF"
    end

    properties (Access = private)
        Client = []
    end

    methods

        % Constructor
        function obj = SoloistConnectionTest(ip, port)
            obj.IPAddress = ip;
            obj.Port = port;
        end

        % Establish TCP connection
        function connect(obj)

            fprintf("Connecting to %s:%d...\n", ...
                obj.IPAddress, obj.Port);

            try
                obj.Client = tcpclient( ...
                    obj.IPAddress, obj.Port, ...
                    "Timeout", obj.Timeout, ...
                    "ConnectTimeout", obj.Timeout);

                configureTerminator(obj.Client, obj.Terminator);

                disp("TCP connection successful.");

            catch ME
                obj.Client = [];
                fprintf("Connection failed: %s\n", ME.message);
            end

        end

        % Check whether the client is initialized
        function result = isConnected(obj)
            result = ~isempty(obj.Client);
        end

        % Check for incoming data
        function count = bytesAvailable(obj)
            obj.checkConnection();
            count = obj.Client.NumBytesAvailable;
        end

        % Read available raw data without sending commands
        function data = readRaw(obj)
            obj.checkConnection();

            count = obj.Client.NumBytesAvailable;

            if count > 0
                data = read(obj.Client, count, "uint8");
            else
                data = uint8([]);
            end
        end

        % Send a verified read-only command
        function response = query(obj, command)
            obj.checkConnection();

            fprintf("TX: %s\n", command);

            writeline(obj.Client, command);
            response = readline(obj.Client);

            fprintf("RX: %s\n", response);
        end

        % Disconnect from controller
        function disconnect(obj)
            obj.Client = [];
            disp("Disconnected.");
        end

        % Destructor
        function delete(obj)
            obj.Client = [];
        end

    end

    methods (Access = private)

        function checkConnection(obj)
            if isempty(obj.Client)
                error("TCP client is not initialized.");
            end
        end

    end

end
