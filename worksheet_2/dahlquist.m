%a)Use MATLAB to plot the function x(t) for t ∈ [0, 5] in a graph
lamda = -1;
x_exact= @(t)exp(t*lamda);
fplot(x_exact,[0,5], LineWidth=1.5);
grid on
xlabel("t");
ylabel("x(t)");
title("x(t) = e^{-t} for t \in [0, 5]");




%ci)
%We want to investigate the behavior of the approximate 
% solutions for different time step sizes
h=[1,0.5,0.25,0.125];

%(1) with initial conditions 
y0 = 1;
%(2)end time tend = 5
t_end = 5;
%use cell array to setup the calc and plot loop

solvers = {@expl_euler,@heun,@runge_kutta};
names = {"explicit euler","heun","runge kutta"};
t_fine= linspace(0,t_end,500);%fine grid value for x exact
f = @(y)lamda*y;
for s = 1:numel(solvers)%iteration through different solvers 
    solver = solvers{s};
    E = zeros(1,numel(h));
    figure;
    hold on;%hold for both step size plot and exact function plot
    grid on;
    for i = 1:numel(h) %iteration through different step size
        dt=h(i);
        x = solver(y0,dt,f,t_end);
        t = (0:numel(x)-1) * dt;
        E(i) = sqrt(dt/t_end*sum((x - x_exact(t)).^2));
        plot(t, x, '-o', DisplayName = sprintf('\\deltat = %g', dt));
    end 
   
    plot(t_fine, x_exact(t_fine), 'k', LineWidth = 1.5, DisplayName = 'exact');
    legend; xlabel('t'); ylabel('x(t)'); title(names{s});
    hold off;
    red = E(1:end-1) ./ E(2:end);     

    %table print
    fprintf('\n%s\n', names{s});
    fprintf('%-12s', 'dt');         fprintf('%12g',   h); fprintf('\n');
    fprintf('%-12s', 'error');      fprintf('%12.4e', E);   fprintf('\n');
    fprintf('%-12s%12s', 'error red.', '-'); fprintf('%12.4f', red); fprintf('\n');
end



%e)
mu = 1;
F = @(Y) [Y(2); mu*(1 - Y(1)^2)*Y(2) - Y(1)];
Y0 = [1; 1];
dt = 0.1;
t_end = 20;
Y = heun(Y0, dt, F, t_end);
t = (0:size(Y,2)-1) * dt;

figure;
subplot(1,3,1);
plot(t, Y(1,:), LineWidth = 1.2); grid on;
xlabel('t'); ylabel('x'); title('x vs. t');
subplot(1,3,2);
plot(t, Y(2,:), LineWidth = 1.2); grid on;
xlabel('t'); ylabel('y'); title('y vs. t');
subplot(1,3,3);
plot(Y(1,:), Y(2,:), LineWidth = 1.2); hold on;
plot(Y0(1), Y0(2), 'ro', MarkerFaceColor = 'r'); hold off;
grid on; axis equal;
xlabel('x'); ylabel('y'); title('phase space (y vs. x)');

%e) optional
[Xg, Yg] = meshgrid(linspace(-3,3,21), linspace(-4,4,21));
U = Yg;
V = mu*(1 - Xg.^2).*Yg - Xg;
L = sqrt(U.^2 + V.^2);
L(L == 0) = 1;
figure;
quiver(Xg, Yg, U./L, V./L, 0.5); hold on;
plot(Y(1,:), Y(2,:), 'r', LineWidth = 1.5); hold off;
axis tight; grid on;
xlabel('x'); ylabel('y'); title('Van der Pol phase space, \mu = 1');




%b1) explicit Euler method

function y= expl_euler(y0,h,f,t_end)
%y0 initial value 
%h step size
%f function handle
%t_end end of the interval

    n = round(t_end/h); %iteration number
    y = zeros(1,n+1);
    y(1)= y0; 
    for k=1:n
        y(k+1) = y(k) + h*f(y(k));
    end

   
end

%b2) method of Heun
%d)

function y = heun(y0,h,f,t_end)
%y0 initial value
%h step size
%f function handle
%t_end end of the interval

n = round(t_end/h); %iteration number

y = zeros(numel(y0),n+1);
y(:,1) = y0(:);

for k=1:n
    y_ = y(:,k) + h*f(y(:,k));
    y(:,k+1) = y(:,k) + h/2*(f(y(:,k))+f(y_));
end


end

%b3) Runge-Kutta method

function y= runge_kutta(y0,h,f,t_end)
%y0 initial value 
%h step size
%f function handle
%t_end end of the interval


n = round(t_end/h); %iteration number

y = zeros(1,n+1);
y(1)= y0; 

    for k = 1:n
        k1=f(y(k));
        k2=f(y(k)+h/2*k1);
        k3=f(y(k)+h/2*k2);
        k4=f(y(k)+h*k3);
        y(k+1) = y(k)+h/6*(k1+2*k2+2*k3+k4);

    end
end