clear;
clc;

stage = SoloistController("127.0.0.1", 5000, true);

stage.connect();

% Read initial position
disp(stage.getPosition());

% Move to position 10.5
stage.moveAbsolute(10.5);

stage.waitForMotion();

disp(stage.getPosition());

% Move another 2.5 units
stage.moveRelative(2.5);

stage.waitForMotion();

disp(stage.getPosition());

stage.disconnect();