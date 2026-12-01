%a)Use MATLAB to plot the function x(t) for t ∈ [0, 5] in a graph
lamda = -1;
x_exact= @(t)exp(t*lamda);
fplot(x_exact,[0,5], LineWidth=1.5);
grid on
xlabel("t");
ylabel("x(t)");
title("x(t) = e^{-t} for t \in [0, 5]");




%ci)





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

%b2method of Heun

function y = heun(y0,h,f,t_end)
%y0 initial value 
%h step size
%f function handle
%t_end end of the interval

n = round(t_end/h); %iteration number

y = zeros(1,n+1);
y(1)= y0; 

for k=1:n
    y_ = y(k) + h*f(y(k));
    y(k+1) = y(k)  + h/2*(f(y(k))+f(y_));
end


end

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