from PIL import Image, ImageDraw, ImageFilter
import random, math, os
OUT=os.path.join(os.getcwd(),'assets/texturas')
os.makedirs(OUT,exist_ok=True)
S=512
def noise_img(base, var, seed, scale=6):
    r=random.Random(seed); small=Image.new('RGB',(S//scale,S//scale))
    px=[]
    for y in range(S//scale):
        for x in range(S//scale):
            n=r.uniform(-var,var); px.append(tuple(max(0,min(255,int(c+n))) for c in base))
    small.putdata(px); return small.resize((S,S),Image.BILINEAR).filter(ImageFilter.GaussianBlur(1))
def speckle(im, colors, n, seed, rmin=1,rmax=3):
    r=random.Random(seed); d=ImageDraw.Draw(im,'RGBA')
    for _ in range(n):
        x,y=r.randrange(S),r.randrange(S); rad=r.randint(rmin,rmax); c=r.choice(colors)
        d.ellipse([x-rad,y-rad,x+rad,y+rad],fill=c+(r.randint(70,190),))
    return im
def save(im,name): im.save(os.path.join(OUT,name)); print(name)
# terrain
save(speckle(noise_img((74,122,48),24,1),[(45,90,32),(112,160,62),(150,180,80),(60,105,40)],9000,11,1,3),'grama.png')
save(speckle(noise_img((122,92,58),22,2),[(90,64,38),(150,116,74),(70,50,32)],7000,12,1,4),'terra.png')
save(speckle(noise_img((214,184,120),16,3),[(190,155,92),(238,214,156),(170,132,78)],8000,13,1,2),'areia.png')
save(speckle(noise_img((232,240,248),10,4),[(205,222,238),(255,255,255),(180,205,230)],5000,14,1,3),'neve.png')
save(speckle(noise_img((86,88,94),24,5),[(55,57,64),(120,124,132),(70,72,80)],7000,15,1,5),'pedra.png')
save(speckle(noise_img((70,66,44),20,6),[(48,54,34),(96,90,54),(58,72,46)],7000,16,1,5),'lama.png')
save(speckle(noise_img((34,30,40),16,7),[(18,16,24),(62,48,78),(255,110,40)],3500,17,1,4),'obsidiana.png')
save(speckle(noise_img((92,70,150),24,8),[(130,100,210),(70,180,220),(190,160,255)],6000,18,1,4),'cristal.png')
save(speckle(noise_img((176,118,52),24,9),[(214,150,58),(140,86,34),(238,190,90)],9000,19,1,4),'folhas_ambar.png')
# foliage alpha-ish (dense leaves)
for name,base,cols,seed in [
 ('folhagem_verde.png',(52,104,42),[(34,78,30),(84,142,54),(120,180,76),(24,58,26)],21),
 ('folhagem_ambar.png',(168,104,36),[(214,142,44),(128,72,28),(242,188,84),(96,54,24)],22),
 ('folhagem_neve.png',(66,104,88),[(44,84,70),(96,140,112),(230,242,248),(30,62,52)],23),
 ('folhagem_pantano.png',(54,82,52),[(36,62,40),(82,112,62),(110,128,70),(26,44,32)],24)]:
    im=speckle(noise_img(base,26,seed,4),cols,16000,seed,2,7); save(im,name)
# bark
im=noise_img((92,64,42),20,31,8); d=ImageDraw.Draw(im,'RGBA'); r=random.Random(31)
for x in range(0,S,14):
    for _ in range(26):
        y=r.randrange(S); d.line([x+r.randint(-4,4),y,x+r.randint(-6,6),y+r.randint(24,90)],fill=(52,36,24,150),width=r.randint(2,5))
save(speckle(im,[(130,96,62),(60,42,28)],2500,32,1,3),'casca.png')
# brick
def bricks(name,base,mortar,seed,bw=86,bh=38):
    im=noise_img(base,14,seed,10); d=ImageDraw.Draw(im); r=random.Random(seed)
    for row,y in enumerate(range(0,S,bh)):
        off=-bw//2 if row%2 else 0
        for x in range(off,S,bw):
            c=tuple(max(0,min(255,int(v+r.uniform(-22,22)))) for v in base)
            d.rectangle([x+3,y+3,x+bw-3,y+bh-3],fill=c,outline=mortar,width=5)
            for _ in range(18):
                px,py=r.randint(x+5,x+bw-6),r.randint(y+5,y+bh-6); d.point((px,py),fill=tuple(max(0,v-35) for v in c))
    save(im,name)
bricks('tijolo_vermelho.png',(156,72,52),(196,178,160),41)
bricks('pedra_gelo.png',(150,168,184),(220,232,242),42,104,52)
bricks('arenito.png',(196,160,104),(226,204,164),43,96,44)
bricks('paralelepipedo.png',(128,128,132),(86,86,90),44,72,56)
# wood planks
def wood(name,base,seed):
    im=noise_img(base,16,seed,8); d=ImageDraw.Draw(im,'RGBA'); r=random.Random(seed)
    for x in range(0,S,64):
        d.line([x,0,x,S],fill=(40,26,16,220),width=5)
        for _ in range(30):
            gx=x+r.randint(4,60); d.line([gx,0,gx+r.randint(-8,8),S],fill=(70,46,28,90),width=2)
    save(im,name)
wood('madeira.png',(122,84,50),51); wood('madeira_escura.png',(78,52,34),52)
# roof tiles
def roof(name,base,seed):
    im=noise_img(base,16,seed,8); d=ImageDraw.Draw(im); r=random.Random(seed)
    for y in range(0,S,42):
        for x in range(-32,S,42):
            c=tuple(max(0,min(255,int(v+r.uniform(-20,20)))) for v in base)
            d.rounded_rectangle([x+2,y+2,x+40,y+52],radius=12,fill=c,outline=tuple(max(0,v-45) for v in c),width=3)
    save(im,name)
roof('telha_vermelha.png',(160,70,48),61); roof('telha_azul.png',(62,84,128),62); roof('telha_dourada.png',(184,132,58),63)
# water normal-ish color
im=noise_img((24,92,140),20,71,5); d=ImageDraw.Draw(im,'RGBA'); r=random.Random(71)
for _ in range(260):
    x,y=r.randrange(S),r.randrange(S); ln=r.randint(24,110)
    d.arc([x,y,x+ln,y+ln//3],0,180,fill=(180,230,255,r.randint(40,130)),width=2)
save(im,'agua.png')
# icon
icon=Image.new('RGB',(512,512),(18,42,74)); d=ImageDraw.Draw(icon)
d.polygon([(256,36),(452,400),(60,400)],fill=(52,120,74))
d.polygon([(256,36),(340,190),(172,190)],fill=(238,244,250))
d.ellipse([196,250,316,370],fill=(255,190,64),outline=(120,70,20),width=10)
d.text((218,292),'A',fill=(70,36,10))
icon.save(os.path.join(os.getcwd(),'icon.png')); print('icon.png')
