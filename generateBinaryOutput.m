function output = generateBinaryOutput()
    % Generate a random number between 0 and 1
    randomNumber = rand();

    % Check if the number is less than 0.2
    if randomNumber < 0.2
        output = 0;
    else
        output = 1;
    end
end