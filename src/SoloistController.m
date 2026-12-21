
classdef SoloistController < handle
    % SoloistController
    % TCP/IP interface for the Aerotech Soloist motion controller.
    %
    % Compatible target: MATLAB R2023a
    %
    % IMPORTANT:
    % Motion commands are currently simulated placeholders.
    % Verify the actual Aerotech protocol before hardware use.

    %% Properties

    properties (SetAccess = private)
        IPAddress
        Port
        Timeout
        Terminator
        SimulationMode
    end

    properties (Access = private)
        Client = []
    end

    %% Public methods

    methods

        %% Constructor

        function obj = SoloistController(ip, port, simulationMode)

            if nargin < 3
                simulationMode = true;
            end

            obj.IPAddress = ip;
            obj.Port = port;
            obj.Timeout = 5;
            obj.Terminator = "LF";
            obj.SimulationMode = simulationMode;

        end

        %% Connection management

        function connect(obj)
            % Establish a TCP/IP connection.

            if obj.isConnected()
                error("Client already initialized.");
            end

            fprintf("Connecting to %s:%d...\n", ...
                obj.IPAddress, obj.Port);

            obj.Client = tcpclient( ...
                obj.IPAddress, ...
                obj.Port, ...
                "Timeout", obj.Timeout);

            configureTerminator(obj.Client, obj.Terminator);

            disp("TCP connection established.");
        end


        function disconnect(obj)
            % Release the TCP/IP connection.
            % Disconnecting does NOT guarantee motion stops.

            obj.Client = [];

            disp("Disconnected from controller.");
        end


        function connected = isConnected(obj)
            % Check whether a TCP client has been initialized.
            % Does not guarantee the remote device is responsive.

            connected = ~isempty(obj.Client);
        end


        function setTerminator(obj, terminator)
            % Configure command and response termination.

            obj.Terminator = terminator;

            if obj.isConnected()
                configureTerminator(obj.Client, terminator);
            end
        end


        function setTimeout(obj, seconds)
            % Configure communication timeout.

            validateattributes(seconds, {'numeric'}, ...
                {'scalar', 'positive', 'finite'});

            obj.Timeout = seconds;

            if obj.isConnected()
                obj.Client.Timeout = seconds;
            end
        end

        %% Low-level TCP/IP communication

        function sendCommand(obj, command)
            % Send a command without reading a response.
            %
            % Only use when the protocol does not return
            % an acknowledgment or other response.

            obj.checkConnection();

            fprintf("TX: %s\n", command);

            writeline(obj.Client, command);
        end


        function response = readResponse(obj)
            % Read one terminated response from the controller.

            obj.checkConnection();

            response = strtrim(readline(obj.Client));

            fprintf("RX: %s\n", response);
        end


        function response = query(obj, command)
            % Send a command and read its response.

            obj.sendCommand(command);

            response = obj.readResponse();
        end


        function clearBuffer(obj)
            % Clear unread incoming data.
            % Use only when no command is awaiting a response.

            obj.checkConnection();

            flush(obj.Client, "input");
        end


        function count = bytesAvailable(obj)
            % Return the number of unread bytes.

            obj.checkConnection();

            count = obj.Client.NumBytesAvailable;
        end

        %% Motion control methods
        % These currently use SIMULATED commands.
        % Replace with verified Aerotech commands later.

        function position = getPosition(obj)
            % Read the current stage position.

            obj.requireSimulation();

            response = obj.query("POSITION?");

            position = str2double(response);

            if ~isfinite(position)
                error("Invalid position response: %s", response);
            end
        end


        function status = getStatus(obj)
            % Retrieve the current controller status.

            obj.requireSimulation();

            status = obj.query("STATUS?");
        end


        function moveAbsolute(obj, position)
            % Move to an absolute stage position.

            obj.requireSimulation();

            validateattributes(position, {'numeric'}, ...
                {'scalar', 'real', 'finite'});

            command = sprintf("MOVE %.6f", position);

            response = obj.query(command);

            if response ~= "OK"
                error("Movement rejected: %s", response);
            end
        end


        function moveRelative(obj, distance)
            % Move relative to the current stage position.

            obj.requireSimulation();

            validateattributes(distance, {'numeric'}, ...
                {'scalar', 'real', 'finite'});

            currentPosition = obj.getPosition();

            targetPosition = currentPosition + distance;

            obj.moveAbsolute(targetPosition);
        end


        function moving = isMoving(obj)
            % Determine whether the stage is moving.

            obj.requireSimulation();

            status = obj.getStatus();

            switch status
                case "MOVING"
                    moving = true;

                case "IDLE"
                    moving = false;

                otherwise
                    error("Unexpected stage status: %s", status);
            end
        end


        function waitForMotion(obj, timeout)
            % Wait until simulated motion is complete.

            obj.requireSimulation();

            if nargin < 2
                timeout = 30;
            end

            validateattributes(timeout, {'numeric'}, ...
                {'scalar', 'positive', 'finite'});

            startTime = tic;

            while true

                if toc(startTime) >= timeout
                    error("Motion completion timed out.");
                end

                if ~obj.isMoving()
                    return;
                end

                pause(0.1);
            end
        end


        function stopMotion(obj)
            % Request a controlled stop.
            % Not an emergency stop or hardware interlock.

            obj.requireSimulation();

            response = obj.query("STOP");

            if response ~= "OK"
                error("Stop command rejected: %s", response);
            end
        end

        %% Future hardware-specific methods

        function home(obj)
            % TODO: Implement verified homing procedure.

            error("Homing is not implemented.");
        end


        function enableAxis(obj)
            % TODO: Implement verified axis enable command.

            error("Axis enable is not implemented.");
        end


        function disableAxis(obj)
            % TODO: Implement verified axis disable command.

            error("Axis disable is not implemented.");
        end


        function setSpeed(obj, speed)
            % TODO: Implement verified velocity configuration.

            error("Speed configuration is not implemented.");
        end


        function fault = getFault(obj)
            % TODO: Retrieve and interpret controller faults.

            error("Fault reporting is not implemented.");
        end

        %% Destructor

        function delete(obj)
            % Release connection when the object is destroyed.

            obj.Client = [];
        end

    end

    %% Private helper methods

    methods (Access = private)

        function checkConnection(obj)
            % Ensure the TCP client has been initialized.

            if ~obj.isConnected()
                error("Controller is not connected.");
            end
        end


        function requireSimulation(obj)
            % Prevent placeholder motion commands from being
            % used through high-level methods in hardware mode.

            if ~obj.SimulationMode
                error("Real Aerotech commands are not implemented.");
            end
        end

    end

end
