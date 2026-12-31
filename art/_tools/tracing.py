# 따라 그리기 도우미. 점은 "x y", 모서리는 뒤에 !  (모든 캐릭터가 함께 쓴다)
import math
LN="#38041f"; W=5.6
def pen(color,width):   # 캐릭터마다 다른 기본 선 색과 굵기
    global LN,W; LN=color; W=width
def pts(s): 
    o=[]
    for t in s.split(","):
        t=t.strip(); c=t.endswith("!"); x,y=t.rstrip("!").split(); o.append((float(x),float(y),c))
    return o
def path(s,closed=True):
    P=pts(s); n=len(P); d=f"M{P[0][0]:g} {P[0][1]:g}"
    for i in range(n if closed else n-1):
        a,b=P[i],P[(i+1)%n]; p=P[(i-1)%n] if (closed or i>0) else a; q=P[(i+2)%n] if (closed or i+2<n) else b
        L=math.hypot(b[0]-a[0],b[1]-a[1]) or 1
        def tan(u,v,m):
            l1=math.hypot(m[0]-u[0],m[1]-u[1]); l2=math.hypot(v[0]-m[0],v[1]-m[1]); l=math.hypot(v[0]-u[0],v[1]-u[1]) or 1
            return ((v[0]-u[0])/l,(v[1]-u[1])/l)
        ta=(0,0) if a[2] else tan(p,b,a); tb=(0,0) if b[2] else tan(a,q,b); k=L*.36
        c1=(a[0]+ta[0]*k,a[1]+ta[1]*k); c2=(b[0]-tb[0]*k,b[1]-tb[1]*k)
        d+=f" C{c1[0]:.1f} {c1[1]:.1f} {c2[0]:.1f} {c2[1]:.1f} {b[0]:g} {b[1]:g}"
    return d+("Z" if closed else "")
def fl(s,c,op=1): return f'<path d="{path(s)}" fill="{c}" opacity="{op}"/>'
def ln(s,c=None,w=None,op=1):
    c=c or LN; w=w or W; return f'<path d="{path(s,False)}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="{op}"/>'
def cl(s,c=None,w=None):
    c=c or LN; w=w or W; return f'<path d="{path(s)}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def tp(s,c,w=6,rev=False):   # 한쪽 끝이 가늘어지는 선
    P=pts(s); n=14; Q=[]
    for i in range(len(P)-1):
        a,b=P[i],P[i+1]; p=P[max(0,i-1)]; q=P[min(len(P)-1,i+2)]
        for j in range(n):
            t=j/n; Q.append(tuple(.5*(2*a[k]+(b[k]-p[k])*t+(2*p[k]-5*a[k]+4*b[k]-q[k])*t*t+(3*a[k]-p[k]-3*b[k]+q[k])*t**3) for k in (0,1)))
    Q.append(P[-1][:2]); N=len(Q); A=[];B=[]
    for i,(x,y) in enumerate(Q):
        x1,y1=Q[max(0,i-1)]; x2,y2=Q[min(N-1,i+1)]; l=math.hypot(x2-x1,y2-y1) or 1; t=i/(N-1); t=1-t if rev else t
        h=w/2*min(1,t*2.2)*(1 if t<.93 else math.sqrt(max(0,(1-t)/.07))); A.append((x-(y2-y1)/l*h,y+(x2-x1)/l*h)); B.append((x+(y2-y1)/l*h,y-(x2-x1)/l*h))
    return '<path d="M'+' L'.join(f"{x:.1f} {y:.1f}" for x,y in A+B[::-1])+f'Z" fill="{c}"/>'
def el(x,y,rx,ry,c,r=0,op=1): return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{c}" transform="rotate({r} {x} {y})" opacity="{op}"/>'
_n=[0]
def ins(s,inner): _n[0]+=1; return f'<clipPath id="k{_n[0]}"><path d="{path(s)}"/></clipPath><g clip-path="url(#k{_n[0]})">{inner}</g>'
