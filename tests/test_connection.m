clear;
clc;

stage = SoloistController("127.0.0.1", 5000, true);

stage.connect();

response = stage.query("PING");

assert(response == "PONG", "Communication failed.");

stage.disconnect();

disp("Test passed.");