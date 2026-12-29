// Offline costume atlas baker. Reads the bind meshes and camera/bone matrices
// from poses.py. Uses CoreGraphics only for lossless PNG I/O.
#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/ImageIO.h>
#include <array>
#include <cmath>
#include <algorithm>
#include <fstream>
#include <iostream>
#include <vector>
using namespace std;
using Byte = unsigned char;
struct Pixel { Byte r=0,g=0,b=0,a=0; };
struct Vec3 { float x,y,z; };
struct Vertex { Vec3 pos, normal, color; float bone; };
struct Joint {
    float m[16];
    float dot(int i,Vec3 p) const { return m[i]*p.x+m[i+1]*p.y+m[i+2]*p.z; }
};
struct Mesh { int layer; vector<Vertex> verts; vector<int> tris; };
struct Hit { float z=-100; Pixel p; };
struct Frame {
    int who;
    Joint joints[10];
    array<vector<Hit>,27> parts;
};
constexpr int SS=2, MARGIN=76;
int w,h,W,H;
vector<Pixel> source;
vector<Mesh> library[2];
template<class T> void read(ifstream& f,T& value){f.read((char*)&value,sizeof(T));}
CFURLRef url(string path) {
    return CFURLCreateFromFileSystemRepresentation(nullptr,(const Byte*)path.data(),path.size(),false);
}
CGContextRef canvas(vector<Pixel>& pixels,int x,int y) {
    auto space=CGColorSpaceCreateDeviceRGB();
    auto c=CGBitmapContextCreate(pixels.data(),x,y,8,x*4,space,kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    return c;
}
void load(string key) {
    auto u=url("assets/"+key+".png");
    auto s=CGImageSourceCreateWithURL(u,nullptr);
    if(!s){ cerr<<"Missing "<<key<<endl; exit(1); }
    auto image=CGImageSourceCreateImageAtIndex(s,0,nullptr);
    if(CGImageGetWidth(image)!=w || CGImageGetHeight(image)!=h) {cerr<<"Size "<<key<<endl;exit(2);}
    source.assign(w*h,{});
    auto c=canvas(source,w,h);
    CGContextDrawImage(c,CGRectMake(0,0,w,h),image);
    CGContextRelease(c); CGImageRelease(image); CFRelease(s); CFRelease(u);
}
void save(string file,vector<Pixel>& p,int x,int y) {
    auto c=canvas(p,x,y);
    auto image=CGBitmapContextCreateImage(c);
    auto u=url(file);
    auto dest=CGImageDestinationCreateWithURL(u,CFSTR("public.png"),1,nullptr);
    CGImageDestinationAddImage(dest,image,nullptr);
    if(!CGImageDestinationFinalize(dest)) exit(3);
    CFRelease(dest); CFRelease(u); CGImageRelease(image); CGContextRelease(c);
}
void catalogue(string folder,int who){
    ifstream f(folder+"/"+to_string(who),ios::binary);
    int id,n,t;
    while(f.read((char*)&id,4)){
        read(f,n); read(f,t);
        Mesh m{id,vector<Vertex>(n),vector<int>(t)};
        f.read((char*)m.verts.data(),n*sizeof(Vertex));
        f.read((char*)m.tris.data(),t*4);
        library[who].push_back(move(m));
    }
}
float tone(float x){ return min(255.f,255*sqrtf(max(0.f,x))); }
void raster(Frame& a, const Mesh& m){
    struct V { float x,y,z,r,g,b; };
    vector<V> verts;
    auto& target=a.parts[m.layer];
    if(target.empty()) target.resize(W*H);
    float pixels=w/(w==320?3.335f:w==576?6.94f:w==400?3.52f:3.47f);
    for(auto& v:m.verts){
        auto& j=a.joints[int(v.bone)];
        auto p=v.pos,n=v.normal,c=v.color;
        float x=j.dot(0,n)/pixels,y=-j.dot(4,n)/pixels,z=j.dot(8,n);
        float inv=1.f/sqrtf(x*x+y*y+z*z+.0001f);
        float key=max(0.f,(-.43f*x+.52f*y+.74f*z)*inv);
        float rim=max(0.f,(.68f*x+.67f*y-.29f*z)*inv);
        float light=.54f+.52f*key+.44f*rim+.085f*y*inv;
        if(m.layer<18 && p.z>.78f) light*=1.f-.33f*min(1.f,(p.z-.78f)*4);
        if(m.layer==26) light*=1.08;
        verts.push_back({SS*(j.dot(0,p)+j.m[3]),SS*(j.dot(4,p)+j.m[7]+MARGIN),j.dot(8,p)+j.m[11],
            tone(c.x*light+.009f),tone(c.y*light*.966f+.008f),tone(c.z*light*.935f+.009f)});
    }
    for(int i=0;i<m.tris.size();i+=3){
        V p=verts[m.tris[i]], q=verts[m.tris[i+1]], r=verts[m.tris[i+2]];
        float a=q.x-p.x,b=q.y-p.y,c=r.x-p.x,d=r.y-p.y,det=a*d-b*c;
        if(abs(det)<1.e-6f) continue;
        int x0=max(0,int(min({p.x,q.x,r.x}))),x1=min(W-1,int(max({p.x,q.x,r.x})));
        int y0=max(0,int(min({p.y,q.y,r.y}))),y1=min(H-1,int(max({p.y,q.y,r.y})));
        for(int y=y0;y<=y1;y++) for(int x=x0;x<=x1;x++){
            float u=((x+.5f-p.x)*d-(y+.5f-p.y)*c)/det;
            float v=((y+.5f-p.y)*a-(x+.5f-p.x)*b)/det;
            float l=1-u-v;
            if(min({u,v,l})<-.00001f) continue;
            auto& hit=target[y*W+x];
            float z=p.z*l+q.z*u+r.z*v;
            if(z>hit.z) hit={z,{Byte(p.r*l+q.r*u+r.r*v),Byte(p.g*l+q.g*u+r.g*v),Byte(p.b*l+q.b*u+r.b*v),255}};
        }
    }
}
// Compose at twice native resolution. Retain the actual photographed face,
// including eyelids, blush, pile and ears. Clip clothes against both actors.
struct Layer {
    int id,left=9999,top=9999,right=-1,bottom=-1;
    vector<Pixel> data;
    Layer(int k):id(k),data(w*(h+MARGIN)){}
    void put(int x,int y,Pixel p,int sample){
        auto& d=data[y*w+x];
        left=min(left,x);right=max(right,x);top=min(top,y);bottom=max(bottom,y);
        // Distribute integer remainders so a solid original pixel survives exactly.
        d.r+=(p.r+sample)/4; d.g+=(p.g+sample)/4;
        d.b+=(p.b+sample)/4; d.a+=(p.a+sample)/4;
    }
};
void layers(vector<Frame>& actors,Frame& f,vector<Layer>& list,bool rear){
    auto& a=f.parts;
    int offset=list.size();
    for(int k=0;k<26;k++) list.emplace_back(f.who*26+k);
    for(int y=0;y<H;y++) for(int x=0;x<W;x++){
        int i=y*W+x,sx=x/SS,sy=y/SS;
        Pixel original=sy<MARGIN?Pixel{}:source[(sy-MARGIN)*w+sx];
        float face=-100,other=-100;
        for(auto& bear:actors){
            auto& b=bear.parts;
            face=max(face,b[25][i].z);
            if(bear.who!=f.who) other=max({other,b[0][i].z,b[6][i].z,b[12][i].z});
        }
        auto put=[&](int k,Pixel p){list[offset+k].put(sx,sy,p,(x%2)+2*(y%2));};
        float body=max({a[0][i].z,a[6][i].z,a[12][i].z,other});
        if(face>-100 && a[25][i].z==face && face>body && original.a) {
            // The original street view bakes a taller leather bag into Yier's
            // nape and tail. Only replace those occluded pixels, never her face.
            bool leather=rear && sy>MARGIN+h/2 && original.r>original.b+18 && original.r>original.g+8;
            if(leather){
                // Reuse neighbouring pile, dimmed under the chin.
                Pixel fur=source[(sy-MARGIN-12)*w+sx];
                if(sy<MARGIN+225 && fur.a==255 && fur.r<=fur.b+18) {
                    put(25,{Byte(fur.r*.946f),Byte(fur.g*.946f),Byte(fur.b*.946f),255});
                } else put(25,a[25][i].p);
            } else put(25,original);
        }
        for(int k=19;k<=23;k++){
            auto hat=a[k][i];
            if(hat.z>face && hat.z>other) put(k,hat.p);
        }
        if(sy<MARGIN+h/3) continue;
        for(int k=0;k<=17;k++){
            auto hit=a[k][i];
            if(k>0 && k<6 && a[26][i].z>hit.z) hit=a[26][i];
            if(hit.z<=other || hit.z<=face-(rear?.1f:.025f)) continue;
            if(k>=12 && hit.z<max(a[1][i].z,a[8][i].z)) continue;
            if(k%6==0 && original.a>245 && hit.z==body && (w!=320 || hit.z>=a[24][i].z))
                hit.p=original;
            put(k,hit.p);
        }
        auto bag=a[24][i];
        if(bag.z>max({other,face,a[1][i].z,a[26][i].z,a[8][i].z})) put(24,bag.p);
    }
}
void bake(string folder,string name,string dest){
    ifstream f(folder+"/"+name+".pose",ios::binary);
    int count;
    read(f,w); read(f,h); read(f,count);
    W=w*SS; H=(h+MARGIN)*SS;
    string key=name;
    replace(key.begin(),key.end(),'-','/');
    load(key);
    vector<Frame> actors(count);
    for(auto& a:actors){
        read(f,a.who);read(f,a.joints);
        for(auto& mesh:library[a.who]) raster(a,mesh);
    }
    vector<Layer> list;
    for(auto& a:actors) layers(actors,a,list,key.rfind("bear/back",0)==0);
    constexpr int width=1024;
    int x=2,y=2,row=0;
    vector<Pixel> atlas(width*2048);
    sort(list.begin(),list.end(),[](auto& a,auto& b){return a.bottom-a.top>b.bottom-b.top;});
    cout<<'"'<<key<<"\":[";
    for(auto& l:list){
        if(l.right<0) continue;
        int dx=l.right-l.left+1,dy=l.bottom-l.top+1;
        if(x+dx+2>width){x=2;y+=row+4;row=0;}
        row=max(dy,row);
        if(y+row>=2048) exit(4);
        cout<<'['<<l.id<<','<<x<<','<<y<<','<<dx<<','<<dy<<','<<l.left<<','<<l.top-MARGIN<<"],";
        for(int v=0;v<dy;v++) for(int u=0;u<dx;u++){
            auto p=l.data[(v+l.top)*w+u+l.left];

            atlas[(v+y)*width+u+x]=p;
        }
        x+=dx+4;
    }
    cout<<"],"<<endl;
    save(dest+"/"+name+".png",atlas,width,y+row+2);
}
int main(int argc,char** argv){
    for(int i:{0,1}) catalogue(argv[1],i);
    for(int i=3;i<argc;i++) bake(argv[1],argv[i],argv[2]);
}
