# Simulação da progressão (rodar na raiz do repo: python3 sim/guardioes.py). Jogador eficiente: treina na esteira,
# compra upgrades assim que pode e rouba o ovo do bioma mais difícil que já consegue.
import math,re
# --- config (espelha EggConfig.lua)
def tread_gain(l): return 1 if l<=1 else math.floor(5*1.15**(l-2))
def tread_cost(l): return math.floor(100*1.28**(l-1))
def walk(s): return 16+4*math.log2(1+s/10)
src=open('jogo-dos-ovos/src/EggConfig.lua').read()
eggs={m[0]:int(m[1]) for m in re.findall(r'(\w+)\s*=\s*\{ name = "[^"]*",\s*rarity = "\w+",\s*income = (\d+)',src)}
biomes=re.findall(r'eggs = \{ (.*?) \} \}',src)
bio=[[(i,int(w)) for i,w in re.findall(r'id = "(\w+)", w = (\d+)',b)] for b in biomes]
def exp_income(k):
    tw=sum(w for _,w in bio[k]); return sum(eggs[i]*w for i,w in bio[k])/tw
HATCH_AVG=[30,80,110,150,190,230,300,350,400,480,520]
SLOTS=12; BL=120; STEP=0.3
def simulate(targets,trace=False):
    t=0; speed=1; lvl=1; money=0; pets=[]  # list of incomes
    levels=[None]*11; levels[0]=50
    nexti=1; dt=1.0; log=[]
    while t<9*3600:
        # set level for next biome when its target time arrives
        while nexti<11 and t>=targets[nexti]:
            levels[nexti]=max(int(speed), levels[nexti-1]+1); nexti+=1
        reach=[k for k in range(11) if levels[k] is not None and speed>levels[k]]
        best=max(reach) if reach else None
        inc=sum(pets)
        # buy treadmill upgrades
        while lvl<100 and money>=tread_cost(lvl):
            money-=tread_cost(lvl); lvl+=1
        if best is not None:
            e=exp_income(best)
            worst=min(pets) if pets else 0
            if len(pets)<SLOTS or e>worst*1.5:
                # steal trip: walk to nest and back + 6s overhead
                d=2*(best*BL+BL/2+40); tt=d/walk(speed)+6
                t+=tt; money+=inc*tt
                if len(pets)>=SLOTS:
                    pets.remove(worst); money+=worst*30
                pets.append(e)  # hatch time ignored (income starts slightly later)
                t+=0; continue
        # train on treadmill for dt
        speed+=tread_gain(lvl)*dt/STEP; money+=inc*dt; t+=dt
        if trace and int(t)%600==0: log.append((t/60,speed,lvl,inc))
    return levels,log
targets=[15,4*60,10*60,20*60,35*60,55*60,85*60,125*60,180*60,270*60,480*60]
lv,log=simulate(targets,True)
for k,l in enumerate(lv): print(k+1,targets[k]/60,'min',f'{l:,}', 'walk %.1f'%walk(l))
for r in log[::3]: print('t=%.0fmin speed=%.3g lvl=%d inc=%.3g'%r)
