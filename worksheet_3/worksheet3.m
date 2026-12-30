% %a)Use MATLAB to plot the function x(t) for t ∈ [0, 5] in a graph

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
        E(i) = sqrt(dt/t_end*sum((x - x_exact(t)).^2));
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




%test for newton method
r = newton(1, @(x) x^3 - 3, @(x) 3*x^2);
fprintf('Newton test: %.10f (exact %.10f)\n', r, 3^(1/3));



%explicit Euler method

function y= expl_euler(y0,dt, t_end, f)
%y0 initial value 
%h step size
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
        dG= @(a) 1-df(a)*dt;

        try
           y(:,k+1)= newton(y_k,G,dG);
        catch err
            fprintf('Implicit Euler stopped at step %d (t = %g): %s\n', k, k*dt, err.message);
            y = y(:,1:k);        % 只保留已经算好的部分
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
      delta = dG(y)\G(y);
      y= y-delta;
      if norm(delta) <= 1e-8
          return 
      end
  end
  error("Newton solver exceeds maximum iterations")
end
