clc;
clear;
close all;

% Basic MATLAB test
a = 10;
b = 20;

sum_result = a + b;
product_result = a * b;

fprintf('MATLAB IS WORKING!\n');
fprintf('Sum of %d and %d = %d\n', a, b, sum_result);
fprintf('Product of %d and %d = %d\n', a, b, product_result);

% Plot test
x = 0:0.1:10;
y = sin(x);

figure;
plot(x, y, 'LineWidth', 2);
grid on;

title('MATLAB Test - Sine Wave');
xlabel('X');
ylabel('sin(X)');

disp('All tests completed successfully!');