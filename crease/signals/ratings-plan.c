// Specialization of the Study 016 monotone-cut recurrence to the rating
// experiment. Half-open intervals [i,j). Exactly 1..128 updates, 1..8 slots.
// Work below 2^31 by 10000 * (128*127/2 + 1). No residency price.
#include <stdint.h>
#include <stdlib.h>

enum { limit=128, slots=8, cells=limit*(limit+1)/2 };

typedef struct {
    int price[2][cells];
    uint8_t split[slots][cells];
} Scratch;

static int at(int i, int j) {
    return (j-1)*j/2+i;
}

// Positive = save and advance to k. Negative = reverse index (-command)-1.
static void emit(const Scratch *s, int b, int i, int j, int *plan, int *used) {
    if (j-i==1) {
        plan[(*used)++]=-i-1;
        return;
    }
    int k=s->split[b-1][at(i,j)];
    plan[(*used)++]=k;
    emit(s,b-1,k,j,plan,used);
    emit(s,b,i,k,plan,used);
}

int make_plan(int n, int budget, const int *w, int *plan) {
    if (n<1 || n>limit || budget<1 || budget>slots) return -1;
    int sum[limit+1]={0};
    for (int i=0;i<n;i++) {
        if (w[i]<0 || w[i]>10000) return -1;
        sum[i+1]=sum[i]+w[i];
    }
    Scratch *s=calloc(1,sizeof(*s));
    if (!s) return -1;
    for (int b=1;b<=budget;b++) {
        int *cost=s->price[b%2], *prev=s->price[1-b%2];
        uint8_t *cut=s->split[b-1];
        for (int i=n-1;i>=0;i--) {
            cut[at(i,i+1)]=(uint8_t)(i+1);
            for (int j=i+2;j<=n;j++) {
                int lo=b==1 ? j-1 : cut[at(i,j-1)];
                int hi=b==1 ? j-1 : cut[at(i+1,j)];
                if (hi>=j) hi=j-1;
                int best=INT32_MAX, k=lo;
                for (int x=lo;x<=hi;x++) {
                    int value=cost[at(i,x)]+prev[at(x,j)]+sum[x]-sum[i];
                    if (value<best) { k=x; best=value; }
                }
                cost[at(i,j)]=best;
                cut[at(i,j)]=(uint8_t) k;
            }
        }
    }
    int used=0;
    emit(s,budget,0,n,plan,&used);
    int total=s->price[budget%2][at(0,n)]+w[n-1];
    free(s);
    return used==2*n-1 ? total : -1;
}
