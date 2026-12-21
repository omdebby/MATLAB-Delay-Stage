clear;
clc;

% replace w controller's information
ip = "CONTROLLER_IP";
port = []; 

% Initialize connection
controller = SoloistConnectionTest(ip, port);

controller.connect();

if controller.isConnected()

    % Wait briefly for unsolicited data
    pause(2);

    fprintf("Available bytes: %d\n", ...
        controller.bytesAvailable());

    % Read any incoming data
    data = controller.readRaw();

    if ~isempty(data)
        disp("Raw bytes:");
        disp(data);

        disp("ASCII interpretation:");
        disp(char(data));
    else
        disp("No unsolicited data received.");
    end

    controller.disconnect();

end
