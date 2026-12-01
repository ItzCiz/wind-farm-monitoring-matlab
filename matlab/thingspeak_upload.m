writeAPIKey = getenv('THINGSPEAK_WRITE_KEY');
channelID = 3394426

base_power = [1.8, 2.3, 1.5, 2.6];

for iteration = 1:100;
    p = base_power + 0.1 * randn(1,4);
    p = max(0.1,p);

    total = sum(p);
    stability = total * 12;

    thingSpeakWrite(3394426, ...
        'Fields', [1,2,3,4,5,6], ...
        'Values', {p(1), p(2), p(3), p(4), total, stability}, ...
        'WriteKey', writeAPIKey);

    fprintf('Iteration %d: Total = %.2f W\n', iteration, total);
    pause(16);
end
