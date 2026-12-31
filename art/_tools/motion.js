// 모든 캐릭터가 함께 쓰는 동작 곡선 도구 (rig.js보다 먼저 들어간다)
const rad=Math.PI/180, sm=(a,b,v)=>{const u=Math.max(0,Math.min(1,(v-a)/(b-a)));return u*u*(3-2*u);};
function curve(K){ // 처음과 끝이 매끈하게 이어지는 3차 곡선. K=[[위상 0~1, 값],...]
  const n=K.length,X=i=>K[(i%n+n)%n][0]+Math.floor(i/n),Y=i=>K[(i%n+n)%n][1],m=i=>{const a=(Y(i)-Y(i-1))/(X(i)-X(i-1)),b=(Y(i+1)-Y(i))/(X(i+1)-X(i)),h0=X(i)-X(i-1),h1=X(i+1)-X(i);return (a*h1+b*h0)/(h0+h1);};
  return p=>{p-=Math.floor(p);if(p<K[0][0])p+=1;let i=0;while(i<n-1&&p>=X(i+1))i++;const h=X(i+1)-X(i),u=(p-X(i))/h,u2=u*u,u3=u2*u;return (2*u3-3*u2+1)*Y(i)+(u3-2*u2+u)*h*m(i)+(3*u2-2*u3)*Y(i+1)+(u3-u2)*h*m(i+1);};
}
function key(P){ // 지나치지 않고 매끈하게 잇는 곡선. 값이 그대로인 구간은 멈춰 있고, 지나가는 점에서는 멈칫하지 않는다
  const n=P.length,d=[],h=[],m=[]; for(let i=0;i<n-1;i++){h[i]=P[i+1][0]-P[i][0];d[i]=(P[i+1][1]-P[i][1])/h[i];}
  m[0]=m[n-1]=0; for(let i=1;i<n-1;i++)m[i]=d[i-1]*d[i]<=0?0:3*(h[i-1]+h[i])/((2*h[i]+h[i-1])/d[i-1]+(h[i]+2*h[i-1])/d[i]);
  return t=>{if(t<=P[0][0])return P[0][1];if(t>=P[n-1][0])return P[n-1][1];let i=0;while(t>=P[i+1][0])i++;const u=(t-P[i][0])/h[i],u2=u*u,u3=u2*u;return (2*u3-3*u2+1)*P[i][1]+(u3-2*u2+u)*h[i]*m[i]+(3*u2-2*u3)*P[i+1][1]+(u3-u2)*h[i]*m[i+1];};
}
