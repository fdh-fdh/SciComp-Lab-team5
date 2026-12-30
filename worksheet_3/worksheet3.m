%% Scientific Computing Lab - Worksheet 3 (Team 5)
% Explicit vs. implicit Euler for Dahlquist's equation (lambda = -7)
% and the Van der Pol oscillator (mu = 4). Run without arguments.
clear; close all; clc;

lamda = -7;
x_exact= @(t)exp(t*lamda);


%modified code from ws 2 for ws3 
%a
h=[0.5,0.25,0.125,1/16,1/32];

%(1) with initial conditions 
y0 = 1;
%(2)end time tend = 5
t_end = 5;
%use cell array to setup the calc and plot loop

f = @(y)lamda*y;
df = @(y) lamda;

solvers = {@(dt) expl_euler(y0, dt, t_end, f), ...
    @(dt) impl_euler(y0, dt, t_end, f, df)};
names = {"explicit euler", "implicit euler"};
stable = false(numel(solvers), numel(h)); %f) one row per method, one column per dt
t_fine= linspace(0,t_end,500);%fine grid value for x exact

for s = 1:numel(solvers)%iteration through different solvers 
    solver = solvers{s};
    E = zeros(1,numel(h));
    figure;
    hold on;%hold for both step size plot and exact function plot
    grid on;
    for i = 1:numel(h) %iteration through different step size
        dt=h(i);
        x = solver(dt);

        t = (0:numel(x)-1) * dt;
        if numel(x) == round(t_end/dt) + 1 %c) only use runs that reached t_end
            E(i) = sqrt(dt/t_end*sum((x - x_exact(t)).^2));
            stable(s,i) = all(x >= 0); %f) exact solution is positive, so negative values are unphysical
        else
            E(i) = NaN; %run stopped early (Newton failed): not used
        end
        plot(t, x, '-o', DisplayName = sprintf('\\deltat = %g', dt));
    end 
   
    plot(t_fine, x_exact(t_fine), 'k', LineWidth = 1.5, DisplayName = 'exact');
    ylim([-1,1]);
    legend; xlabel('t'); ylabel('x(t)'); title(names{s});
    hold off;
    red = E(1:end-1) ./ E(2:end);     

    %table print
    fprintf('\n%s\n', names{s});
    fprintf('%-12s', 'dt');         fprintf('%12g',   h); fprintf('\n');
    fprintf('%-12s', 'error');      fprintf('%12.4e', E);   fprintf('\n');
    fprintf('%-12s%12s', 'error red.', '-'); fprintf('%12.4f', red); fprintf('\n');
end




%f) stability table
fprintf('\nStable cases (x = stable)\n');
fprintf('%-16s', 'dt'); fprintf('%10g', h); fprintf('\n');
for s = 1:numel(solvers)
    marks = repmat("-", 1, numel(h));
    marks(stable(s,:)) = "x"; %mark stable cases with a cross
    fprintf('%-16s', names{s}); fprintf('%10s', marks); fprintf('\n');
end
fprintf(['Criterion: the exact solution is always positive, so a numerical solution\n' ...
    'with negative values (sign changes = unphysical oscillations) is unstable.\n' ...
    'Explicit Euler: x_{k+1} = (1 + lambda*dt) x_k -> stable iff dt <= 1/|lambda| = 1/7.\n' ...
    'Implicit Euler: x_{k+1} = x_k / (1 - lambda*dt) -> factor in (0,1) for all dt.\n']);

%test for newton method
r = newton(1, @(x) x^3 - 3, @(x) 3*x^2);
fprintf('Newton test: %.10f (exact %.10f)\n', r, 3^(1/3));

%g) Van der Pol with explicit Euler
mu = 4;
f_vdp = @(y) [y(2); mu*(1-y(1)^2)*y(2)-y(1)];
y0_vdp = [1; 1];
t_end_vdp = 20;
dt_vdp = 0.1;

Y = expl_euler(y0_vdp, dt_vdp, t_end_vdp, f_vdp);
t = (0: size(Y, 2)-1)*dt_vdp;
k_big = find(abs(Y(1,:)) > 1e3, 1);       %first time |u| gets huge
k_bad = find(any(~isfinite(Y), 1), 1);    %first time the solution is Inf/NaN
if isempty(k_bad)
    fprintf('\ng) explicit Euler stays finite, max |u| = %.3g\n', max(abs(Y(1,:))));
else
    fprintf(['\ng) explicit Euler blows up: |u| > 1e3 from t = %.1f on, Inf/NaN from t = %.1f on\n' ...
             '   (the exact solution stays bounded on its limit cycle)\n'], t(k_big), t(k_bad));
end

figure;
subplot(1,3,1); plot(t, Y(1,:), '-o'); grid on; ylim([-5,5]);
xlabel('t'); ylabel('u'); title('u vs. t');

subplot(1,3,2); plot(t, Y(2,:), '-o'); grid on; ylim([-10,10]);
xlabel('t'); ylabel('v'); title('v vs. t');

subplot(1,3,3); plot(Y(1,:), Y(2,:), '-o'); grid on; xlim([-5,5]); ylim([-10,10]);
xlabel('u'); ylabel('v'); title('v vs. u');
sgtitle('Van der Pol, explicit Euler, \deltat = 0.1');


%i) Van der Pol with implicit Euler
df_vdp = @(y) [0 1; -2*mu*y(1)*y(2)-1 mu*(1-y(1)^2)];

Y_impl = impl_euler(y0_vdp, dt_vdp, t_end_vdp, f_vdp, df_vdp);
t_impl = (0: size(Y_impl, 2)-1)*dt_vdp;

figure;
subplot(1,3,1); plot(t_impl, Y_impl(1,:), '-o'); grid on;
xlabel('t'); ylabel('u'); title('u vs. t');
subplot(1,3,2); plot(t_impl, Y_impl(2,:), '-o'); grid on;
xlabel('t'); ylabel('v'); title('v vs. t');
subplot(1,3,3); plot(Y_impl(1,:), Y_impl(2,:), '-o'); grid on;
xlabel('u'); ylabel('v'); title('v vs. u');
sgtitle('Van der Pol, implicit Euler, \deltat = 0.1');


%j) implicit Euler with dt = 1.0
dt_j = 1.0;
Y_j = impl_euler(y0_vdp, dt_j, t_end_vdp, f_vdp, df_vdp);
fprintf('VdP, dt = %g: %d of %d steps computed\n', dt_j, size(Y_j,2)-1, round(t_end_vdp/dt_j));

%explicit Euler method

function y= expl_euler(y0,dt, t_end, f)
%y0 initial value 
%dt step size
%f function handle
%t_end end of the interval

    n = round(t_end/dt); %iteration number
    y = zeros(numel(y0),n+1);
    y(:,1)= y0(:); 
    for k=1:n
        y(:,k+1) = y(:,k) + dt*f(y(:,k));
    end

   
end

%implicit euler
function y=impl_euler(y_0, dt, t_end, f, df)
    n = round(t_end/dt);
    y =zeros(numel(y_0),n+1);
    y(:,1)=y_0(:);
    for k = 1:n
        y_k=y(:,k);
        G=@(a) a-f(a)*dt-y(:,k);
        dG= @(a) eye(numel(y_0))-df(a)*dt;

        try
           y(:,k+1)= newton(y_k,G,dG);
        catch err
            fprintf('Implicit Euler stopped at step %d (t = %g): %s\n', k, k*dt, err.message);
            y = y(:,1:k);       
            return
        end

    end

end

%newton 
%x_0 initial value 
%G function 
%dG function derivative 
function y=newton(x_0,G,dG)
  y=x_0;
  for k=1:100
      J = dG(y);
      if ~(rcond(J) > eps)
          error("Singular matrix in Newton solver.")
      end
      delta = J\G(y);
      y= y-delta;
      if norm(delta) <= 1e-8
          return 
      end
  end
  error("Newton solver exceeds maximum iterations")
end


