(function dartProgram(){function copyProperties(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
b[q]=a[q]}}function mixinPropertiesHard(a,b){var s=Object.keys(a)
for(var r=0;r<s.length;r++){var q=s[r]
if(!b.hasOwnProperty(q)){b[q]=a[q]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var s=function(){}
s.prototype={p:{}}
var r=new s()
if(!(Object.getPrototypeOf(r)&&Object.getPrototypeOf(r).p===s.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var q=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(q))return true}}catch(p){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var s=Object.create(b.prototype)
copyProperties(a.prototype,s)
a.prototype=s}}function inheritMany(a,b){for(var s=0;s<b.length;s++){inherit(b[s],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var s=a
a[b]=s
a[c]=function(){if(a[b]===s){var r=d()
if(a[b]!==s){A.j2(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.m(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.eh(b)
return new s(c,this)}:function(){if(s===null)s=A.eh(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.eh(a).prototype
return s}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var s=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var r=staticTearOffGetter(s)
a[b]=r}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var s=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var r=instanceTearOffGetter(c,s)
a[b]=r}function setOrUpdateInterceptorsByTag(a){var s=v.interceptorsByTag
if(!s){v.interceptorsByTag=a
return}copyProperties(a,s)}function setOrUpdateLeafTags(a){var s=v.leafTags
if(!s){v.leafTags=a
return}copyProperties(a,s)}function updateTypes(a){var s=v.types
var r=s.length
s.push.apply(s,a)
return r}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var s=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},r=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:s(0,0,null,["$0"],0),_instance_1u:s(0,1,null,["$1"],0),_instance_2u:s(0,2,null,["$2"],0),_instance_0i:s(1,0,null,["$0"],0),_instance_1i:s(1,1,null,["$1"],0),_instance_2i:s(1,2,null,["$2"],0),_static_0:r(0,null,["$0"],0),_static_1:r(1,null,["$1"],0),_static_2:r(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
en(a,b,c,d){return{i:a,p:b,e:c,x:d}},
ei(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.ek==null){A.iT()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.e(A.eT("Return interceptor for "+A.q(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.dk
if(o==null)o=$.dk=A.dG(n)
p=q[o]}if(p!=null)return p
p=A.iY(a)
if(p!=null)return p
if(typeof a=="function")return B.a7
s=Object.getPrototypeOf(a)
if(s==null)return B.O
if(s===Object.prototype)return B.O
if(typeof q=="function"){o=$.dk
if(o==null)o=$.dk=A.dG(n)
Object.defineProperty(q,o,{value:B.C,enumerable:false,writable:true,configurable:true})
return B.C}return B.C},
hc(a,b){var s=t.U
return J.fN(s.a(a),s.a(b))},
eF(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
hd(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.eF(r))break;++b}return b},
he(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.eF(q))break}return b},
av(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aF.prototype
return J.aY.prototype}if(typeof a=="string")return J.a9.prototype
if(a==null)return J.aX.prototype
if(typeof a=="boolean")return J.bN.prototype
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aa.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ei(a)},
dF(a){if(typeof a=="string")return J.a9.prototype
if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aa.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ei(a)},
aw(a){if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.aa.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ei(a)},
fr(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aF.prototype
return J.aY.prototype}if(a==null)return a
if(!(a instanceof A.k))return J.af.prototype
return a},
iN(a){if(typeof a=="number")return J.aG.prototype
if(typeof a=="string")return J.a9.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.af.prototype
return a},
iO(a){if(typeof a=="string")return J.a9.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.af.prototype
return a},
a6(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.av(a).J(a,b)},
dT(a){if(typeof a=="number")return-a
return J.fr(a).b3(a)},
H(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.iW(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.dF(a).m(a,b)},
et(a,b,c){return J.aw(a).j(a,b,c)},
fK(a){if(typeof a==="number")return Math.abs(a)
return J.fr(a).by(a)},
eu(a,b){return J.aw(a).n(a,b)},
fL(a,b){return J.iO(a).aS(a,b)},
fM(a,b){return J.aw(a).a_(a,b)},
fN(a,b){return J.iN(a).aj(a,b)},
fO(a,b){return J.aw(a).M(a,b)},
ev(a){return J.aw(a).gbG(a)},
aj(a){return J.av(a).gA(a)},
fP(a){return J.dF(a).gC(a)},
fQ(a){return J.aw(a).gT(a)},
dU(a){return J.aw(a).gv(a)},
cq(a){return J.dF(a).gl(a)},
fR(a){return J.av(a).gB(a)},
aA(a){return J.av(a).i(a)},
bL:function bL(){},
bN:function bN(){},
aX:function aX(){},
b0:function b0(){},
ab:function ab(){},
bY:function bY(){},
af:function af(){},
aa:function aa(){},
b_:function b_(){},
b1:function b1(){},
p:function p(a){this.$ti=a},
bM:function bM(){},
cJ:function cJ(a){this.$ti=a},
a_:function a_(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aG:function aG(){},
aF:function aF(){},
aY:function aY(){},
a9:function a9(){}},A={e_:function e_(){},
fU(a,b,c){if(t.W.b(a))return new A.bn(a,b.h("@<0>").u(c).h("bn<1,2>"))
return new A.ak(a,b.h("@<0>").u(c).h("ak<1,2>"))},
hg(a){return new A.aH("Field '"+a+"' has not been initialized.")},
hf(a){return new A.aH("Field '"+a+"' has already been initialized.")},
c3(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
eQ(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eg(a,b,c){return a},
em(a){var s,r
for(s=$.O.length,r=0;r<s;++r)if(a===$.O[r])return!0
return!1},
eD(){return new A.c0("No element")},
ag:function ag(){},
aT:function aT(a,b){this.a=a
this.$ti=b},
ak:function ak(a,b){this.a=a
this.$ti=b},
bn:function bn(a,b){this.a=a
this.$ti=b},
bm:function bm(){},
a0:function a0(a,b){this.a=a
this.$ti=b},
aH:function aH(a){this.a=a},
cX:function cX(){},
h:function h(){},
ao:function ao(){},
a2:function a2(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bk:function bk(a,b,c){this.a=a
this.b=b
this.$ti=c},
bl:function bl(a,b,c){this.a=a
this.b=b
this.$ti=c},
G:function G(){},
bx:function bx(){},
fx(a){var s=A.fw(a)
if(s!=null)return s
return"minified:"+a},
iW(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.E.b(a)},
q(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.aA(a)
return s},
bf(a){var s,r=$.eJ
if(r==null)r=$.eJ=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
eK(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
if(3>=r.length)return A.a(r,3)
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
bZ(a){var s,r,q,p
if(a instanceof A.k)return A.N(A.ay(a),null)
s=J.av(a)
if(s===B.a6||s===B.a8||t.cr.b(a)){r=B.E(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.N(A.ay(a),null)},
hl(a){var s,r,q
if(typeof a=="number"||A.ee(a))return J.aA(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.a7)return a.i(0)
s=$.fJ()
for(r=0;r<1;++r){q=s[r].bV(a)
if(q!=null)return q}return"Instance of '"+A.bZ(a)+"'"},
hi(){return Date.now()},
hk(){var s,r
if($.cU!==0)return
$.cU=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.cU=1e6
$.e6=new A.cT(r)},
A(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.k(s,10)|55296)>>>0,s&1023|56320)}throw A.e(A.cV(a,0,1114111,null,null))},
hj(a){var s=a.$thrownJsError
if(s==null)return null
return A.ax(s)},
ej(a){throw A.e(A.iF(a))},
a(a,b){if(a==null)J.cq(a)
throw A.e(A.dD(a,b))},
dD(a,b){var s,r="index"
if(!A.ff(b))return new A.X(!0,b,r,null)
s=J.cq(a)
if(b<0||b>=s)return A.eC(b,s,a,r)
return new A.aL(null,null,!0,b,r,"Value not in range")},
iF(a){return new A.X(!0,a,null,null)},
e(a){return A.w(a,new Error())},
w(a,b){var s
if(a==null)a=new A.a3()
b.dartException=a
s=A.j3
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
j3(){return J.aA(this.dartException)},
dQ(a,b){throw A.w(a,b==null?new Error():b)},
c(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.dQ(A.i2(a,b,c),s)},
i2(a,b,c){var s,r,q,p,o,n,m,l,k
if(typeof b=="string")s=b
else{r="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
q=r.length
p=b
if(p>q){c=p/q|0
p%=q}s=r[p]}o=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
n=t.j.b(a)?"list":"ByteData"
m=a.$flags|0
l="a "
if((m&4)!==0)k="constant "
else if((m&2)!==0){k="unmodifiable "
l="an "}else k=(m&1)!==0?"fixed-length ":""
return new A.bj("'"+s+"': Cannot "+o+" "+l+k+n)},
cp(a){throw A.e(A.aD(a))},
a4(a){var s,r,q,p,o,n
a=A.j0(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.m([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.cZ(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
d_(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
eS(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
e0(a,b){var s=b==null,r=s?null:b.method
return new A.bO(a,r,s?null:b.receiver)},
Z(a){var s
if(a==null)return new A.cR(a)
if(a instanceof A.aV){s=a.a
return A.ai(a,s==null?A.by(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.ai(a,a.dartException)
return A.iE(a)},
ai(a,b){if(t.Q.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
iE(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.k(r,16)&8191)===10)switch(q){case 438:return A.ai(a,A.e0(A.q(s)+" (Error "+q+")",null))
case 445:case 5007:A.q(s)
return A.ai(a,new A.bd())}}if(a instanceof TypeError){p=$.fz()
o=$.fA()
n=$.fB()
m=$.fC()
l=$.fF()
k=$.fG()
j=$.fE()
$.fD()
i=$.fI()
h=$.fH()
g=p.D(s)
if(g!=null)return A.ai(a,A.e0(A.V(s),g))
else{g=o.D(s)
if(g!=null){g.method="call"
return A.ai(a,A.e0(A.V(s),g))}else if(n.D(s)!=null||m.D(s)!=null||l.D(s)!=null||k.D(s)!=null||j.D(s)!=null||m.D(s)!=null||i.D(s)!=null||h.D(s)!=null){A.V(s)
return A.ai(a,new A.bd())}}return A.ai(a,new A.c6(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.bi()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.ai(a,new A.X(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.bi()
return a},
ax(a){var s
if(a instanceof A.aV)return a.b
if(a==null)return new A.bs(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.bs(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
eo(a){if(a==null)return J.aj(a)
if(typeof a=="object")return A.bf(a)
return J.aj(a)},
iJ(a){if(typeof a=="number")return B.t.gA(a)
if(a instanceof A.cn)return A.bf(a)
return A.eo(a)},
fq(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
ib(a,b,c,d,e,f){t.Z.a(a)
switch(A.E(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.e(new A.d8("Unsupported number of arguments for wrapped closure"))},
co(a,b){var s=a.$identity
if(!!s)return s
s=A.iK(a,b)
a.$identity=s
return s},
iK(a,b){var s
switch(b){case 0:s=a.$0
break
case 1:s=a.$1
break
case 2:s=a.$2
break
case 3:s=a.$3
break
case 4:s=a.$4
break
default:s=null}if(s!=null)return s.bind(a)
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.ib)},
h2(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.c1().constructor.prototype):Object.create(new A.aB(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.eB(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.fZ(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.eB(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
fZ(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.e("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.fS)}throw A.e("Error in functionType of tearoff")},
h_(a,b,c,d){var s=A.ez
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
eB(a,b,c,d){if(c)return A.h1(a,b,d)
return A.h_(b.length,d,a,b)},
h0(a,b,c,d){var s=A.ez,r=A.fT
switch(b?-1:a){case 0:throw A.e(new A.c_("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
h1(a,b,c){var s,r
if($.ex==null)$.ex=A.ew("interceptor")
if($.ey==null)$.ey=A.ew("receiver")
s=b.length
r=A.h0(s,c,a,b)
return r},
eh(a){return A.h2(a)},
fS(a,b){return A.dv(v.typeUniverse,A.ay(a.a),b)},
ez(a){return a.a},
fT(a){return a.b},
ew(a){var s,r,q,p=new A.aB("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.e(A.cr("Field name "+a+" not found.",null))},
dG(a){return v.getIsolateTag(a)},
iY(a){var s,r,q,p,o,n=A.V($.fs.$1(a)),m=$.dE[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dM[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.f7($.fm.$2(a,n))
if(q!=null){m=$.dE[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dM[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.dP(s)
$.dE[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.dM[n]=s
return s}if(p==="-"){o=A.dP(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.ft(a,s)
if(p==="*")throw A.e(A.eT(n))
if(v.leafTags[n]===true){o=A.dP(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.ft(a,s)},
ft(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.en(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
dP(a){return J.en(a,!1,null,!!a.$iL)},
j_(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.dP(s)
else return J.en(s,c,null,null)},
iT(){if(!0===$.ek)return
$.ek=!0
A.iU()},
iU(){var s,r,q,p,o,n,m,l
$.dE=Object.create(null)
$.dM=Object.create(null)
A.iS()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.fu.$1(o)
if(n!=null){m=A.j_(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
iS(){var s,r,q,p,o,n,m=B.P()
m=A.aQ(B.Q,A.aQ(B.R,A.aQ(B.F,A.aQ(B.F,A.aQ(B.S,A.aQ(B.T,A.aQ(B.U(B.E),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.fs=new A.dJ(p)
$.fm=new A.dK(o)
$.fu=new A.dL(n)},
aQ(a,b){return a(b)||b},
iM(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
eG(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.e(A.dX("Illegal RegExp pattern ("+String(o)+")",a))},
j1(a,b,c){var s=a.indexOf(b,c)
return s>=0},
j0(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
aE:function aE(){},
aU:function aU(a,b,c){this.a=a
this.b=b
this.$ti=c},
aW:function aW(a,b){this.a=a
this.$ti=b},
cT:function cT(a){this.a=a},
bh:function bh(){},
cZ:function cZ(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bd:function bd(){},
bO:function bO(a,b,c){this.a=a
this.b=b
this.c=c},
c6:function c6(a){this.a=a},
cR:function cR(a){this.a=a},
aV:function aV(a,b){this.a=a
this.b=b},
bs:function bs(a){this.a=a
this.b=null},
a7:function a7(){},
bD:function bD(){},
bE:function bE(){},
c4:function c4(){},
c1:function c1(){},
aB:function aB(a,b){this.a=a
this.b=b},
c_:function c_(a){this.a=a},
a1:function a1(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
cN:function cN(a,b){this.a=a
this.b=b
this.c=null},
an:function an(a,b){this.a=a
this.$ti=b},
b6:function b6(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
b4:function b4(a,b){this.a=a
this.$ti=b},
b5:function b5(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
b2:function b2(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
dJ:function dJ(a){this.a=a},
dK:function dK(a){this.a=a},
dL:function dL(a){this.a=a},
aZ:function aZ(a,b){var _=this
_.a=a
_.b=b
_.e=_.c=null},
ch:function ch(a){this.b=a},
c7:function c7(a,b,c){this.a=a
this.b=b
this.c=c},
c8:function c8(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
c2:function c2(a,b){this.a=a
this.c=b},
ck:function ck(a,b,c){this.a=a
this.b=b
this.c=c},
cl:function cl(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
e5(a){return new Int8Array(a)},
a5(a,b,c){if(a>>>0!==a||a>=c)throw A.e(A.dD(b,a))},
aJ:function aJ(){},
bb:function bb(){},
bQ:function bQ(){},
aK:function aK(){},
b9:function b9(){},
ba:function ba(){},
bR:function bR(){},
bS:function bS(){},
bT:function bT(){},
b7:function b7(){},
b8:function b8(){},
bU:function bU(){},
bV:function bV(){},
bc:function bc(){},
bW:function bW(){},
bo:function bo(){},
bp:function bp(){},
bq:function bq(){},
br:function br(){},
e8(a,b){var s=b.c
return s==null?b.c=A.bv(a,"a8",[b.x]):s},
eN(a){var s=a.w
if(s===6||s===7)return A.eN(a.x)
return s===11||s===12},
ho(a){return a.as},
au(a){return A.du(v.typeUniverse,a,!1)},
as(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.as(a1,s,a3,a4)
if(r===s)return a2
return A.f_(a1,r,!0)
case 7:s=a2.x
r=A.as(a1,s,a3,a4)
if(r===s)return a2
return A.eZ(a1,r,!0)
case 8:q=a2.y
p=A.aP(a1,q,a3,a4)
if(p===q)return a2
return A.bv(a1,a2.x,p)
case 9:o=a2.x
n=A.as(a1,o,a3,a4)
m=a2.y
l=A.aP(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.e9(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.aP(a1,j,a3,a4)
if(i===j)return a2
return A.f0(a1,k,i)
case 11:h=a2.x
g=A.as(a1,h,a3,a4)
f=a2.y
e=A.iB(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.eY(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.aP(a1,d,a3,a4)
o=a2.x
n=A.as(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.ea(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.e(A.bC("Attempted to substitute unexpected RTI kind "+a0))}},
aP(a,b,c,d){var s,r,q,p,o=b.length,n=A.dw(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.as(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
iC(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.dw(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.as(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
iB(a,b,c,d){var s,r=b.a,q=A.aP(a,r,c,d),p=b.b,o=A.aP(a,p,c,d),n=b.c,m=A.iC(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.cd()
s.a=q
s.b=o
s.c=m
return s},
m(a,b){a[v.arrayRti]=b
return a},
fp(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.iQ(s)
return a.$S()}return null},
iV(a,b){var s
if(A.eN(b))if(a instanceof A.a7){s=A.fp(a)
if(s!=null)return s}return A.ay(a)},
ay(a){if(a instanceof A.k)return A.M(a)
if(Array.isArray(a))return A.U(a)
return A.ed(J.av(a))},
U(a){var s=a[v.arrayRti],r=t.b
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
M(a){var s=a.$ti
return s!=null?s:A.ed(a)},
ed(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.i9(a,s)},
i9(a,b){var s=a instanceof A.a7?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.hU(v.typeUniverse,s.name)
b.$ccache=r
return r},
iQ(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.du(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
iP(a){return A.at(A.M(a))},
iA(a){var s=a instanceof A.a7?A.fp(a):null
if(s!=null)return s
if(t.R.b(a))return J.fR(a).a
if(Array.isArray(a))return A.U(a)
return A.ay(a)},
at(a){var s=a.r
return s==null?a.r=new A.cn(a):s},
W(a){return A.at(A.du(v.typeUniverse,a,!1))},
i8(a){var s=this
s.b=A.iy(s)
return s.b(a)},
iy(a){var s,r,q,p,o
if(a===t.K)return A.ii
if(A.az(a))return A.im
s=a.w
if(s===6)return A.i6
if(s===1)return A.fh
if(s===7)return A.ic
r=A.ix(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.az)){a.f="$i"+q
if(q==="f")return A.ig
if(a===t.m)return A.ie
return A.il}}else if(s===10){p=A.iM(a.x,a.y)
o=p==null?A.fh:p
return o==null?A.by(o):o}return A.i4},
ix(a){if(a.w===8){if(a===t.p)return A.ff
if(a===t.i||a===t.o)return A.ih
if(a===t.N)return A.ik
if(a===t.y)return A.ee}return null},
i7(a){var s=this,r=A.i3
if(A.az(s))r=A.hZ
else if(s===t.K)r=A.by
else if(A.aR(s)){r=A.i5
if(s===t.a3)r=A.f5
else if(s===t.aD)r=A.f7
else if(s===t.cG)r=A.hW
else if(s===t.ae)r=A.f6
else if(s===t.I)r=A.hX
else if(s===t.aQ)r=A.hY}else if(s===t.p)r=A.E
else if(s===t.N)r=A.V
else if(s===t.y)r=A.eb
else if(s===t.o)r=A.ec
else if(s===t.i)r=A.f4
else if(s===t.m)r=A.dx
s.a=r
return s.a(a)},
i4(a){var s=this
if(a==null)return A.aR(s)
return A.iX(v.typeUniverse,A.iV(a,s),s)},
i6(a){if(a==null)return!0
return this.x.b(a)},
il(a){var s,r=this
if(a==null)return A.aR(r)
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.av(a)[s]},
ig(a){var s,r=this
if(a==null)return A.aR(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.av(a)[s]},
ie(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.k)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
fg(a){if(typeof a=="object"){if(a instanceof A.k)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
i3(a){var s=this
if(a==null){if(A.aR(s))return a}else if(s.b(a))return a
throw A.w(A.fc(a,s),new Error())},
i5(a){var s=this
if(a==null||s.b(a))return a
throw A.w(A.fc(a,s),new Error())},
fc(a,b){return new A.bt("TypeError: "+A.eU(a,A.N(b,null)))},
eU(a,b){return A.bJ(a)+": type '"+A.N(A.iA(a),null)+"' is not a subtype of type '"+b+"'"},
Q(a,b){return new A.bt("TypeError: "+A.eU(a,b))},
ic(a){var s=this
return s.x.b(a)||A.e8(v.typeUniverse,s).b(a)},
ii(a){return a!=null},
by(a){if(a!=null)return a
throw A.w(A.Q(a,"Object"),new Error())},
im(a){return!0},
hZ(a){return a},
fh(a){return!1},
ee(a){return!0===a||!1===a},
eb(a){if(!0===a)return!0
if(!1===a)return!1
throw A.w(A.Q(a,"bool"),new Error())},
hW(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.w(A.Q(a,"bool?"),new Error())},
f4(a){if(typeof a=="number")return a
throw A.w(A.Q(a,"double"),new Error())},
hX(a){if(typeof a=="number")return a
if(a==null)return a
throw A.w(A.Q(a,"double?"),new Error())},
ff(a){return typeof a=="number"&&Math.floor(a)===a},
E(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.w(A.Q(a,"int"),new Error())},
f5(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.w(A.Q(a,"int?"),new Error())},
ih(a){return typeof a=="number"},
ec(a){if(typeof a=="number")return a
throw A.w(A.Q(a,"num"),new Error())},
f6(a){if(typeof a=="number")return a
if(a==null)return a
throw A.w(A.Q(a,"num?"),new Error())},
ik(a){return typeof a=="string"},
V(a){if(typeof a=="string")return a
throw A.w(A.Q(a,"String"),new Error())},
f7(a){if(typeof a=="string")return a
if(a==null)return a
throw A.w(A.Q(a,"String?"),new Error())},
dx(a){if(A.fg(a))return a
throw A.w(A.Q(a,"JSObject"),new Error())},
hY(a){if(a==null)return a
if(A.fg(a))return a
throw A.w(A.Q(a,"JSObject?"),new Error())},
fj(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.N(a[q],b)
return s},
is(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.fj(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.N(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
fd(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.m([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.b.n(a4,"T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.N(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.N(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.N(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.N(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.N(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
N(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.N(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.N(a.x,b)+">"
if(l===8){p=A.iD(a.x)
o=a.y
return o.length>0?p+("<"+A.fj(o,b)+">"):p}if(l===10)return A.is(a,b)
if(l===11)return A.fd(a,b,null)
if(l===12)return A.fd(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
iD(a){var s=A.fw(a)
if(s!=null)return s
return"minified:"+a},
hV(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
hU(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.du(a,b,!1)
else if(typeof m=="number"){s=m
r=A.bw(a,5,"#")
q=A.dw(s)
for(p=0;p<s;++p)q[p]=r
o=A.bv(a,b,q)
n[b]=o
return o}else return m},
hS(a,b){return A.f2(a.tR,b)},
hR(a,b){return A.f2(a.eT,b)},
du(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.f1(a,null,b,!1)
r.set(b,s)
return s},
dv(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.f1(a,b,c,!0)
q.set(c,r)
return r},
hT(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.e9(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
f1(a,b,c,d){return A.hI(A.hC(a,b,c,d))},
ah(a,b){b.a=A.i7
b.b=A.i8
return b},
bw(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.T(null,null)
s.w=b
s.as=c
r=A.ah(a,s)
a.eC.set(c,r)
return r},
f_(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.hP(a,b,r,c)
a.eC.set(r,s)
return s},
hP(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.az(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.aR(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.T(null,null)
q.w=6
q.x=b
q.as=c
return A.ah(a,q)},
eZ(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.hN(a,b,r,c)
a.eC.set(r,s)
return s},
hN(a,b,c,d){var s,r
if(d){s=b.w
if(A.az(b)||b===t.K)return b
else if(s===1)return A.bv(a,"a8",[b])
else if(b===t.P||b===t.T)return t.bc}r=new A.T(null,null)
r.w=7
r.x=b
r.as=c
return A.ah(a,r)},
hQ(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.T(null,null)
s.w=13
s.x=b
s.as=q
r=A.ah(a,s)
a.eC.set(q,r)
return r},
bu(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
hM(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
bv(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.bu(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.T(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.ah(a,r)
a.eC.set(p,q)
return q},
e9(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.bu(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.T(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.ah(a,o)
a.eC.set(q,n)
return n},
f0(a,b,c){var s,r,q="+"+(b+"("+A.bu(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.T(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.ah(a,s)
a.eC.set(q,r)
return r},
eY(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.bu(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.bu(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.hM(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.T(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.ah(a,p)
a.eC.set(r,o)
return o},
ea(a,b,c,d){var s,r=b.as+("<"+A.bu(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.hO(a,b,c,r,d)
a.eC.set(r,s)
return s},
hO(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.dw(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.as(a,b,r,0)
m=A.aP(a,c,r,0)
return A.ea(a,n,m,c!==m)}}l=new A.T(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.ah(a,l)},
hC(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
hI(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.hE(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.eW(a,r,l,k,!1)
else if(q===46)r=A.eW(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.ar(a.u,a.e,k.pop()))
break
case 94:k.push(A.hQ(a.u,k.pop()))
break
case 35:k.push(A.bw(a.u,5,"#"))
break
case 64:k.push(A.bw(a.u,2,"@"))
break
case 126:k.push(A.bw(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.hG(a,k)
break
case 38:A.hF(a,k)
break
case 63:p=a.u
k.push(A.f_(p,A.ar(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.eZ(p,A.ar(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.hD(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.eX(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.hJ(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-2)
break
case 43:n=l.indexOf("(",r)
k.push(l.substring(r,n))
k.push(-4)
k.push(a.p)
a.p=k.length
r=n+1
break
default:throw"Bad character "+q}}}m=k.pop()
return A.ar(a.u,a.e,m)},
hE(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
eW(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.hV(s,o.x)[p]
if(n==null)A.dQ('No "'+p+'" in "'+A.ho(o)+'"')
d.push(A.dv(s,o,n))}else d.push(p)
return m},
hG(a,b){var s,r=a.u,q=A.eV(a,b),p=b.pop()
if(typeof p=="string")b.push(A.bv(r,p,q))
else{s=A.ar(r,a.e,p)
switch(s.w){case 11:b.push(A.ea(r,s,q,a.n))
break
default:b.push(A.e9(r,s,q))
break}}},
hD(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.eV(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.ar(p,a.e,o)
q=new A.cd()
q.a=s
q.b=n
q.c=m
b.push(A.eY(p,r,q))
return
case-4:b.push(A.f0(p,b.pop(),s))
return
default:throw A.e(A.bC("Unexpected state under `()`: "+A.q(o)))}},
hF(a,b){var s=b.pop()
if(0===s){b.push(A.bw(a.u,1,"0&"))
return}if(1===s){b.push(A.bw(a.u,4,"1&"))
return}throw A.e(A.bC("Unexpected extended operation "+A.q(s)))},
eV(a,b){var s=b.splice(a.p)
A.eX(a.u,a.e,s)
a.p=b.pop()
return s},
ar(a,b,c){if(typeof c=="string")return A.bv(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.hH(a,b,c)}else return c},
eX(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.ar(a,b,c[s])},
hJ(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.ar(a,b,c[s])},
hH(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.e(A.bC("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.e(A.bC("Bad index "+c+" for "+b.i(0)))},
iX(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.v(a,b,null,c,null)
r.set(c,s)}return s},
v(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.az(d))return!0
s=b.w
if(s===4)return!0
if(A.az(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.v(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.v(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.v(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.v(a,b.x,c,d,e))return!1
return A.v(a,A.e8(a,b),c,d,e)}if(s===6)return A.v(a,p,c,d,e)&&A.v(a,b.x,c,d,e)
if(q===7){if(A.v(a,b,c,d.x,e))return!0
return A.v(a,b,c,A.e8(a,d),e)}if(q===6)return A.v(a,b,c,p,e)||A.v(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.q)return!0
if(q===12){if(b===t.g)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.v(a,j,c,i,e)||!A.v(a,i,e,j,c))return!1}return A.fe(a,b.x,c,d.x,e)}if(q===11){if(b===t.g)return!0
if(p)return!1
return A.fe(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.id(a,b,c,d,e)}if(o&&q===10)return A.ij(a,b,c,d,e)
return!1},
fe(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.v(a3,a4.x,a5,a6.x,a7))return!1
s=a4.y
r=a6.y
q=s.a
p=r.a
o=q.length
n=p.length
if(o>n)return!1
m=n-o
l=s.b
k=r.b
j=l.length
i=k.length
if(o+j<n+i)return!1
for(h=0;h<o;++h){g=q[h]
if(!A.v(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.v(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.v(a3,k[h],a7,g,a5))return!1}f=s.c
e=r.c
d=f.length
c=e.length
for(b=0,a=0;a<c;a+=3){a0=e[a]
for(;;){if(b>=d)return!1
a1=f[b]
b+=3
if(a0<a1)return!1
a2=f[b-2]
if(a1<a0){if(a2)return!1
continue}g=e[a+1]
if(a2&&!g)return!1
g=f[b-1]
if(!A.v(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
id(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.dv(a,b,r[o])
return A.f3(a,p,null,c,d.y,e)}return A.f3(a,b.y,null,c,d.y,e)},
f3(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.v(a,b[s],d,e[s],f))return!1
return!0},
ij(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.v(a,r[s],c,q[s],e))return!1
return!0},
aR(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.az(a))if(s!==6)r=s===7&&A.aR(a.x)
return r},
az(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
f2(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
dw(a){return a>0?new Array(a):v.typeUniverse.sEA},
T:function T(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
cd:function cd(){this.c=this.b=this.a=null},
cn:function cn(a){this.a=a},
cc:function cc(){},
bt:function bt(a){this.a=a},
hw(){var s,r,q
if(self.scheduleImmediate!=null)return A.iG()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.co(new A.d5(s),1)).observe(r,{childList:true})
return new A.d4(s,r,q)}else if(self.setImmediate!=null)return A.iH()
return A.iI()},
hx(a){self.scheduleImmediate(A.co(new A.d6(t.M.a(a)),0))},
hy(a){self.setImmediate(A.co(new A.d7(t.M.a(a)),0))},
hz(a){A.eR(B.D,t.M.a(a))},
eR(a,b){return A.hL(0,b)},
hL(a,b){var s=new A.ds()
s.ba(a,b)
return s},
fi(a){return new A.c9(new A.y($.t,a.h("y<0>")),a.h("c9<0>"))},
fb(a,b){a.$2(0,null)
b.b=!0
return b.a},
f8(a,b){A.i_(a,b)},
fa(a,b){var s,r,q=b.$ti
q.h("1/?").a(a)
s=a==null?q.c.a(a):a
if(!b.b)b.a.be(s)
else{r=b.a
if(q.h("a8<1>").b(s))r.aE(s)
else r.aF(s)}},
f9(a,b){var s=A.Z(a),r=A.ax(a),q=b.b,p=b.a
if(q)p.a6(new A.R(s,r))
else p.aD(new A.R(s,r))},
i_(a,b){var s,r,q=new A.dy(b),p=new A.dz(b)
if(a instanceof A.y)a.aR(q,p,t.z)
else{s=t.z
if(a instanceof A.y)a.ar(q,p,s)
else{r=new A.y($.t,t._)
r.a=8
r.c=a
r.aR(q,p,s)}}},
fl(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.t
return r.aM(r,t.A.a(new A.dC(s)),t.H,t.p,t.z)},
dV(a){var s
if(t.Q.b(a)){s=a.gV()
if(s!=null)return s}return B.X},
h8(a,b){var s
if(!b.b(null))throw A.e(A.cs(null,"computation","The type parameter is not nullable"))
s=new A.y($.t,b.h("y<0>"))
A.hr(a,new A.cI(null,s,b))
return s},
dc(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.hp()
b.aD(new A.R(new A.X(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.aK(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.R()
b.W(n.a)
A.aq(b,p)
return}b.a^=2
o=b.b
o.S(o,new A.dd(n,b))},
aq(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.n,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.ab(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.aq(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.t
if(h!==i)$.t=i
else h=null
d=d.c
if((d&15)===8)new A.dh(q,e,n).$0()
else if(o){if((d&1)!==0)new A.dg(q,j).$0()}else if((d&2)!==0)new A.df(e,q).$0()
if(h!=null)$.t=h
d=q.c
if(d instanceof A.y){p=q.a.$ti
p=p.h("a8<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.Y(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.dc(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.Y(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
it(a,b){var s=t.C
if(s.b(a))return b.aM(b,s.a(a),t.z,t.K,t.l)
s=t.v
if(s.b(a))return b.aO(b,s.a(a),t.z,t.K)
throw A.e(A.cs(a,"onError",u.c))},
iq(){var s,r
for(s=$.aO;s!=null;s=$.aO){$.bA=null
r=s.b
$.aO=r
if(r==null)$.bz=null
s.a.$0()}},
iz(){$.ef=!0
try{A.iq()}finally{$.bA=null
$.ef=!1
if($.aO!=null)$.er().$1(A.fn())}},
fk(a){var s=new A.ca(a),r=$.bz
if(r==null){$.aO=$.bz=s
if(!$.ef)$.er().$1(A.fn())}else $.bz=r.b=s},
iw(a){var s,r,q,p=$.aO
if(p==null){A.fk(a)
$.bA=$.bz
return}s=new A.ca(a)
r=$.bA
if(r==null){s.b=p
$.aO=$.bA=s}else{q=r.b
s.b=q
$.bA=r.b=s
if(q==null)$.bz=s}},
je(a,b){A.eg(a,"stream",t.K)
return new A.cj(b.h("cj<0>"))},
hr(a,b){var s=$.t
if(s===B.l)return s.aG(s,a,t.M.a(b))
return s.aG(s,a,t.M.a(s.bA(b)))},
iu(a,b){A.iw(new A.dB(a,b))},
iv(a,b){if(B.l!==a)b=a.aT(b,t.H)
A.fk(b)},
d5:function d5(a){this.a=a},
d4:function d4(a,b,c){this.a=a
this.b=b
this.c=c},
d6:function d6(a){this.a=a},
d7:function d7(a){this.a=a},
ds:function ds(){},
dt:function dt(a,b){this.a=a
this.b=b},
c9:function c9(a,b){this.a=a
this.b=!1
this.$ti=b},
dy:function dy(a){this.a=a},
dz:function dz(a){this.a=a},
dC:function dC(a){this.a=a},
R:function R(a,b){this.a=a
this.b=b},
cI:function cI(a,b,c){this.a=a
this.b=b
this.c=c},
ap:function ap(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
y:function y(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
d9:function d9(a,b){this.a=a
this.b=b},
de:function de(a,b){this.a=a
this.b=b},
dd:function dd(a,b){this.a=a
this.b=b},
db:function db(a,b){this.a=a
this.b=b},
da:function da(a,b){this.a=a
this.b=b},
dh:function dh(a,b,c){this.a=a
this.b=b
this.c=c},
di:function di(a,b){this.a=a
this.b=b},
dj:function dj(a){this.a=a},
dg:function dg(a,b){this.a=a
this.b=b},
df:function df(a,b){this.a=a
this.b=b},
ca:function ca(a){this.a=a
this.b=null},
cj:function cj(a){this.$ti=a},
d1:function d1(){},
d3:function d3(a,b,c){this.a=a
this.b=b
this.c=c},
d2:function d2(a,b){this.a=a
this.b=b},
dB:function dB(a,b){this.a=a
this.b=b},
e3(a,b,c){return b.h("@<0>").u(c).h("e1<1,2>").a(A.fq(a,new A.a1(b.h("@<0>").u(c).h("a1<1,2>"))))},
e2(a,b){return new A.a1(a.h("@<0>").u(b).h("a1<1,2>"))},
ha(a,b){var s,r=A.U(a),q=new J.a_(a,a.length,r.h("a_<1>"))
if(q.p()){s=q.d
return s==null?r.c.a(s):s}return null},
e4(a){var s,r
if(A.em(a))return"{...}"
s=new A.aM("")
try{r={}
B.b.n($.O,a)
s.a+="{"
r.a=!0
a.I(0,new A.cQ(r,s))
s.a+="}"}finally{if(0>=$.O.length)return A.a($.O,-1)
$.O.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
i:function i(){},
D:function D(){},
cQ:function cQ(a,b){this.a=a
this.b=b},
ir(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.Z(r)
q=A.dX(String(s),null)
throw A.e(q)}q=A.dA(p)
return q},
dA(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.cf(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.dA(a[s])
return a},
eH(a,b,c){return new A.b3(a,b)},
i1(a){return a.c3()},
hA(a,b){return new A.dl(a,[],A.iL())},
hB(a,b,c){var s,r=new A.aM(""),q=A.hA(r,b)
q.a2(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
cf:function cf(a,b){this.a=a
this.b=b
this.c=null},
cg:function cg(a){this.a=a},
bF:function bF(){},
bH:function bH(){},
b3:function b3(a,b){this.a=a
this.b=b},
bP:function bP(a,b){this.a=a
this.b=b},
cK:function cK(){},
cM:function cM(a){this.b=a},
cL:function cL(a){this.a=a},
dm:function dm(){},
dn:function dn(a,b){this.a=a
this.b=b},
dl:function dl(a,b,c){this.c=a
this.a=b
this.b=c},
el(a){var s=A.eK(a,null)
if(s!=null)return s
throw A.e(A.dX(a,null))},
h4(a,b){a=A.w(a,new Error())
if(a==null)a=A.by(a)
a.stack=b.i(0)
throw a},
cP(a,b,c){var s,r,q
if(a>4294967295)A.dQ(A.cV(a,0,4294967295,"length",null))
s=A.m(new Array(a),c.h("p<0>"))
s.$flags=1
r=s
if(a!==0&&b!=null)for(s=r.length,q=0;q<s;++q)r[q]=b
return r},
cO(a,b){var s=A.m(a.slice(0),b.h("p<0>"))
return s},
hn(a){return new A.aZ(a,A.eG(a,!1,!0,!1,!1,""))},
eP(a,b,c){var s=J.dU(b)
if(!s.p())return a
if(c.length===0){do a+=A.q(s.gt())
while(s.p())}else{a+=A.q(s.gt())
while(s.p())a=a+c+A.q(s.gt())}return a},
hp(){return A.ax(new Error())},
h3(a,b,c){var s,r
for(s=0;s<3;++s){r=a[s]
if(r.b===b)return r}throw A.e(A.cs(b,"name","No enum value with that name"))},
bJ(a){if(typeof a=="number"||A.ee(a)||a==null)return J.aA(a)
if(typeof a=="string")return JSON.stringify(a)
return A.hl(a)},
h5(a,b){A.eg(a,"error",t.K)
A.eg(b,"stackTrace",t.l)
A.h4(a,b)},
bC(a){return new A.bB(a)},
cr(a,b){return new A.X(!1,null,b,a)},
cs(a,b,c){return new A.X(!0,a,b,c)},
eL(a){var s=null
return new A.aL(s,s,!1,s,s,a)},
cV(a,b,c,d,e){return new A.aL(b,c,!0,a,d,"Invalid value")},
eM(a,b,c){if(0>a||a>c)throw A.e(A.cV(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.e(A.cV(b,a,c,"end",null))
return b}return c},
eC(a,b,c,d){return new A.bK(b,!0,a,d,"Index out of range")},
d0(a){return new A.bj(a)},
eT(a){return new A.c5(a)},
aD(a){return new A.bG(a)},
dX(a,b){return new A.cH(a,b)},
hb(a,b,c){var s,r
if(A.em(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.m([],t.s)
B.b.n($.O,a)
try{A.io(a,s)}finally{if(0>=$.O.length)return A.a($.O,-1)
$.O.pop()}r=A.eP(b,t.a.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
eE(a,b,c){var s,r
if(A.em(a))return b+"..."+c
s=new A.aM(b)
B.b.n($.O,a)
try{r=s
r.a=A.eP(r.a,a,", ")}finally{if(0>=$.O.length)return A.a($.O,-1)
$.O.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
io(a,b){var s,r,q,p,o,n,m,l=a.gv(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.p())return
s=A.q(l.gt())
B.b.n(b,s)
k+=s.length+2;++j}if(!l.p()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gt();++j
if(!l.p()){if(j<=4){B.b.n(b,A.q(p))
return}r=A.q(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gt();++j
for(;l.p();p=o,o=n){n=l.gt();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.b.n(b,"...")
return}}q=A.q(p)
r=A.q(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.b.n(b,m)
B.b.n(b,q)
B.b.n(b,r)},
eI(a,b,c){var s
if(B.G===c){s=J.aj(a)
b=J.aj(b)
return A.eQ(A.c3(A.c3($.es(),s),b))}s=J.aj(a)
b=J.aj(b)
c=J.aj(c)
c=A.eQ(A.c3(A.c3(A.c3($.es(),s),b),c))
return c},
al:function al(){},
cb:function cb(){},
n:function n(){},
bB:function bB(a){this.a=a},
a3:function a3(){},
X:function X(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aL:function aL(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bK:function bK(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bj:function bj(a){this.a=a},
c5:function c5(a){this.a=a},
c0:function c0(a){this.a=a},
bG:function bG(a){this.a=a},
bX:function bX(){},
bi:function bi(){},
d8:function d8(a){this.a=a},
cH:function cH(a,b){this.a=a
this.b=b},
d:function d(){},
ac:function ac(a,b,c){this.a=a
this.b=b
this.$ti=c},
x:function x(){},
k:function k(){},
cm:function cm(){},
cY:function cY(){this.b=this.a=0},
aM:function aM(a){this.a=a},
ce:function ce(){},
ci:function ci(){this.b=this.a=0},
hh(a){var s=B.av.m(0,a.toLowerCase())
if(s==null)return null
return new A.z(s,a===a.toUpperCase()?B.c:B.f)},
fY(a,b,c,d,e,f,g,h){return new A.aC(a,h,b,g,c,d,f,e)},
eA(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=null,a7=B.d.b5(B.d.bU(a9),A.hn("\\s+")),a8=A.cP(64,a6,t.w)
if(0>=a7.length)return A.a(a7,0)
s=a7[0].split("/")
for(r=0;r<8;++r){if(!(r<s.length))return A.a(s,r)
q=s[r].split("")
p=q.length
o=(7-r)*8
n=0
m=0
for(;m<p;++m){l=q[m]
k=A.eK(l,a6)
if(k!=null)n+=k
else{B.b.j(a8,o+n,A.hh(l));++n}}}j=a7.length>2?a7[2]:"-"
i=A.m([!1,!1,!1,!1],t.u)
q=t.t
h=A.m([7,0,7,0],q)
for(p=j.split(""),o=p.length,g=t.p,f=b0,m=0;m<p.length;p.length===o||(0,A.cp)(p),++m){l=p[m]
if(l==="-")continue
e=l===l.toUpperCase()
d=e?0:7
c=e?B.c:B.f
b=A.m([],q)
for(a=d*8,a0=0;a0<8;++a0){a1=a+a0
if(!(a1<64))return A.a(a8,a1)
if(J.a6(a8[a1],new A.z(B.j,c)))b.push(a0)}a2=A.ha(b,g)
if(a2==null)continue
a3=new A.z(B.i,c)
a4=l.toUpperCase()
n=a6
if(a4==="K")for(a0=7;a0>a2;--a0){b=a+a0
if(!(b>=0&&b<64))return A.a(a8,b)
if(J.a6(a8[b],a3)){n=a0
break}}else if(a4==="Q")for(a0=0;a0<a2;++a0){b=a+a0
if(!(b<64))return A.a(a8,b)
if(J.a6(a8[b],a3)){n=a0
break}}else{if(0>=a4.length)return A.a(a4,0)
n=a4.charCodeAt(0)-65
f=!0}if(n==null||n<0||n>7)continue
b=e?0:2
a5=b+(n>a2?0:1)
B.b.j(i,a5,!0)
B.b.j(h,a5,n)
if(a2===4)b=n!==0&&n!==7
else b=!0
if(b)f=!0}q=a7.length
p=q>1&&a7[1]==="b"?B.f:B.c
if(q>3&&a7[3]!=="-"){if(3>=q)return A.a(a7,3)
q=a7[3]
if(0>=q.length)return A.a(q,0)
q=(A.el(B.d.aB(q,1))-1)*8+(q.charCodeAt(0)-97)}else q=a6
o=a7.length>4?A.el(a7[4]):0
return A.fY(a8,i,f,q,a7.length>5?A.el(a7[5]):1,o,h,p)},
J:function J(a,b){this.a=a
this.b=b},
be:function be(a,b){this.a=a
this.b=b},
z:function z(a,b){this.a=a
this.b=b},
P:function P(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
aC:function aC(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=null},
cE:function cE(a){this.a=a},
cF:function cF(a){this.a=a},
cC:function cC(){},
cB:function cB(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cD:function cD(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
cA:function cA(a,b,c){this.a=a
this.b=b
this.c=c},
fW(){return!1},
fX(a){var s
switch(a){case B.q:s=2
break
case B.p:s=3
break
case B.i:s=4
break
case B.o:s=5
break
default:s=0
break}return s},
cu(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=b6.a
for(s=0;s<16;++s){r=$.aS()
r.$flags&2&&A.c(r)
r[s]=0
r=$.dS()
r.$flags&2&&A.c(r)
r[s]=8
r=$.dR()
r.$flags&2&&A.c(r)
r[s]=-1}for(q=0,p=0;p<64;++p){o=b5[p]
if(o!==0&&(o&7)===1){s=B.a.k(o,3)*8+(p&7)
n=p>>>3
r=$.aS()
if(!(s<16))return A.a(r,s)
m=r[s]
r.$flags&2&&A.c(r)
r[s]=m+1;++q
r=$.dS()
if(n<r[s]){r.$flags&2&&A.c(r)
r[s]=n}r=$.dR()
if(n>r[s]){r.$flags&2&&A.c(r)
r[s]=n}}}for(l=0,k=0,j=0,i=0,h=0,g=0,f=0,e=!1,p=0;p<64;++p){o=b5[p]
if(o===0)continue
d=B.a.k(o,3)
r=d===0
c=!0
b=r?1:-1
a=p&7
n=p>>>3
a0=r?(7-n)*8+a:n*8+a
switch(o&7){case 1:if(!(a0>=0&&a0<64))return A.a(B.J,a0)
l+=b*(100+B.J[a0])
k+=b*(120+B.am[a0])
if(a>0){m=$.aS()
a1=d*8+a-1
if(!(a1<16))return A.a(m,a1)
a2=m[a1]}else a2=0
if(a<7){m=$.aS()
a1=d*8+a+1
if(!(a1<16))return A.a(m,a1)
a3=m[a1]}else a3=0
if(a2===0&&a3===0){l-=b*12
k-=b*18}a4=((d^1)>>>0)*8
a6=Math.max(0,a-1)
m=Math.min(7,a+1)
for(;;){if(!(a6<=m)){a5=!0
break}a1=a4+a6
if(r){a7=$.dR()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]>n}else{a7=$.dS()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]<n}if(a1){a5=!1
break}++a6}if(a5){a8=r?n:7-n
if(!(a8>=0&&a8<8))return A.a(B.L,a8)
l+=b*B.L[a8]
k+=b*B.ao[a8]}break
case 2:if(r)++g
else ++f;++j
r=$.F().a
if(!(p<r.length))return A.a(r,p)
r=r[p]
m=r.length
a9=0
b0=0
for(;b0<m;++b0){b1=r[b0]
if(!(b1>=0&&b1<64))return A.a(b5,b1)
b2=b5[b1]
if(b2===0||B.a.k(b2,3)!==d)++a9}if(!(a0>=0&&a0<64))return A.a(B.H,a0)
r=B.H[a0]
m=4*(a9-4)
l+=b*(320+r+m)
k+=b*(300+r+m)
break
case 3:if(r){++g;++i}else{++f;++h}++j
a9=A.dW(b5,p,d,4,8)
if(!(a0>=0&&a0<64))return A.a(B.N,a0)
r=b*(330+B.N[a0]+5*(a9-6))
l+=r
k+=r
break
case 4:j+=2
a9=A.dW(b5,p,d,0,4)
r=$.aS()
m=d*8+a
if(!(m<16))return A.a(r,m)
if(r[m]===0){m=((d^1)>>>0)*8+a
if(!(m<16))return A.a(r,m)
b3=r[m]===0?25:12}else b3=0
if(!(a0>=0&&a0<64))return A.a(B.K,a0)
r=a9-7
l+=b*(500+B.K[a0]+b3+2*r)
k+=b*(520+b3+4*r)
e=c
break
case 5:j+=4
a9=A.dW(b5,p,d,0,8)
if(!(a0>=0&&a0<64))return A.a(B.I,a0)
r=B.I[a0]
m=a9-13
l+=b*(900+r+m)
k+=b*(930+r+2*m)
e=c
break
case 6:if(!(a0>=0&&a0<64))return A.a(B.M,a0)
l+=b*(B.M[a0]+A.fV(b5,p,d))
k+=b*B.ai[a0]
break}}for(s=0;s<16;++s){r=$.aS()[s]
if(r>1){b=s<8?1:-1;--r
l-=b*12*r
k-=b*25*r}}if(i>=2){l+=30
k+=50}if(h>=2){l-=30
k-=50}if(j>24)j=24
b4=B.a.q(l*j+k*(24-j),24)
if(q===0&&!e&&g<=1&&f<=1)b4=0
r=b6.e===0
b4+=r?10:-10
return r?b4:-b4},
dW(a,b,c,d,e){var s,r,q,p,o,n,m
for(s=d,r=0;s<e;++s){q=$.F().d
if(!(s<q.length))return A.a(q,s)
q=q[s]
if(!(b<q.length))return A.a(q,b)
q=q[b]
p=q.length
o=0
for(;o<p;++o){n=q[o]
if(!(n>=0&&n<64))return A.a(a,n)
m=a[n]
if(m===0)++r
else{if(B.a.k(m,3)!==c)++r
break}}}return r},
fV(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=b&7,g=b>>>3,f=c===0
if(!(f?g<=1:g>=6))return-20
s=f?1:-1
r=(c<<3|1)>>>0
for(q=Math.max(0,h-1),f=Math.min(7,h+1),p=g+s,o=g+2*s,n=p<8,m=p*8,l=o<8,k=o*8,j=0;q<=f;++q){i=!1
if(p>=0)if(n){i=m+q
if(!(i>=0&&i<64))return A.a(a,i)
i=a[i]===r}if(i)j+=15
else{i=!1
if(o>=0)if(l){i=k+q
if(!(i>=0&&i<64))return A.a(a,i)
i=a[i]===r}j=i?j+7:j-12}}return j},
C:function C(a,b,c,d,e,f){var _=this
_.a=a
_.w=b
_.x=c
_.y=d
_.z=e
_.Q=f},
ae:function ae(a,b,c){this.e=a
this.a=b
this.b=c},
bI:function bI(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aN:function aN(){},
ct:function ct(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.ax=_.at=_.as=_.Q=$
_.ay=0
_.ch=l},
cx:function cx(a){this.a=a},
cy:function cy(a){this.a=a},
cz:function cz(a){this.a=a},
cw:function cw(a,b){this.a=a
this.b=b},
cv:function cv(a){this.a=a},
dH(a,b){return A.iR(a,b)},
iR(a3,a4){var s=0,r=A.fi(t.N),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
var $async$dH=A.fl(function(a5,a6){if(a5===1){o.push(a6)
s=p}for(;;)switch(s){case 0:p=4
n=t.h.a(B.r.bC(a4,null))
m=A.eb(J.H(n,"chess960"))
l=A.eA(A.V(J.H(n,"fen")),m)
k=A.m([],t.V)
for(c=t.N,b=J.fM(t.j.a(J.H(n,"history")),c),a=b.$ti,b=new A.a2(b,b.gl(0),a.h("a2<i.E>")),a=a.h("i.E");b.p();){a0=b.d
j=a0==null?a.a(a0):a0
J.eu(k,A.eA(j,m))}i=k
h=t.L.a(J.H(n,"lv"))
g=h==null?B.b.am(B.ak,new A.dI(n)):new A.C(A.E(J.H(n,"level")),A.E(J.H(h,0)),A.E(J.H(h,1)),A.E(J.H(h,2)),A.ec(J.H(h,3)),A.eb(J.H(h,4)))
f=A.h3(B.ag,A.V(J.H(n,"think")),t.cl)
s=7
return A.f8(a3.a1(l,g,i,A.f5(J.H(n,"maxTimeMs")),f),$async$dH)
case 7:e=a6
if(e==null){k=B.r.ak(A.e3(["move",null],c,t.P),null)
q=k
s=1
break}k=B.r.ak(A.e3(["move",e.a.gaZ(),"score",e.b,"depth",e.c,"nodes",e.d],c,t.K),null)
q=k
s=1
break
p=2
s=6
break
case 4:p=3
a2=o.pop()
d=A.Z(a2)
k=t.N
k=B.r.ak(A.e3(["error",J.aA(d)],k,k),null)
q=k
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.fa(q,r)
case 2:return A.f9(o.at(-1),r)}})
return A.fb($async$dH,r)},
dI:function dI(a){this.a=a},
hK(){var s,r,q,p,o,n=t.S,m=A.m([],n),l=A.m([],n),k=t.B
n=A.m([A.m([],n),A.m([],n)],k)
k=A.m([],k)
s=new Int32Array(1024)
r=new Int32Array(1024)
q=new Int32Array(16)
p=new Int32Array(16)
o=new Int32Array(8)
n=new A.dp(m,l,n,k,s,r,q,p,o,new Int32Array(8))
n.b9()
return n},
eO(a){var s=new Int8Array(64),r=new Int8Array(4),q=new Int8Array(64),p=new Int32Array(2),o=new Int8Array(1024),n=new Int8Array(1024),m=new Int8Array(1024),l=new Int32Array(1024),k=new Int32Array(1024),j=new Int32Array(1024),i=new Int32Array(2048),h=new Int32Array(2048)
s=new A.cW(s,r,q,p,o,n,m,l,k,j,i,h,new Int32Array(34816))
s.b7(a)
return s},
dp:function dp(a,b,c,d,e,f,g,h,i,j){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.Q=_.z=$},
dr:function dr(a,b){this.a=a
this.b=b},
dq:function dq(a){this.a=a},
cW:function cW(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.f=_.e=0
_.r=-1
_.z=_.y=_.x=_.w=0
_.Q=e
_.as=f
_.at=g
_.ax=h
_.ay=i
_.ch=j
_.CW=k
_.cx=l
_.cy=0
_.db=m},
iZ(){var s,r=new Int32Array(524288),q=new Int32Array(524288),p=new Int32Array(524288),o=new Int8Array(524288),n=new Int8Array(524288),m=new Int32Array(272),l=new Int32Array(8192),k=new Int32Array(34816),j=A.cP(1024,0,t.p),i=A.cP(1024,!1,t.y),h=A.dx(v.G.self)
i=new A.dO(new A.ct(B.W,r,q,p,o,n,m,l,k,j,i,A.fo()))
if(typeof i=="function")A.dQ(A.cr("Attempting to rewrap a JS function.",null))
s=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.i0,i)
s[$.ep()]=i
h.onmessage=s},
dO:function dO(a){this.a=a},
dN:function dN(){},
fw(a){return v.mangledGlobalNames[a]},
j2(a){throw A.w(new A.aH("Field '"+a+"' has been assigned during initialization."),new Error())},
B(){throw A.w(A.hg(""),new Error())},
fv(){throw A.w(A.hf(""),new Error())},
i0(a,b,c){t.Z.a(a)
if(A.E(c)>=1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.e_.prototype={}
J.bL.prototype={
J(a,b){return a===b},
gA(a){return A.bf(a)},
i(a){return"Instance of '"+A.bZ(a)+"'"},
gB(a){return A.at(A.ed(this))}}
J.bN.prototype={
i(a){return String(a)},
gA(a){return a?519018:218159},
gB(a){return A.at(t.y)},
$il:1,
$iu:1}
J.aX.prototype={
J(a,b){return null==b},
i(a){return"null"},
gA(a){return 0},
$il:1,
$ix:1}
J.b0.prototype={$ir:1}
J.ab.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.bY.prototype={}
J.af.prototype={}
J.aa.prototype={
i(a){var s=a[$.fy()]
if(s==null)s=a[$.ep()]
if(s==null)return this.b6(a)
return"JavaScript function for "+J.aA(s)},
$iam:1}
J.b_.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.b1.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.p.prototype={
a_(a,b){return new A.a0(a,A.U(a).h("@<1>").u(b).h("a0<1,2>"))},
n(a,b){A.U(a).c.a(b)
a.$flags&1&&A.c(a,29)
a.push(b)},
bz(a,b){var s
A.U(a).h("d<1>").a(b)
a.$flags&1&&A.c(a,"addAll",2)
for(s=b.gv(b);s.p();)a.push(s.gt())},
am(a,b){var s,r,q
A.U(a).h("u(1)").a(b)
s=a.length
for(r=0;r<s;++r){q=a[r]
if(b.$1(q))return q
if(a.length!==s)throw A.e(A.aD(a))}throw A.e(A.eD())},
M(a,b){if(!(b<a.length))return A.a(a,b)
return a[b]},
gbG(a){if(a.length>0)return a[0]
throw A.e(A.eD())},
b4(a,b){var s,r,q,p,o,n=A.U(a)
n.h("b(1,1)?").a(b)
a.$flags&2&&A.c(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.ia()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.a3()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.co(b,2))
if(p>0)this.bs(a,p)},
bs(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
bL(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return A.a(a,s)
if(J.a6(a[s],b))return s}return-1},
gC(a){return a.length===0},
gT(a){return a.length!==0},
i(a){return A.eE(a,"[","]")},
gv(a){return new J.a_(a,a.length,A.U(a).h("a_<1>"))},
gA(a){return A.bf(a)},
gl(a){return a.length},
m(a,b){if(!(b>=0&&b<a.length))throw A.e(A.dD(a,b))
return a[b]},
j(a,b,c){A.U(a).c.a(c)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))throw A.e(A.dD(a,b))
a[b]=c},
$ih:1,
$id:1,
$if:1}
J.bM.prototype={
bV(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.bZ(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.cJ.prototype={}
J.a_.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
p(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.cp(q)
throw A.e(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iI:1}
J.aG.prototype={
aj(a,b){var s
A.ec(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gaq(b)
if(this.gaq(a)===s)return 0
if(this.gaq(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gaq(a){return a===0?1/a<0:a<0},
bH(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.e(A.d0(""+a+".floor()"))},
bR(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.e(A.d0(""+a+".round()"))},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gA(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
E(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
q(a,b){return(a|0)===a?a/b|0:this.bx(a,b)},
bx(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.e(A.d0("Result of truncating division is "+A.q(s)+": "+A.q(a)+" ~/ "+b))},
aQ(a,b){return b>31?0:a<<b>>>0},
k(a,b){var s
if(a>0)s=this.bv(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
bv(a,b){return b>31?0:a>>>b},
gB(a){return A.at(t.o)},
$iS:1,
$ij:1,
$iK:1}
J.aF.prototype={
by(a){return Math.abs(a)},
b3(a){return-a},
gB(a){return A.at(t.p)},
$il:1,
$ib:1}
J.aY.prototype={
gB(a){return A.at(t.i)},
$il:1}
J.a9.prototype={
aS(a,b){return new A.ck(b,a,0)},
b5(a,b){var s
if(typeof b=="string")return A.m(a.split(b),t.s)
else{if(b instanceof A.aZ){s=b.e
s=!(s==null?b.e=b.bj():s)}else s=!1
if(s)return A.m(a.split(b.b),t.s)
else return this.bl(a,b)}},
bl(a,b){var s,r,q,p,o,n,m=A.m([],t.s)
for(s=J.fL(b,a),s=s.gv(s),r=0,q=1;s.p();){p=s.gt()
o=p.gaA()
n=p.gal()
q=n-o
if(q===0&&r===o)continue
B.b.n(m,this.K(a,r,o))
r=n}if(r<a.length||q>0)B.b.n(m,this.aB(a,r))
return m},
K(a,b,c){return a.substring(b,A.eM(b,c,a.length))},
aB(a,b){return this.K(a,b,null)},
bU(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.hd(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.he(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
b2(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.e(B.V)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
bQ(a,b,c){var s=b-a.length
if(s<=0)return a
return this.b2(c,s)+a},
aj(a,b){var s
A.V(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
i(a){return a},
gA(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gB(a){return A.at(t.N)},
gl(a){return a.length},
$il:1,
$iS:1,
$icS:1,
$io:1}
A.ag.prototype={
gv(a){return new A.aT(J.dU(this.gL()),A.M(this).h("aT<1,2>"))},
gl(a){return J.cq(this.gL())},
gC(a){return J.fP(this.gL())},
gT(a){return J.fQ(this.gL())},
M(a,b){return A.M(this).y[1].a(J.fO(this.gL(),b))},
i(a){return J.aA(this.gL())}}
A.aT.prototype={
p(){return this.a.p()},
gt(){return this.$ti.y[1].a(this.a.gt())},
$iI:1}
A.ak.prototype={
gL(){return this.a}}
A.bn.prototype={$ih:1}
A.bm.prototype={
m(a,b){return this.$ti.y[1].a(J.H(this.a,b))},
j(a,b,c){var s=this.$ti
J.et(this.a,b,s.c.a(s.y[1].a(c)))},
$ih:1,
$if:1}
A.a0.prototype={
a_(a,b){return new A.a0(this.a,this.$ti.h("@<1>").u(b).h("a0<1,2>"))},
gL(){return this.a}}
A.aH.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.cX.prototype={}
A.h.prototype={}
A.ao.prototype={
gv(a){var s=this
return new A.a2(s,s.gl(s),A.M(s).h("a2<ao.E>"))},
gC(a){return this.gl(this)===0}}
A.a2.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
p(){var s,r=this,q=r.a,p=J.dF(q),o=p.gl(q)
if(r.b!==o)throw A.e(A.aD(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.M(q,s);++r.c
return!0},
$iI:1}
A.bk.prototype={
gv(a){return new A.bl(J.dU(this.a),this.b,this.$ti.h("bl<1>"))}}
A.bl.prototype={
p(){var s,r
for(s=this.a,r=this.b;s.p();)if(r.$1(s.gt()))return!0
return!1},
gt(){return this.a.gt()},
$iI:1}
A.G.prototype={}
A.bx.prototype={}
A.aE.prototype={
gC(a){return this.gl(this)===0},
i(a){return A.e4(this)},
$iY:1}
A.aU.prototype={
gl(a){return this.b.length},
gbo(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
bB(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
m(a,b){if(!this.bB(b))return null
return this.b[this.a[b]]},
I(a,b){var s,r,q,p
this.$ti.h("~(1,2)").a(b)
s=this.gbo()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])}}
A.aW.prototype={
aa(){var s=this,r=s.$map
if(r==null){r=new A.b2(s.$ti.h("b2<1,2>"))
A.fq(s.a,r)
s.$map=r}return r},
m(a,b){return this.aa().m(0,b)},
I(a,b){this.$ti.h("~(1,2)").a(b)
this.aa().I(0,b)},
gl(a){return this.aa().a}}
A.cT.prototype={
$0(){return B.t.bH(1000*this.a.now())},
$S:1}
A.bh.prototype={}
A.cZ.prototype={
D(a){var s,r,q=this,p=new RegExp(q.a).exec(a)
if(p==null)return null
s=Object.create(null)
r=q.b
if(r!==-1)s.arguments=p[r+1]
r=q.c
if(r!==-1)s.argumentsExpr=p[r+1]
r=q.d
if(r!==-1)s.expr=p[r+1]
r=q.e
if(r!==-1)s.method=p[r+1]
r=q.f
if(r!==-1)s.receiver=p[r+1]
return s}}
A.bd.prototype={
i(a){return"Null check operator used on a null value"}}
A.bO.prototype={
i(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.c6.prototype={
i(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.cR.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.aV.prototype={}
A.bs.prototype={
i(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iad:1}
A.a7.prototype={
i(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.fx(r==null?"unknown":r)+"'"},
$iam:1,
gbY(){return this},
$C:"$1",
$R:1,
$D:null}
A.bD.prototype={$C:"$0",$R:0}
A.bE.prototype={$C:"$2",$R:2}
A.c4.prototype={}
A.c1.prototype={
i(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.fx(s)+"'"}}
A.aB.prototype={
J(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.aB))return!1
return this.$_target===b.$_target&&this.a===b.a},
gA(a){return(A.eo(this.a)^A.bf(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.bZ(this.a)+"'")}}
A.c_.prototype={
i(a){return"RuntimeError: "+this.a}}
A.a1.prototype={
gl(a){return this.a},
gC(a){return this.a===0},
gN(){return new A.an(this,A.M(this).h("an<1>"))},
m(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.bM(b)},
bM(a){var s,r,q=this.d
if(q==null)return null
s=this.bn(q,a)
r=this.ao(s,a)
if(r<0)return null
return s[r].b},
j(a,b,c){var s,r,q,p,o,n,m=this,l=A.M(m)
l.c.a(b)
l.y[1].a(c)
if(typeof b=="string"){s=m.b
m.aC(s==null?m.b=m.ad():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=m.c
m.aC(r==null?m.c=m.ad():r,b,c)}else{q=m.d
if(q==null)q=m.d=m.ad()
p=m.an(b)
o=q[p]
if(o==null)q[p]=[m.ae(b,c)]
else{n=m.ao(o,b)
if(n>=0)o[n].b=c
else o.push(m.ae(b,c))}}},
I(a,b){var s,r,q=this
A.M(q).h("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.e(A.aD(q))
s=s.c}},
aC(a,b,c){var s,r=A.M(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.ae(b,c)
else s.b=c},
ae(a,b){var s=this,r=A.M(s),q=new A.cN(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else s.f=s.f.c=q;++s.a
s.r=s.r+1&1073741823
return q},
an(a){return J.aj(a)&1073741823},
bn(a,b){return a[this.an(b)]},
ao(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.a6(a[r].a,b))return r
return-1},
i(a){return A.e4(this)},
ad(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ie1:1}
A.cN.prototype={}
A.an.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.b6(s,s.r,s.e,this.$ti.h("b6<1>"))}}
A.b6.prototype={
gt(){return this.d},
p(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.e(A.aD(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iI:1}
A.b4.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gv(a){var s=this.a
return new A.b5(s,s.r,s.e,this.$ti.h("b5<1,2>"))}}
A.b5.prototype={
gt(){var s=this.d
s.toString
return s},
p(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.e(A.aD(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.ac(s.a,s.b,r.$ti.h("ac<1,2>"))
r.c=s.c
return!0}},
$iI:1}
A.b2.prototype={
an(a){return A.iJ(a)&1073741823},
ao(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.a6(a[r].a,b))return r
return-1}}
A.dJ.prototype={
$1(a){return this.a(a)},
$S:3}
A.dK.prototype={
$2(a,b){return this.a(a,b)},
$S:8}
A.dL.prototype={
$1(a){return this.a(A.V(a))},
$S:9}
A.aZ.prototype={
i(a){return"RegExp/"+this.a+"/"+this.b.flags},
gbp(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.eG(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
bj(){var s,r=this.a
if(!A.j1(r,"(",0))return!1
s=this.b.unicode?"u":""
return new RegExp("(?:)|"+r,s).exec("").length>1},
aS(a,b){return new A.c7(this,b,0)},
bm(a,b){var s,r=this.gbp()
if(r==null)r=A.by(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.ch(s)},
$icS:1,
$ihm:1}
A.ch.prototype={
gaA(){return this.b.index},
gal(){var s=this.b
return s.index+s[0].length},
$iaI:1,
$ibg:1}
A.c7.prototype={
gv(a){return new A.c8(this.a,this.b,this.c)}}
A.c8.prototype={
gt(){var s=this.d
return s==null?t.x.a(s):s},
p(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.bm(l,s)
if(p!=null){m.d=p
o=p.gal()
if(p.b.index===o){s=!1
if(q.b.unicode){q=m.c
n=q+1
if(n<r){if(!(q>=0&&q<r))return A.a(l,q)
q=l.charCodeAt(q)
if(q>=55296&&q<=56319){if(!(n>=0))return A.a(l,n)
s=l.charCodeAt(n)
s=s>=56320&&s<=57343}}}o=(s?o+1:o)+1}m.c=o
return!0}}m.b=m.d=null
return!1},
$iI:1}
A.c2.prototype={
gal(){return this.a+this.c.length},
$iaI:1,
gaA(){return this.a}}
A.ck.prototype={
gv(a){return new A.cl(this.a,this.b,this.c)}}
A.cl.prototype={
p(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.c2(s,o)
q.c=r===q.c?r+1:r
return!0},
gt(){var s=this.d
s.toString
return s},
$iI:1}
A.aJ.prototype={
gB(a){return B.aC},
$il:1}
A.bb.prototype={}
A.bQ.prototype={
gB(a){return B.aD},
$il:1}
A.aK.prototype={
gl(a){return a.length},
$iL:1}
A.b9.prototype={
m(a,b){A.a5(b,a,a.length)
return a[b]},
j(a,b,c){A.f4(c)
a.$flags&2&&A.c(a)
A.a5(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.ba.prototype={
j(a,b,c){A.E(c)
a.$flags&2&&A.c(a)
A.a5(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.bR.prototype={
gB(a){return B.aE},
$il:1}
A.bS.prototype={
gB(a){return B.aF},
$il:1}
A.bT.prototype={
gB(a){return B.aG},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1}
A.b7.prototype={
gB(a){return B.aH},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1,
$idY:1}
A.b8.prototype={
gB(a){return B.aI},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1,
$idZ:1}
A.bU.prototype={
gB(a){return B.aK},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1}
A.bV.prototype={
gB(a){return B.aL},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1}
A.bc.prototype={
gB(a){return B.aM},
gl(a){return a.length},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1}
A.bW.prototype={
gB(a){return B.aN},
gl(a){return a.length},
m(a,b){A.a5(b,a,a.length)
return a[b]},
$il:1}
A.bo.prototype={}
A.bp.prototype={}
A.bq.prototype={}
A.br.prototype={}
A.T.prototype={
h(a){return A.dv(v.typeUniverse,this,a)},
u(a){return A.hT(v.typeUniverse,this,a)}}
A.cd.prototype={}
A.cn.prototype={
i(a){return A.N(this.a,null)}}
A.cc.prototype={
i(a){return this.a}}
A.bt.prototype={$ia3:1}
A.d5.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:4}
A.d4.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:10}
A.d6.prototype={
$0(){this.a.$0()},
$S:5}
A.d7.prototype={
$0(){this.a.$0()},
$S:5}
A.ds.prototype={
ba(a,b){if(self.setTimeout!=null)self.setTimeout(A.co(new A.dt(this,b),0),a)
else throw A.e(A.d0("`setTimeout()` not found."))}}
A.dt.prototype={
$0(){this.b.$0()},
$S:0}
A.c9.prototype={}
A.dy.prototype={
$1(a){return this.a.$2(0,a)},
$S:11}
A.dz.prototype={
$2(a,b){this.a.$2(1,new A.aV(a,t.l.a(b)))},
$S:12}
A.dC.prototype={
$2(a,b){this.a(A.E(a),b)},
$S:13}
A.R.prototype={
i(a){return A.q(this.a)},
$in:1,
gV(){return this.b}}
A.cI.prototype={
$0(){this.c.a(null)
this.b.bh(null)},
$S:0}
A.ap.prototype={
bP(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.ag(s,t.bG.a(this.d),a.a,t.y,t.K)},
bJ(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.C.b(q))p=l.bt(l,q,m,a.b,o,n,t.l)
else p=l.ag(l,t.v.a(q),m,o,n)
try{o=r.$ti.h("2/").a(p)
return o}catch(s){if(t.b7.b(A.Z(s))){if((r.c&1)!==0)throw A.e(A.cr("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.e(A.cr("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.y.prototype={
ar(a,b,c){var s,r,q,p=this.$ti
p.u(c).h("1/(2)").a(a)
s=$.t
if(s===B.l){if(b!=null&&!t.C.b(b)&&!t.v.b(b))throw A.e(A.cs(b,"onError",u.c))}else{r=p.c
a=s.aO(s,c.h("@<0/>").u(r).h("1(2)").a(a),c.h("0/"),r)
if(b!=null)b=A.it(b,s)}q=new A.y(s,c.h("y<0>"))
r=b==null?1:3
this.a4(new A.ap(q,r,a,b,p.h("@<1>").u(c).h("ap<1,2>")))
return q},
bT(a,b){return this.ar(a,null,b)},
aR(a,b,c){var s,r=this.$ti
r.u(c).h("1/(2)").a(a)
s=new A.y($.t,c.h("y<0>"))
this.a4(new A.ap(s,19,a,b,r.h("@<1>").u(c).h("ap<1,2>")))
return s},
bu(a){this.a=this.a&1|16
this.c=a},
W(a){this.a=a.a&30|this.a&1
this.c=a.c},
a4(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.a4(a)
return}r.W(s)}q=r.b
q.S(q,new A.d9(r,a))}},
aK(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.aK(a)
return}m.W(n)}l.a=m.Y(a)
s=m.b
s.S(s,new A.de(l,m))}},
R(){var s=t.F.a(this.c)
this.c=null
return this.Y(s)},
Y(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
bh(a){var s,r=this,q=r.$ti
q.h("1/").a(a)
if(q.h("a8<1>").b(a))A.dc(a,r,!0)
else{s=r.R()
q.c.a(a)
r.a=8
r.c=a
A.aq(r,s)}},
aF(a){var s,r=this
r.$ti.c.a(a)
s=r.R()
r.a=8
r.c=a
A.aq(r,s)},
bi(a){var s=this.R()
this.W(a)
A.aq(this,s)},
a6(a){var s=this.R()
this.bu(a)
A.aq(this,s)},
be(a){var s=this.$ti
s.h("1/").a(a)
if(s.h("a8<1>").b(a)){this.aE(a)
return}this.bf(a)},
bf(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.S(s,new A.db(r,a))},
aE(a){A.dc(this.$ti.h("a8<1>").a(a),this,!1)
return},
aD(a){var s
this.a^=2
s=this.b
s.S(s,new A.da(this,a))},
$ia8:1}
A.d9.prototype={
$0(){A.aq(this.a,this.b)},
$S:0}
A.de.prototype={
$0(){A.aq(this.b,this.a.a)},
$S:0}
A.dd.prototype={
$0(){A.dc(this.a.a,this.b,!0)},
$S:0}
A.db.prototype={
$0(){this.a.aF(this.b)},
$S:0}
A.da.prototype={
$0(){this.a.a6(this.b)},
$S:0}
A.dh.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.ah(p,t.O.a(q.d),t.z)}catch(o){s=A.Z(o)
r=A.ax(o)
if(k.c&&t.n.a(k.b.a.c).a===s){q=k.a
q.c=t.n.a(k.b.a.c)}else{q=s
p=r
if(p==null)p=A.dV(q)
n=k.a
n.c=new A.R(q,p)
q=n}q.b=!0
return}if(j instanceof A.y&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=t.n.a(j.c)
q.b=!0}return}if(j instanceof A.y){m=k.b.a
l=new A.y(m.b,m.$ti)
j.ar(new A.di(l,m),new A.dj(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.di.prototype={
$1(a){this.a.bi(this.b)},
$S:4}
A.dj.prototype={
$2(a,b){A.by(a)
t.l.a(b)
this.a.a6(new A.R(a,b))},
$S:14}
A.dg.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.ag(l,o.h("2/(1)").a(p.d),m,o.h("2/"),n)}catch(k){s=A.Z(k)
r=A.ax(k)
q=s
p=r
if(p==null)p=A.dV(q)
o=this.a
o.c=new A.R(q,p)
o.b=!0}},
$S:0}
A.df.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=t.n.a(l.a.a.c)
p=l.b
if(p.a.bP(s)&&p.a.e!=null){p.c=p.a.bJ(s)
p.b=!1}}catch(o){r=A.Z(o)
q=A.ax(o)
p=t.n.a(l.a.a.c)
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.dV(p)
m=l.b
m.c=new A.R(p,n)
p=m}p.b=!0}},
$S:0}
A.ca.prototype={}
A.cj.prototype={}
A.d1.prototype={
bS(a){var s,r,q,p,o=this
t.M.a(a)
try{q=o.ah(o,a,t.H)
return q}catch(p){s=A.Z(p)
r=A.ax(p)
o.ab(o,s,r)}},
aT(a,b){return new A.d3(this,this.aN(this,b.h("0()").a(a),b),b)},
bA(a){return new A.d2(this,this.aN(this,t.M.a(a),t.H))},
ab(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.iu(b,c)
return}r=s.gau()
q=r.gc0()
p=$.t
try{$.t=q
s.bI(r,r.gaf(),a,b,c)
$.t=p}catch(m){o=A.Z(m)
n=A.ax(m)
$.t=p
l=b===o?c:n
q.ab(r,o,l)}},
ah(a,b,c){var s,r,q
c.h("0()").a(b)
r=$.t
if(r===a)return b.$0()
s=r
$.t=a
try{r=b.$0()
return r}finally{$.t=s}q=null.gau()
return null.c1(q,q.gaf(),a,b)},
ag(a,b,c,d,e){var s,r,q
d.h("@<0>").u(e).h("1(2)").a(b)
e.a(c)
r=$.t
if(r===a)return b.$1(c)
s=r
$.t=a
try{r=b.$1(c)
return r}finally{$.t=s}q=null.gau()
return null.bI(q,q.gaf(),a,b,c)},
bt(a,b,c,d,e,f,g){var s,r,q
e.h("@<0>").u(f).u(g).h("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.t
if(r===a)return b.$2(c,d)
s=r
$.t=a
try{r=b.$2(c,d)
return r}finally{$.t=s}q=null.gau()
return null.c2(q,q.gaf(),a,b,c,d)},
aN(a,b,c){c.h("0()").a(b)
return b},
aO(a,b,c,d){c.h("@<0>").u(d).h("1(2)").a(b)
return b},
aM(a,b,c,d,e){c.h("@<0>").u(d).u(e).h("1(2,3)").a(b)
return b},
S(a,b){A.iv(a,t.M.a(b))
return},
aG(a,b,c){t.M.a(c)
return A.eR(b,B.l!==a?a.aT(c,t.H):c)}}
A.d3.prototype={
$0(){var s=this.a
return s.ah(s,this.b,this.c)},
$S(){return this.c.h("0()")}}
A.d2.prototype={
$0(){return this.a.bS(this.b)},
$S:0}
A.dB.prototype={
$0(){A.h5(this.a,this.b)},
$S:0}
A.i.prototype={
gv(a){return new A.a2(a,this.gl(a),A.ay(a).h("a2<i.E>"))},
M(a,b){return this.m(a,b)},
gC(a){return this.gl(a)===0},
gT(a){return!this.gC(a)},
a_(a,b){return new A.a0(a,A.ay(a).h("@<i.E>").u(b).h("a0<1,2>"))},
aU(a,b,c,d){var s,r,q=A.ay(a)
q.h("i.E?").a(d)
s=d==null?q.h("i.E").a(d):d
A.eM(b,c,this.gl(a))
for(r=b;r<c;++r)this.j(a,r,s)},
i(a){return A.eE(a,"[","]")}}
A.D.prototype={
I(a,b){var s,r,q,p=A.M(this)
p.h("~(D.K,D.V)").a(b)
for(s=this.gN(),s=s.gv(s),p=p.h("D.V");s.p();){r=s.gt()
q=this.m(0,r)
b.$2(r,q==null?p.a(q):q)}},
gl(a){var s=this.gN()
return s.gl(s)},
gC(a){var s=this.gN()
return s.gC(s)},
i(a){return A.e4(this)},
$iY:1}
A.cQ.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.q(a)
r.a=(r.a+=s)+": "
s=A.q(b)
r.a+=s},
$S:6}
A.cf.prototype={
m(a,b){var s,r=this.b
if(r==null)return this.c.m(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.bq(b):s}},
gl(a){return this.b==null?this.c.a:this.X().length},
gC(a){return this.gl(0)===0},
gN(){if(this.b==null){var s=this.c
return new A.an(s,A.M(s).h("an<1>"))}return new A.cg(this)},
I(a,b){var s,r,q,p,o=this
t.cQ.a(b)
if(o.b==null)return o.c.I(0,b)
s=o.X()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.dA(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.e(A.aD(o))}},
X(){var s=t.L.a(this.c)
if(s==null)s=this.c=A.m(Object.keys(this.a),t.s)
return s},
bq(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.dA(this.a[a])
return this.b[a]=s}}
A.cg.prototype={
gl(a){return this.a.gl(0)},
M(a,b){var s=this.a
if(s.b==null)s=s.gN().M(0,b)
else{s=s.X()
if(!(b<s.length))return A.a(s,b)
s=s[b]}return s},
gv(a){var s=this.a
if(s.b==null){s=s.gN()
s=s.gv(s)}else{s=s.X()
s=new J.a_(s,s.length,A.U(s).h("a_<1>"))}return s}}
A.bF.prototype={}
A.bH.prototype={}
A.b3.prototype={
i(a){var s=A.bJ(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.bP.prototype={
i(a){return"Cyclic error in JSON stringify"}}
A.cK.prototype={
bC(a,b){var s=A.ir(a,this.gbD().a)
return s},
ak(a,b){var s=A.hB(a,this.gbE().b,null)
return s},
gbE(){return B.aa},
gbD(){return B.a9}}
A.cM.prototype={}
A.cL.prototype={}
A.dm.prototype={
b1(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=B.d.K(a,r,q)
r=q+1
o=A.A(92)
s.a+=o
o=A.A(117)
s.a+=o
o=A.A(100)
s.a+=o
o=p>>>8&15
o=A.A(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=A.A(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.A(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=B.d.K(a,r,q)
r=q+1
o=A.A(92)
s.a+=o
switch(p){case 8:o=A.A(98)
s.a+=o
break
case 9:o=A.A(116)
s.a+=o
break
case 10:o=A.A(110)
s.a+=o
break
case 12:o=A.A(102)
s.a+=o
break
case 13:o=A.A(114)
s.a+=o
break
default:o=A.A(117)
s.a+=o
o=A.A(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=A.A(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.A(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=B.d.K(a,r,q)
r=q+1
o=A.A(92)
s.a+=o
o=A.A(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=B.d.K(a,r,m)},
a5(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.e(new A.bP(a,null))}B.b.n(s,a)},
a2(a){var s,r,q,p,o=this
if(o.b0(a))return
o.a5(a)
try{s=o.b.$1(a)
if(!o.b0(s)){q=A.eH(a,null,o.gaI())
throw A.e(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.Z(p)
q=A.eH(a,r,o.gaI())
throw A.e(q)}},
b0(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=B.t.i(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.b1(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.a5(a)
q.bW(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return!0}else if(t.k.b(a)){q.a5(a)
r=q.bX(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
bW(a){var s,r,q=this.c
q.a+="["
s=J.aw(a)
if(s.gT(a)){this.a2(s.m(a,0))
for(r=1;r<s.gl(a);++r){q.a+=","
this.a2(s.m(a,r))}}q.a+="]"},
bX(a){var s,r,q,p,o,n,m=this,l={}
if(a.gC(a)){m.c.a+="{}"
return!0}s=a.gl(a)*2
r=A.cP(s,null,t.X)
q=l.a=0
l.b=!0
a.I(0,new A.dn(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.b1(A.V(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.a2(r[n])}p.a+="}"
return!0}}
A.dn.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.b.j(s,r.a++,a)
B.b.j(s,r.a++,b)},
$S:6}
A.dl.prototype={
gaI(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.al.prototype={
J(a,b){if(b==null)return!1
return b instanceof A.al},
gA(a){return B.a.gA(0)},
aj(a,b){t.d.a(b)
return 0},
i(a){return"0:00:00."+B.d.bQ(B.a.i(0),6,"0")},
$iS:1}
A.cb.prototype={
i(a){return this.a7()},
$icG:1}
A.n.prototype={
gV(){return A.hj(this)}}
A.bB.prototype={
i(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.bJ(s)
return"Assertion failed"}}
A.a3.prototype={}
A.X.prototype={
ga9(){return"Invalid argument"+(!this.a?"(s)":"")},
ga8(){return""},
i(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+p,n=s.ga9()+q+o
if(!s.a)return n
return n+s.ga8()+": "+A.bJ(s.gap())},
gap(){return this.b}}
A.aL.prototype={
gap(){return A.f6(this.b)},
ga9(){return"RangeError"},
ga8(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.q(q):""
else if(q==null)s=": Not greater than or equal to "+A.q(r)
else if(q>r)s=": Not in inclusive range "+A.q(r)+".."+A.q(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.q(r)
return s}}
A.bK.prototype={
gap(){return A.E(this.b)},
ga9(){return"RangeError"},
ga8(){if(A.E(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gl(a){return this.f}}
A.bj.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.c5.prototype={
i(a){return"UnimplementedError: "+this.a}}
A.c0.prototype={
i(a){return"Bad state: "+this.a}}
A.bG.prototype={
i(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.bJ(s)+"."}}
A.bX.prototype={
i(a){return"Out of Memory"},
gV(){return null},
$in:1}
A.bi.prototype={
i(a){return"Stack Overflow"},
gV(){return null},
$in:1}
A.d8.prototype={
i(a){return"Exception: "+this.a}}
A.cH.prototype={
i(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=B.d.K(q,0,75)+"..."
return r+"\n"+q}else return r}}
A.d.prototype={
a_(a,b){return A.fU(this,A.M(this).h("d.E"),b)},
gl(a){var s,r=this.gv(this)
for(s=0;r.p();)++s
return s},
gC(a){return!this.gv(this).p()},
gT(a){return!this.gC(this)},
M(a,b){var s,r=this.gv(this)
for(s=b;r.p();){if(s===0)return r.gt();--s}throw A.e(A.eC(b,b-s,this,"index"))},
i(a){return A.hb(this,"(",")")}}
A.ac.prototype={
i(a){return"MapEntry("+A.q(this.a)+": "+A.q(this.b)+")"}}
A.x.prototype={
gA(a){return A.k.prototype.gA.call(this,0)},
i(a){return"null"}}
A.k.prototype={$ik:1,
J(a,b){return this===b},
gA(a){return A.bf(this)},
i(a){return"Instance of '"+A.bZ(this)+"'"},
gB(a){return A.iP(this)},
toString(){return this.i(this)}}
A.cm.prototype={
i(a){return""},
$iad:1}
A.cY.prototype={
ga0(){var s,r=this.b
if(r==null)r=$.e6.$0()
s=r-this.a
if($.eq()===1000)return s
return B.a.q(s,1000)}}
A.aM.prototype={
gl(a){return this.a.length},
i(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$ihq:1}
A.ce.prototype={
U(a){if(a<=0||a>4294967296)throw A.e(A.eL(u.g+a))
return Math.random()*a>>>0},
aX(){return Math.random()},
$ie7:1}
A.ci.prototype={
b8(a){var s,r,q,p,o,n,m,l=this,k=4294967296
do{s=a>>>0
a=B.a.q(a-s,k)
r=a>>>0
a=B.a.q(a-r,k)
q=(~s>>>0)+(s<<21>>>0)
p=q>>>0
r=(~r>>>0)+((r<<21|s>>>11)>>>0)+B.a.q(q-p,k)>>>0
q=((p^(p>>>24|r<<8))>>>0)*265
s=q>>>0
r=((r^r>>>24)>>>0)*265+B.a.q(q-s,k)>>>0
q=((s^(s>>>14|r<<18))>>>0)*21
s=q>>>0
r=((r^r>>>14)>>>0)*21+B.a.q(q-s,k)>>>0
s=(s^(s>>>28|r<<4))>>>0
r=(r^r>>>28)>>>0
q=(s<<31>>>0)+s
p=q>>>0
o=B.a.q(q-p,k)
q=l.a*1037
n=l.a=q>>>0
m=l.b*1037+B.a.q(q-n,k)>>>0
l.b=m
n=(n^p)>>>0
l.a=n
o=(m^r+((r<<31|s>>>1)>>>0)+o>>>0)>>>0
l.b=o}while(a!==0)
if(o===0&&n===0)l.a=23063
l.F()
l.F()
l.F()
l.F()},
F(){var s=this,r=s.a,q=4294901760*r,p=q>>>0,o=55905*r,n=o>>>0,m=n+p+s.b
r=m>>>0
s.a=r
s.b=B.a.q(o-n+(q-p)+(m-r),4294967296)>>>0},
U(a){var s,r,q,p=this
if(a<=0||a>4294967296)throw A.e(A.eL(u.g+a))
s=a-1
if((a&s)>>>0===0){p.F()
return(p.a&s)>>>0}do{p.F()
r=p.a
q=r%a}while(r-q+a>=4294967296)
return q},
aX(){var s,r=this
r.F()
s=r.a
r.F()
return((s&67108863)*134217728+(r.a&134217727))/9007199254740992},
$ie7:1}
A.J.prototype={
a7(){return"PieceType."+this.b}}
A.be.prototype={
a7(){return"PieceColor."+this.b}}
A.z.prototype={
J(a,b){if(b==null)return!1
return b instanceof A.z&&b.a===this.a&&b.b===this.b},
gA(a){return A.eI(this.a,this.b,B.G)}}
A.P.prototype={
gaZ(){var s,r,q,p=this.a,o="abcdefgh"[B.a.E(p,8)]
p=B.a.q(p,8)
s=this.b
r="abcdefgh"[B.a.E(s,8)]
s=B.a.q(s,8)
q=this.d
if(q==null)q=""
else{q=B.aw.m(0,q)
q.toString}return o+(p+1)+(r+(s+1))+q},
J(a,b){if(b==null)return!1
return b instanceof A.P&&b.a===this.a&&b.b===this.b&&b.d==this.d},
gA(a){return A.eI(this.a,this.b,this.d)},
i(a){return this.gaZ()}}
A.aC.prototype={
gbO(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this,a3=a2.x
if(a3==null){a3=A.m([],t.r)
for(s=a2.br(),r=s.length,q=a2.e,p=a2.d,o=t.p,n=a2.c,m=t.y,l=a2.a,k=t.w,j=0;j<s.length;s.length===r||(0,A.cp)(s),++j){i=s[j]
h=A.cO(l,k)
g=a2.b
f=A.cO(n,m)
e=A.cO(p,o)
d=a2.f
c=a2.r
b=a2.w
a=new A.aC(h,g,f,e,q,d,c,b)
a.bd(i)
g=a2.b
a0=B.b.bL(h,new A.z(B.j,g))
a1=a0<0?null:a0
if(a1!=null)h=a.aV(a1,g===B.c?B.f:B.c)
else h=!1
if(!h)a3.push(i)}a2.x=a3}return a3},
aV(a,b){var s,r,q,p,o,n,m,l,k,j,i=B.a.E(a,8),h=B.a.q(a,8),g=new A.cE(this),f=new A.cF(b),e=h+(b===B.c?-1:1)
if(f.$2(g.$2(i-1,e),B.k)||f.$2(g.$2(i+1,e),B.k))return!0
for(s=0;s<8;++s){r=B.B[s]
if(f.$2(g.$2(i+r[0],h+r[1]),B.q))return!0}for(s=0;s<8;++s){r=B.m[s]
if(f.$2(g.$2(i+r[0],h+r[1]),B.j))return!0}for(e=this.a,q=e.length,s=0;s<8;++s){r=B.m[s]
p=r[0]
o=p!==0&&r[1]!==0
n=i+p
m=r[1]
l=h+m
for(;;){if(!(n>=0&&n<8&&l>=0&&l<8))break
k=l*8+n
if(!(k>=0&&k<q))return A.a(e,k)
j=e[k]
if(j!=null){if(j.b===b){p=j.a
if(p!==B.o)p=p===(o?B.p:B.i)
else p=!0}else p=!1
if(p)return!0
break}n+=p
l+=m}}return!1},
bd(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=null,g=i.a,f=a.a,e=g.length
if(!(f<e))return A.a(g,f)
s=g[f]
s.toString
if(a.f){r=B.a.q(f,8)
q=s.b===B.c?0:2
p=a.r
o=q+(p?0:1)
q=i.d
if(!(o<q.length))return A.a(q,o)
n=r*8
m=n+q[o]
if(!(m>=0&&m<e))return A.a(g,m)
l=g[m]
B.b.j(g,f,h)
B.b.j(g,m,h)
B.b.j(g,n+(p?6:2),s)
e=n+(p?5:3)
if(!(e<g.length))return A.a(g,e)
g[e]=l}else{e=a.d
if(e!=null)e=new A.z(e,s.b)
else e=s
B.b.j(g,a.b,e)
B.b.j(g,f,h)}if(a.e){e=B.a.E(a.b,8)
B.b.j(g,B.a.q(f,8)*8+e,h)}g=s.a
if(g===B.j){k=s.b===B.c?0:2
e=i.c
B.b.j(e,k+1,!1)
B.b.j(e,k,!1)}for(e=i.d,s=a.b,q=i.c,k=0;k<4;++k){if(!(k<e.length))return A.a(e,k)
p=e[k]
j=(k<2?0:7)*8+p
if(f===j||s===j)B.b.j(q,k,!1)}g=g===B.k
i.f=g&&Math.abs(B.a.q(s,8)-B.a.q(f,8))===2?B.a.q(f+s,2):h
i.r=g||a.c!=null?0:i.r+1
g=i.b
if(g===B.f)++i.w
i.b=g===B.c?B.f:B.c
i.x=null},
br(){var s,r,q,p,o,n,m,l,k,j,i=this,h=A.m([],t.r),g=i.b,f=new A.cC()
for(s=i.a,r=0;r<64;++r){if(!(r<s.length))return A.a(s,r)
q=s[r]
if(q==null||q.b!==g)continue
p=B.a.E(r,8)
o=B.a.q(r,8)
n=new A.cB(i,g,h,r)
m=new A.cD(i,p,o,f,n)
switch(q.a.a){case 0:for(l=0;l<8;++l){k=B.m[l]
if(f.$2(p+k[0],o+k[1])){j=k[0]
n.$1((o+k[1])*8+(p+j))}}i.bb(r,h)
break
case 4:for(l=0;l<8;++l){k=B.B[l]
if(f.$2(p+k[0],o+k[1])){j=k[0]
n.$1((o+k[1])*8+(p+j))}}break
case 2:m.$1(B.an)
break
case 3:m.$1(B.at)
break
case 1:m.$1(B.m)
break
case 5:i.bc(r,q,h)
break}}return h},
bc(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
t.G.a(c)
s=B.a.E(a,8)
r=B.a.q(a,8)
q=b.b
p=q===B.c
o=p?1:-1
n=p?1:6
m=new A.cA(p?7:0,c,a)
l=(r+o)*8
k=l+s
j=this.a
if(!(k>=0&&k<j.length))return A.a(j,k)
if(j[k]==null){m.$1(k)
if(r===n){i=(r+2*o)*8+s
if(!(i>=0&&i<j.length))return A.a(j,i)
i=j[i]==null}else i=!1
if(i)m.$1((r+2*o)*8+s)}for(h=0;h<2;++h){g=s+B.n[h]
if(g<0||g>7)continue
f=l+g
if(!(f>=0&&f<j.length))return A.a(j,f)
e=j[f]
if(e!=null&&e.b!==q)m.$2$captured(f,e)
else if(f===this.f)m.$3$captured$ep(f,new A.z(B.k,p?B.f:B.c),!0)}},
bb(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=this
t.G.a(b0)
s=a8.b
r=s===B.c
q=r?0:7
if(B.a.q(a9,8)!==q)return
p=r?B.f:B.c
o=new A.z(B.i,s)
for(s=a8.e,n=t.t,m=a8.a,l=q*8,k=a8.d,j=a8.c,i=0;i<2;++i){h=B.au[i]
g=r?0:2
f=g+(h?0:1)
if(!(f<j.length))return A.a(j,f)
if(!j[f])continue
if(!(f<k.length))return A.a(k,f)
e=l+k[f]
if(!(e>=0&&e<m.length))return A.a(m,e)
if(!J.a6(m[e],o))continue
d=l+(h?6:2)
c=l+(h?5:3)
for(b=Math.min(a9,d),g=Math.max(a9,d),a=[A.m([b,g],n),A.m([Math.min(e,c),Math.max(e,c)],n)],a0=a.length,a1=m.length,a2=!0,a3=0;a3<a0;++a3){a4=a[a3]
a5=a4.length
if(0>=a5)return A.a(a4,0)
a6=a4[0]
if(1>=a5)return A.a(a4,1)
for(;a6<=a4[1];++a6){a5=!1
if(a6!==a9)if(a6!==e){if(!(a6>=0&&a6<a1))return A.a(m,a6)
a5=m[a6]!=null}if(a5)a2=!1}}if(!a2)continue
for(;;){if(!(b<=g)){a7=!0
break}if(a8.aV(b,p)){a7=!1
break}++b}if(!a7)continue
B.b.n(b0,new A.P(a9,s?e:d,null,null,!1,!0,h))}}}
A.cE.prototype={
$2(a,b){var s,r
if(a<0||a>7||b<0||b>7)s=null
else{s=this.a.a
r=b*8+a
if(!(r>=0&&r<s.length))return A.a(s,r)
r=s[r]
s=r}return s},
$S:15}
A.cF.prototype={
$2(a,b){return a!=null&&a.b===this.a&&a.a===b},
$S:16}
A.cC.prototype={
$2(a,b){return a>=0&&a<8&&b>=0&&b<8},
$S:17}
A.cB.prototype={
$1(a){var s,r=this,q=r.a.a
if(!(a>=0&&a<q.length))return A.a(q,a)
s=q[a]
if(s==null||s.b!==r.b)B.b.n(r.c,new A.P(r.d,a,s,null,!1,!1,!1))},
$S:18}
A.cD.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.f.a(a)
for(s=a.length,r=h.d,q=h.a.a,p=h.e,o=h.b,n=h.c,m=0;m<s;++m){l=a[m]
k=o+l[0]
j=n+l[1]
while(r.$2(k,j)){i=j*8+k
p.$1(i)
if(!(i>=0&&i<q.length))return A.a(q,i)
if(q[i]!=null)break
k+=l[0]
j+=l[1]}}},
$S:19}
A.cA.prototype={
$3$captured$ep(a,b,c){var s,r,q,p=this
if(B.a.q(a,8)===p.a)for(s=p.b,r=p.c,q=0;q<4;++q)B.b.n(s,new A.P(r,a,b,B.al[q],!1,!1,!1))
else B.b.n(p.b,new A.P(p.c,a,b,null,c,!1,!1))},
$1(a){return this.$3$captured$ep(a,null,!1)},
$2$captured(a,b){return this.$3$captured$ep(a,b,!1)},
$S:20}
A.C.prototype={}
A.ae.prototype={
a7(){return"ThinkTime."+this.b}}
A.bI.prototype={}
A.aN.prototype={}
A.ct.prototype={
a1(a,b,c,d,e){return this.bF(a,b,t.c.a(c),d,e)},
bF(c6,c7,c8,c9,d0){var s=0,r=A.fi(t.J),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5
var $async$a1=A.fl(function(d1,d2){if(d1===1){o.push(d2)
s=p}for(;;)A:switch(s){case 0:c3={}
c4=c6.gbO()
if(c4.length===0){q=null
s=1
break}n.ch=A.fo()
a0=c7.z
a1=a0>0&&n.a.aX()<a0
n.Q=A.eO(c6)
for(a0=c8.length,a2=0;a2<c8.length;c8.length===a0||(0,A.cp)(c8),++a2){a3=c8[a2]
if(a3===c6||n.Q.cy>900)continue
a4=A.eO(a3)
a5=n.Q
a6=a5.CW
a7=a5.cy
a8=a4.x
a6.$flags&2&&A.c(a6)
if(!(a7>=0&&a7<2048)){q=A.a(a6,a7)
s=1
break A}a6[a7]=a8
a8=a5.cx
a6=a4.y
a8.$flags&2&&A.c(a8)
a8[a7]=a6
a5.cy=a7+1}a0=new A.cY()
$.eq()
a5=$.e6.$0()
a0.a=a5
a0.b=null
n.as=a0
a0=B.t.bR(c7.x*d0.e)
n.at=a0
if(c9!=null&&c9<a0)n.at=A.E(Math.max(50,c9))
n.ax=c7.Q
n.ay=0
B.h.aU(n.r,0,272,0)
for(a0=n.w,a5=a0.$flags|0,a9=0;a9<8192;++a9){a6=B.a.k(a0[a9],3)
a5&2&&A.c(a0)
a0[a9]=a6}b0=n.Q.aw(0)
a0=t.t
m=A.m([],a0)
for(a9=0;a9<b0;++a9){a5=n.Q
a6=a5.db
if(!(a9<34816)){q=A.a(a6,a9)
s=1
break A}b1=a6[a9]
if(a5.aW(b1)){n.Q.O(b1)
J.eu(m,b1)}}a5=t.p
a6=A.e2(a5,a5)
for(a7=m,a8=a7.length,b2=n.a,b3=c7.y,b4=2*b3,b5=b4+1,b6=b3===0,a2=0;a2<a7.length;a7.length===a8||(0,A.cp)(a7),++a2){b1=a7[a2]
a6.j(0,b1,b6?0:b2.U(b5)-b3)}l=a6
m=n.bw(m)
k=null
j=0
i=0
b7=A.e2(a5,a5)
h=1
a6=c7.w
a7=t.H
b3=b3<=0
case 3:a8=h
if(typeof a8!=="number"){q=a8.bZ()
s=1
break}if(!(a8<=a6)){s=4
break}b8={}
b8.a=null
g=-32e3
f=A.e2(a5,a5)
e=!1
p=6
d=0
case 9:a8=d
b5=J.cq(m)
if(typeof a8!=="number"){q=a8.c_()
s=1
break}if(!(a8<b5)){s=10
break}c=J.H(m,d)
n.ac(c)
b=null
if(!b3||J.a6(d,0)){a8=h
if(typeof a8!=="number"){q=a8.P()
s=1
break}b5=g
if(typeof b5!=="number"){q=b5.P()
s=1
break}b=-n.G(a8-1,-32e3,-(b5-b4),1,!0)}else{a8=h
if(typeof a8!=="number"){q=a8.P()
s=1
break}b=-n.G(a8-1,J.dT(g)-1,J.dT(g),1,!0)
a8=b
b5=g
if(typeof a8!=="number"){q=a8.a3()
s=1
break}if(typeof b5!=="number"){q=A.ej(b5)
s=1
break}if(a8>b5){a8=h
if(typeof a8!=="number"){q=a8.P()
s=1
break}b=-n.G(a8-1,-32e3,J.dT(g),1,!0)}}n.Q.O(c)
a8=b
b5=J.H(l,c)
b5.toString
if(typeof a8!=="number"){q=a8.av()
s=1
break}b=a8+b5
J.et(f,c,b)
a8=b
b5=g
if(typeof a8!=="number"){q=a8.a3()
s=1
break}if(typeof b5!=="number"){q=A.ej(b5)
s=1
break}if(a8>b5){g=b
b8.a=c}if(J.a6(d,0))e=!0
s=11
return A.f8(A.h8(B.D,a7),$async$a1)
case 11:if(n.ch.$0()){q=null
s=1
break}a8=h
if(typeof a8!=="number"){q=a8.a3()
s=1
break}if(a8>1&&n.as.ga0()>n.at)throw A.e(new A.aN())
a8=d
if(typeof a8!=="number"){q=a8.av()
s=1
break}d=a8+1
s=9
break
case 10:p=2
s=8
break
case 6:p=5
c5=o.pop()
if(A.Z(c5) instanceof A.aN){for(a5=n.y,a6=n.z;a7=n.Q.z,a7>0;){a=a7-1
a7=B.b.m(a6,a)
a8=n.Q
if(a7)a8.b_()
else a8.O(B.b.m(a5,a))}a5=b8.a
if(a5!=null)a6=k==null||e
else a6=!1
if(a6){k=a5
j=g
i=h}if(k==null)k=J.ev(m)
s=4
break}else throw c5
s=8
break
case 5:s=2
break
case 8:if(n.ch.$0()){q=null
s=1
break}c0=b8.a
if(c0==null)c0=b8.a=J.ev(m)
k=c0
j=g
i=h
b7=f
a8=A.m([c0],a0)
b5=m
b6=A.U(b5)
B.b.bz(a8,new A.bk(b5,b6.h("u(1)").a(new A.cx(b8)),b6.h("bk<1>")))
m=a8
if(J.fK(g)>29e3){s=4
break}if(n.as.ga0()>n.at*0.55){s=4
break}a8=h
if(typeof a8!=="number"){q=a8.av()
s=1
break}h=a8+1
s=3
break
case 4:a5=k
a5.toString
c3.a=a5
if(a1&&b7.a!==0){a0=A.m([],a0)
for(a5=new A.b4(b7,A.M(b7).h("b4<1,2>")).gv(0);a5.p();){c1=a5.d
a6=c1.a
if(a6!==c3.a){a7=c1.b
a8=j
if(typeof a8!=="number"){q=a8.P()
s=1
break A}a8=a7>=a8-250
a7=a8}else a7=!1
if(a7)a0.push(a6)}a5=a0.length
if(a5!==0){a5=b2.U(a5)
if(!(a5>=0&&a5<a0.length)){q=A.a(a0,a5)
s=1
break}c3.a=a0[a5]}}c2=(B.a.k(c3.a,15)&2)!==0?B.b.am(c4,new A.cy(c3)):B.b.am(c4,new A.cz(c3))
q=new A.bI(c2,j,i,n.ay)
s=1
break
case 1:return A.fa(q,r)
case 2:return A.f9(o.at(-1),r)}})
return A.fb($async$a1,r)},
bw(a){var s,r,q,p=this
t.e.a(a)
s=p.Q
s===$&&A.B()
r=s.x&524287
q=p.b[r]===s.y?p.c[r]:0
s=A.cO(a,t.p)
B.b.b4(s,new A.cv(new A.cw(p,q)))
return s},
ac(a){var s,r=this.Q
r===$&&A.B()
s=r.z
if(!r.aW(a))return!1
B.b.j(this.y,s,a)
B.b.j(this.z,s,!1)
return!0},
G(b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=this
if((++b3.ay&2047)===0){s=b3.as
s===$&&A.B()
s=s.ga0()
r=b3.at
r===$&&A.B()
s=s>r||b3.ch.$0()}else s=!1
if(s)throw A.e(new A.aN())
s=b3.Q
s===$&&A.B()
q=b6-b5>1
if(s.w>=100||s.bN())return 0
if(b7>=128)return A.cu(s)
p=-3e4+b7
if(b5<p)b5=p
o=3e4-b7-1
if(b6>o)b6=o
if(b5>=b6)return b5
r=s.d
n=s.e
if(!(n<2))return A.a(r,n)
m=s.ai(r[n],n^1)
if(m)++b4
if(b4<=0){r=b3.ax
r===$&&A.B()
return r?b3.aL(b5,b6,b7,0):A.cu(s)}l=s.x&524287
r=b3.b
if(r[l]===s.y&&b3.f[l]!==0){k=b3.c[l]
if(!q&&b3.e[l]>=b4){j=b3.d[l]
if(j>29e3)j-=b7
if(j<-29e3)j+=b7
i=b3.f[l]
n=!0
if(i!==1)if(!(i===2&&j>=b6))n=i===3&&j<=b5
if(n)return j}}else k=0
if(!q&&!m){h=A.cu(s)
if(b4<=3&&h-120*b4>=b6)return h
if(b8&&b4>=3&&h>=b6&&s.bK(s.e)){g=b4>=6?3:2
B.b.j(b3.z,s.z,!0)
f=s.z
s.aY()
n=s.at
e=s.r
n.$flags&2&&A.c(n)
if(!(f>=0&&f<1024))return A.a(n,f)
n[f]=e
n=s.ax
d=s.w
n.$flags&2&&A.c(n)
n[f]=d
n=s.ay
c=s.x
n.$flags&2&&A.c(n)
n[f]=c
n=s.ch
b=s.y
n.$flags&2&&A.c(n)
n[f]=b
if(e>=0){n=$.F()
e&=7
c=s.x=(c^n.x[e])>>>0
e=s.y=(b^n.y[e])>>>0
n=c}else{e=b
n=c}s.r=-1
s.w=d+1
s.e^=1
d=$.F()
c=d.z
c===$&&A.B()
s.x=(n^c)>>>0
d=d.Q
d===$&&A.B()
s.y=(e^d)>>>0;++s.z
d=-b6
d=b3.G(b4-1-g,d,d+1,b7+1,!1)
s.b_()
if(-d>=b6)return b6}}a=b7*256
a0=s.aw(a)
b3.aP(a,a0,k,b7)
for(n=b4-1,e=b7+1,d=b4>=3,c=!m,b=-b6,f=a,a1=b5,a2=0,a3=-32e3,a4=0;f<a0;++f){a5=b3.aJ(f,a0)
a6=s.Z(a5)===0&&(B.a.k(a5,12)&7)===0
if(!b3.ac(a5))continue;++a4
if(a4===1)a7=-b3.G(n,b,-a1,e,!0)
else{if(d&&a4>3&&a6&&c){a8=a4>10?2:1
if(q)--a8}else a8=0
a9=-a1
b0=a9-1
a7=-b3.G(n-a8,b0,a9,e,!0)
if(a7>a1&&a8>0)a7=-b3.G(n,b0,a9,e,!0)
if(a7>a1&&a7<b6)a7=-b3.G(n,b,a9,e,!0)}s.O(a5)
if(a7>a3){a3=a7
a2=a5}if(a7>a1){if(a7>=b6){if(a6){b1=b7*2
n=b3.r
if(!(b1<272))return A.a(n,b1)
e=n[b1]
if(e!==a5){d=b1+1
n.$flags&2&&A.c(n)
if(!(d<272))return A.a(n,d)
n[d]=e
n[b1]=a5}n=b3.w
e=(s.e*64+(a5&63))*64+(B.a.k(a5,6)&63)
if(!(e<8192))return A.a(n,e)
d=n[e]
n.$flags&2&&A.c(n)
n[e]=d+b4*b4}break}a1=a7}}if(a4===0)return m?p:0
b2=a3>29e3?a3+b7:a3
if(b2<-29e3)b2-=b7
s=s.y
r.$flags&2&&A.c(r)
r[l]=s
s=b3.c
s.$flags&2&&A.c(s)
s[l]=a2
s=b3.d
s.$flags&2&&A.c(s)
s[l]=b2
s=b3.e
s.$flags&2&&A.c(s)
s[l]=b4
s=b3.f
if(a3>=b6)r=2
else r=a3>b5?1:3
s.$flags&2&&A.c(s)
s[l]=r
return a3},
aL(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h=this
if((++h.ay&2047)===0){s=h.as
s===$&&A.B()
s=s.ga0()
r=h.at
r===$&&A.B()
r=s>r
s=r}else s=!1
if(s)throw A.e(new A.aN())
s=h.Q
s===$&&A.B()
q=A.cu(s)
if(q>=b)return q
if(q>a)a=q
if(d>10||c>=128)return a
p=c*256
o=s.az(p,!0)
h.aP(p,o,0,c)
for(r=-b,n=c+1,m=d+1,l=p;l<o;++l){k=h.aJ(l,o)
if((B.a.k(k,12)&7)===0){j=s.Z(k)&7
if(!(j<7))return A.a(B.e,j)
j=q+B.e[j]+200<a}else j=!1
if(j)continue
if(!h.ac(k))continue
i=-h.aL(r,-a,n,m)
s.O(k)
if(i>=b)return i
if(i>a)a=i}return a},
aP(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.Q
c===$&&A.B()
s=a1*2
for(r=d.x,q=r.$flags|0,p=d.w,o=d.r,n=s+1,m=c.db,l=c.a,k=a;k<b;++k){if(!(k<34816))return A.a(m,k)
j=m[k]
if(j===a0)i=1073741824
else{h=c.Z(j)
if(h!==0||(B.a.k(j,12)&7)!==0){g=h&7
if(!(g<7))return A.a(B.e,g)
g=B.e[g]
f=l[j&63]&7
if(!(f<7))return A.a(B.e,f)
f=B.e[f]
e=(B.a.k(j,12)&7)===5?9000:0
i=268435456+g*10-(f/10|0)+e}else{if(!(s<272))return A.a(o,s)
if(j===o[s])i=134217730
else{if(!(n<272))return A.a(o,n)
if(j===o[n])i=134217729
else{g=(c.e*64+(j&63))*64+(B.a.k(j,6)&63)
if(!(g<8192))return A.a(p,g)
i=Math.min(p[g],67108864)}}}}q&2&&A.c(r)
r[k]=i}},
aJ(a,b){var s,r,q,p,o,n,m=this.Q
m===$&&A.B()
s=m.db
for(r=a+1,m=this.x,q=a;r<b;++r){if(!(r<34816))return A.a(m,r)
p=m[r]
if(!(q>=0&&q<34816))return A.a(m,q)
if(p>m[q])q=r}if(q!==a){if(!(a<34816))return A.a(s,a)
o=s[a]
if(!(q>=0&&q<34816))return A.a(s,q)
p=s[q]
s.$flags&2&&A.c(s)
s[a]=p
s[q]=o
n=m[a]
p=m[q]
m.$flags&2&&A.c(m)
m[a]=p
m[q]=n}if(!(a<34816))return A.a(s,a)
return s[a]}}
A.cx.prototype={
$1(a){return A.E(a)!==this.a.a},
$S:21}
A.cy.prototype={
$1(a){t.D.a(a)
return a.f&&a.r===((B.a.k(this.a.a,6)&7)===6)},
$S:7}
A.cz.prototype={
$1(a){var s
t.D.a(a)
s=this.a.a
return a.a===(s&63)&&a.b===(B.a.k(s,6)&63)&&A.fX(a.d)===(B.a.k(s,12)&7)},
$S:7}
A.cw.prototype={
$1(a){var s,r
if(a===this.b)return 16777216
s=this.a.Q
s===$&&A.B()
r=s.Z(a)
if(r===0)s=0
else{s=r&7
if(!(s<7))return A.a(B.e,s)
s=1000+B.e[s]}return s},
$S:22}
A.cv.prototype={
$2(a,b){var s,r
A.E(a)
s=this.a
r=s.$1(A.E(b))
s=s.$1(a)
if(typeof r!=="number")return r.P()
if(typeof s!=="number")return A.ej(s)
return r-s},
$S:23}
A.dI.prototype={
$1(a){return t.Y.a(a).a===this.a.m(0,"level")},
$S:24}
A.dp.prototype={
b9(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
for(s=e.a,r=e.b,q=e.c,p=0;p<64;++p){o=new A.dr(B.a.E(p,8),B.a.q(p,8))
B.b.n(s,o.$1(B.B))
B.b.n(r,o.$1(B.m))
B.b.n(q[0],o.$1(B.af))
B.b.n(q[1],o.$1(B.aj))}for(s=e.d,r=t.t,q=t.S,n=0;n<8;++n){m=B.ah[n]
l=A.m([],q)
for(p=0;p<64;++p){k=A.m([],r)
j=B.a.E(p,8)+m[0]
i=B.a.q(p,8)+m[1]
for(;;){if(!(j>=0&&j<8&&i>=0&&i<8))break
B.b.n(k,i*8+j)
j+=m[0]
i+=m[1]}B.b.n(l,k)}B.b.n(s,l)}h=new A.ci()
h.b8(20261211)
g=new A.dq(h)
for(s=e.e,r=e.f,f=0;f<1024;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}for(s=e.r,r=e.w,f=0;f<16;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}for(s=e.x,r=e.y,f=0;f<8;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}s=A.E(g.$0())
e.z!==$&&A.fv()
e.z=s
s=A.E(g.$0())
e.Q!==$&&A.fv()
e.Q=s}}
A.dr.prototype={
$1(a){var s,r,q,p,o,n,m,l,k
t.f.a(a)
s=A.m([],t.t)
for(r=a.length,q=this.a,p=this.b,o=0;o<r;++o){n=a[o]
m=n[0]
l=q+m
k=!1
if(l>=0)if(l<8){l=p+n[1]
l=l>=0&&l<8}else l=k
else l=k
if(l)s.push((p+n[1])*8+q+m)}return s},
$S:25}
A.dq.prototype={
$0(){var s=this.a
return(s.U(65536)<<16|s.U(65536))>>>0},
$S:1}
A.cW.prototype={
b7(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
for(s=h.a,r=s.$flags|0,q=a.a,p=q.length,o=h.d,n=o.$flags|0,m=0;m<64;++m){if(!(m<p))return A.a(q,m)
l=q[m]
if(l==null)continue
switch(l.a.a){case 5:k=1
break
case 4:k=2
break
case 3:k=3
break
case 2:k=4
break
case 1:k=5
break
case 0:k=6
break
default:k=null}j=l.b===B.c?0:1
r&2&&A.c(s)
s[m]=(k|j<<3)>>>0
if(k===6){n&2&&A.c(o)
o[j]=m}}h.e=a.b===B.c?0:1
s=a.c
r=s.length
if(0>=r)return A.a(s,0)
q=s[0]?1:0
if(1>=r)return A.a(s,1)
p=s[1]?2:0
if(2>=r)return A.a(s,2)
n=s[2]?4:0
if(3>=r)return A.a(s,3)
s=s[3]?8:0
h.f=q|p|n|s
s=a.f
h.r=s==null?-1:s
h.w=a.r
for(s=h.b,r=a.d,q=r.length,p=s.$flags|0,i=0;i<4;++i){if(!(i<q))return A.a(r,i)
n=r[i]
p&2&&A.c(s)
s[i]=n}r=h.c
B.ax.aU(r,0,64,15)
q=o[0]
if(!(q>=0&&q<64))return A.a(r,q)
p=r[q]
r.$flags&2&&A.c(r)
r[q]=(p&4294967292)>>>0
o=o[1]
if(!(o>=0&&o<64))return A.a(r,o)
r[o]=(r[o]&4294967283)>>>0
for(i=0;i<4;++i){q=i<2?0:56
m=q+s[i]
if(!(m>=0&&m<64))return A.a(r,m)
r[m]=(r[m]&~B.a.aQ(1,i))>>>0}h.bk()},
bk(){var s,r,q,p,o,n,m,l,k=this
for(s=k.a,r=0,q=0,p=0;p<64;++p){o=s[p]
if(o!==0){n=$.F()
m=n.e
l=o*64+p
if(!(l>=0&&l<1024))return A.a(m,l)
r^=m[l]
q^=n.f[l]}}s=$.F()
n=s.r
m=k.f
if(!(m>=0&&m<16))return A.a(n,m)
r=(r^n[m])>>>0
q=(q^s.w[m])>>>0
n=k.r
if(n>=0){n&=7
r=(r^s.x[n])>>>0
q=(q^s.y[n])>>>0}if(k.e===1){n=s.z
n===$&&A.B()
r=(r^n)>>>0
s=s.Q
s===$&&A.B()
q=(q^s)>>>0}k.x=r
k.y=q},
aY(){var s=this,r=s.CW,q=s.cy,p=s.x
r.$flags&2&&A.c(r)
if(!(q>=0&&q<2048))return A.a(r,q)
r[q]=p
p=s.cx
r=s.y
p.$flags&2&&A.c(p)
p[q]=r
s.cy=q+1},
bN(){var s,r,q,p,o=this,n=o.cy,m=Math.max(0,n-o.w)
for(s=n-2,n=o.CW,r=o.x,q=o.cx,p=o.y;s>=m;s-=2){if(!(s>=0&&s<2048))return A.a(n,s)
if(n[s]===r&&q[s]===p)return!0}return!1},
ai(a,b){var s,r,q,p,o,n,m,l,k,j,i=this.a,h=b<<3,g=(h|1)>>>0,f=$.F().c,e=b^1
if(!(e<2))return A.a(f,e)
e=f[e]
if(!(a>=0&&a<e.length))return A.a(e,a)
e=e[a]
f=e.length
s=0
for(;s<f;++s){r=e[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===g)return!0}q=(h|2)>>>0
f=$.F().a
if(!(a<f.length))return A.a(f,a)
f=f[a]
e=f.length
s=0
for(;s<e;++s){r=f[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===q)return!0}p=(h|6)>>>0
f=$.F().b
if(!(a<f.length))return A.a(f,a)
f=f[a]
e=f.length
s=0
for(;s<e;++s){r=f[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===p)return!0}o=(h|5)>>>0
n=(h|4)>>>0
m=(h|3)>>>0
for(l=0;l<8;++l){k=l<4?n:m
h=$.F().d
if(!(l<h.length))return A.a(h,l)
h=h[l]
if(!(a<h.length))return A.a(h,a)
h=h[a]
f=h.length
s=0
for(;s<f;++s){r=h[s]
if(!(r>=0&&r<64))return A.a(i,r)
j=i[r]
if(j!==0){if(j===o||j===k)return!0
break}}}return!1},
az(b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=a6.a,a8=a6.db,a9=a6.e,b0=a9^1
for(s=!b2,r=a9===0,q=b1,p=0;p<64;++p){o=a7[p]
if(o===0||B.a.k(o,3)!==a9)continue
n=o&7
switch(n){case 1:m=r?8:-8
l=p>>>3
k=r?1:6
j=r?6:1
i=p+m
if(!(i>=0&&i<64))return A.a(a7,i)
if(a7[i]===0)if(l===j)for(h=p|i<<6,g=a8.$flags|0,f=5;f>=2;--f){if(b2&&f!==5)continue
e=q+1
g&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(h|f<<12|0)>>>0
q=e}else if(s){e=q+1
a8.$flags&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|i<<6|0)>>>0
if(l===k){h=i+m
if(!(h>=0&&h<64))return A.a(a7,h)
h=a7[h]===0}else h=!1
if(h){q=e+1
if(!(e>=0&&e<34816))return A.a(a8,e)
a8[e]=(p|i+m<<6|131072)>>>0}else q=e}h=$.F().c
if(!(a9<2))return A.a(h,a9)
h=h[a9]
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a6.r
c=a8.$flags|0
b=l===j
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1!==0&&B.a.k(a1,3)===b0)if(b)for(a2=p|a0<<6,f=5;f>=2;--f,q=e){e=q+1
c&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(a2|f<<12|0)>>>0}else{e=q+1
c&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}else if(a0===d){e=q+1
c&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|32768)>>>0
q=e}}break
case 2:h=$.F().a
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a8.$flags|0
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1===0?s:B.a.k(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}}break
case 6:h=$.F().b
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a8.$flags|0
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1===0?s:B.a.k(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}}if(s)q=a6.bg(p,q)
break
default:a3=n===3?4:0
a4=n===4?4:8
for(a5=a3;a5<a4;++a5){h=$.F().d
if(!(a5<h.length))return A.a(h,a5)
h=h[a5]
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a8.$flags|0
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1===0){if(s){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}}else{if(B.a.k(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}break}}}}}return q},
aw(a){return this.az(a,!1)},
bg(a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=b.a,a0=b.e,a1=a0^1,a2=a0===0,a3=a2?0:56
if(a4<a3||a4>a3+7)return a5
s=(a0<<3|4)>>>0
for(r=b.b,q=b.db,p=q.$flags|0,o=0;o<2;++o){n=(a2?0:2)+o
if((b.f&B.a.aQ(1,n))>>>0===0)continue
m=a3+r[n]
if(!(m>=0&&m<64))return A.a(a,m)
if(a[m]!==s)continue
l=o===0
k=a3+(l?6:2)
j=a3+(l?5:3)
i=Math.min(a4,k)
h=Math.max(a4,k)
g=i
f=!0
for(;;){if(!(g<=h&&f))break
l=!1
if(g!==a4)if(g!==m){if(!(g>=0&&g<64))return A.a(a,g)
l=a[g]!==0}if(l)f=!1;++g}e=Math.min(m,j)
d=Math.max(m,j)
g=e
for(;;){if(!(g<=d&&f))break
l=!1
if(g!==a4)if(g!==m){if(!(g>=0&&g<64))return A.a(a,g)
l=a[g]!==0}if(l)f=!1;++g}g=i
for(;;){if(!(g<=h&&f))break
if(b.ai(g,a1))f=!1;++g}if(f){c=a5+1
p&2&&A.c(q)
if(!(a5<34816))return A.a(q,a5)
q[a5]=(a4|k<<6|65536)>>>0
a5=c}}return a5},
H(a,b){var s=this,r=s.x,q=$.F(),p=q.e,o=a*64+b
if(!(o>=0&&o<1024))return A.a(p,o)
s.x=(r^p[o])>>>0
s.y=(s.y^q.f[o])>>>0},
Z(a){var s=B.a.k(a,15)
if((s&2)!==0)return 0
return(s&1)!==0?((this.e^1)<<3|1)>>>0:this.a[B.a.k(a,6)&63]},
aW(a0){var s,r,q,p,o,n,m,l,k,j,i=this,h=a0&63,g=B.a.k(a0,6)&63,f=B.a.k(a0,12)&7,e=B.a.k(a0,15),d=i.a,c=d[h],b=i.e,a=i.z
i.aY()
s=i.as
r=i.f
s.$flags&2&&A.c(s)
if(!(a>=0&&a<1024))return A.a(s,a)
s[a]=r
r=i.at
s=i.r
r.$flags&2&&A.c(r)
r[a]=s
s=i.ax
r=i.w
s.$flags&2&&A.c(s)
s[a]=r
r=i.ay
s=i.x
r.$flags&2&&A.c(r)
r[a]=s
s=i.ch
r=i.y
s.$flags&2&&A.c(s)
s[a]=r
if((e&2)!==0){s=b===0
q=s?0:56
p=(g&7)===6
s=s?0:2
r=p?0:1
o=q+i.b[s+r]
n=q+(p?5:3)
if(!(o>=0&&o<64))return A.a(d,o)
m=d[o]
s=i.Q
s.$flags&2&&A.c(s)
s[a]=0
d.$flags&2&&A.c(d)
d[h]=0
d[o]=0
i.H(c,h)
i.H(m,o)
d[g]=c
d[n]=m
i.H(c,g)
i.H(m,n)
s=i.d
s.$flags&2&&A.c(s)
if(!(b<2))return A.a(s,b)
s[b]=g
return i.aH(a0,h,g,c,0,e,b)}l=d[g]
if((e&1)!==0){k=g+(b===0?-8:8)
if(!(k>=0&&k<64))return A.a(d,k)
l=d[k]
d.$flags&2&&A.c(d)
d[k]=0
i.H(l,k)}else if(l!==0)i.H(l,g)
s=i.Q
s.$flags&2&&A.c(s)
s[a]=l
i.H(c,h)
d.$flags&2&&A.c(d)
d[h]=0
j=f!==0?(f|b<<3)>>>0:c
d[g]=j
i.H(j,g)
if((c&7)===6){s=i.d
s.$flags&2&&A.c(s)
if(!(b<2))return A.a(s,b)
s[b]=g}return i.aH(a0,h,g,c,l,e,b)},
aH(a,b,c,d,e,f,g){var s,r,q,p,o,n=this,m=n.x,l=$.F(),k=l.r,j=n.f
if(!(j>=0&&j<16))return A.a(k,j)
m=(m^k[j])>>>0
n.x=m
s=l.w
r=(n.y^s[j])>>>0
n.y=r
q=n.c
if(!(b<64))return A.a(q,b)
p=q[b]
if(!(c<64))return A.a(q,c)
q=n.f=(j&p&q[c])>>>0
k=n.x=(m^k[q])>>>0
q=n.y=(r^s[q])>>>0
m=n.r
if(m>=0){m&=7
k=(k^l.x[m])>>>0
n.x=k
m=(q^l.y[m])>>>0
n.y=m
o=k
k=m
m=o}else{m=k
k=q}j=(f&4)!==0?b+c>>>1:-1
n.r=j
if(j>=0){j&=7
m=n.x=(m^l.x[j])>>>0
j=n.y=(k^l.y[j])>>>0
k=j}n.w=(d&7)===1||e!==0?0:n.w+1
j=n.e^=1
s=l.z
s===$&&A.B()
n.x=(m^s)>>>0
l=l.Q
l===$&&A.B()
n.y=(k^l)>>>0;++n.z
m=n.d
if(!(g<2))return A.a(m,g)
if(n.ai(m[g],j)){n.O(a)
return!1}return!0},
O(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=--d.z;--d.cy
s=a&63
r=B.a.k(a,6)&63
q=B.a.k(a,12)
p=B.a.k(a,15)
o=d.a
n=d.e^=1
if((p&2)!==0){q=n===0
m=q?0:56
l=(r&7)===6
q=q?0:2
k=l?0:1
j=m+d.b[q+k]
i=m+(l?5:3)
h=o[r]
g=o[i]
o.$flags&2&&A.c(o)
o[r]=0
o[i]=0
o[s]=h
if(!(j>=0&&j<64))return A.a(o,j)
o[j]=g
q=d.d
q.$flags&2&&A.c(q)
if(!(n<2))return A.a(q,n)
q[n]=s
n=d.as
if(!(c>=0&&c<1024))return A.a(n,c)
d.f=n[c]
d.r=d.at[c]
d.w=d.ax[c]
d.x=d.ay[c]
d.y=d.ch[c]
return}f=o[r]
q=(q&7)!==0?(n<<3|1)>>>0:f
o.$flags&2&&A.c(o)
o[s]=q
o[r]=0
q=d.Q
if(!(c>=0&&c<1024))return A.a(q,c)
e=q[c]
if((p&1)!==0){q=r+(n===0?-8:8)
if(!(q>=0&&q<64))return A.a(o,q)
o[q]=e}else o[r]=e
if((f&7)===6){q=d.d
q.$flags&2&&A.c(q)
if(!(n<2))return A.a(q,n)
q[n]=s}d.f=d.as[c]
d.r=d.at[c]
d.w=d.ax[c]
d.x=d.ay[c]
d.y=d.ch[c]},
b_(){var s,r=this,q=--r.z;--r.cy
r.e^=1
s=r.at
if(!(q>=0&&q<1024))return A.a(s,q)
r.r=s[q]
r.w=r.ax[q]
r.x=r.ay[q]
r.y=r.ch[q]},
bK(a){var s,r,q,p
for(s=this.a,r=0;r<64;++r){q=s[r]
if(q!==0&&B.a.k(q,3)===a){p=q&7
if(p!==1&&p!==6)return!0}}return!1}}
A.dO.prototype={
$1(a){A.dH(this.a,A.V(A.dx(a).data)).bT(new A.dN(),t.H)},
$S:26}
A.dN.prototype={
$1(a){A.V(a)
return A.dx(v.G.self).postMessage(a)},
$S:27};(function aliases(){var s=J.ab.prototype
s.b6=s.i})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1
s(J,"ia","hc",28)
r(A,"ip","hi",1)
q(A,"iG","hx",2)
q(A,"iH","hy",2)
q(A,"iI","hz",2)
r(A,"fn","iz",0)
q(A,"iL","i1",3)
r(A,"fo","fW",29)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.k,null)
q(A.k,[A.e_,J.bL,A.bh,J.a_,A.d,A.aT,A.n,A.cX,A.a2,A.bl,A.G,A.aE,A.a7,A.cZ,A.cR,A.aV,A.bs,A.D,A.cN,A.b6,A.b5,A.aZ,A.ch,A.c8,A.c2,A.cl,A.T,A.cd,A.cn,A.ds,A.c9,A.R,A.ap,A.y,A.ca,A.cj,A.d1,A.i,A.bF,A.bH,A.dm,A.al,A.cb,A.bX,A.bi,A.d8,A.cH,A.ac,A.x,A.cm,A.cY,A.aM,A.ce,A.ci,A.z,A.P,A.aC,A.C,A.bI,A.aN,A.ct,A.dp,A.cW])
q(J.bL,[J.bN,J.aX,J.b0,J.b_,J.b1,J.aG,J.a9])
q(J.b0,[J.ab,J.p,A.aJ,A.bb])
q(J.ab,[J.bY,J.af,J.aa])
r(J.bM,A.bh)
r(J.cJ,J.p)
q(J.aG,[J.aF,J.aY])
q(A.d,[A.ag,A.h,A.bk,A.c7,A.ck])
q(A.ag,[A.ak,A.bx])
r(A.bn,A.ak)
r(A.bm,A.bx)
r(A.a0,A.bm)
q(A.n,[A.aH,A.a3,A.bO,A.c6,A.c_,A.cc,A.b3,A.bB,A.X,A.bj,A.c5,A.c0,A.bG])
q(A.h,[A.ao,A.an,A.b4])
q(A.aE,[A.aU,A.aW])
q(A.a7,[A.bD,A.bE,A.c4,A.dJ,A.dL,A.d5,A.d4,A.dy,A.di,A.cB,A.cD,A.cA,A.cx,A.cy,A.cz,A.cw,A.dI,A.dr,A.dO,A.dN])
q(A.bD,[A.cT,A.d6,A.d7,A.dt,A.cI,A.d9,A.de,A.dd,A.db,A.da,A.dh,A.dg,A.df,A.d3,A.d2,A.dB,A.dq])
r(A.bd,A.a3)
q(A.c4,[A.c1,A.aB])
q(A.D,[A.a1,A.cf])
r(A.b2,A.a1)
q(A.bE,[A.dK,A.dz,A.dC,A.dj,A.cQ,A.dn,A.cE,A.cF,A.cC,A.cv])
q(A.bb,[A.bQ,A.aK])
q(A.aK,[A.bo,A.bq])
r(A.bp,A.bo)
r(A.b9,A.bp)
r(A.br,A.bq)
r(A.ba,A.br)
q(A.b9,[A.bR,A.bS])
q(A.ba,[A.bT,A.b7,A.b8,A.bU,A.bV,A.bc,A.bW])
r(A.bt,A.cc)
r(A.cg,A.ao)
r(A.bP,A.b3)
r(A.cK,A.bF)
q(A.bH,[A.cM,A.cL])
r(A.dl,A.dm)
q(A.X,[A.aL,A.bK])
q(A.cb,[A.J,A.be,A.ae])
s(A.bx,A.i)
s(A.bo,A.i)
s(A.bp,A.G)
s(A.bq,A.i)
s(A.br,A.G)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{b:"int",j:"double",K:"num",o:"String",u:"bool",x:"Null",f:"List",k:"Object",Y:"Map",r:"JSObject"},mangledNames:{},types:["~()","b()","~(~())","@(@)","x(@)","x()","~(k?,k?)","u(P)","@(@,o)","@(o)","x(~())","~(@)","x(@,ad)","~(b,@)","x(k,ad)","z?(b,b)","u(z?,J)","u(b,b)","~(b)","~(f<f<b>>)","~(b{captured:z?,ep:u})","u(b)","b(b)","b(b,b)","u(C)","f<b>(f<f<b>>)","x(r)","~(o)","b(@,@)","u()"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.hS(v.typeUniverse,JSON.parse('{"aa":"ab","bY":"ab","af":"ab","jb":"aJ","bN":{"u":[],"l":[]},"aX":{"x":[],"l":[]},"b0":{"r":[]},"ab":{"r":[]},"p":{"f":["1"],"h":["1"],"r":[],"d":["1"]},"bM":{"bh":[]},"cJ":{"p":["1"],"f":["1"],"h":["1"],"r":[],"d":["1"]},"a_":{"I":["1"]},"aG":{"j":[],"K":[],"S":["K"]},"aF":{"j":[],"b":[],"K":[],"S":["K"],"l":[]},"aY":{"j":[],"K":[],"S":["K"],"l":[]},"a9":{"o":[],"S":["o"],"cS":[],"l":[]},"ag":{"d":["2"]},"aT":{"I":["2"]},"ak":{"ag":["1","2"],"d":["2"],"d.E":"2"},"bn":{"ak":["1","2"],"ag":["1","2"],"h":["2"],"d":["2"],"d.E":"2"},"bm":{"i":["2"],"f":["2"],"ag":["1","2"],"h":["2"],"d":["2"]},"a0":{"bm":["1","2"],"i":["2"],"f":["2"],"ag":["1","2"],"h":["2"],"d":["2"],"i.E":"2","d.E":"2"},"aH":{"n":[]},"h":{"d":["1"]},"ao":{"h":["1"],"d":["1"]},"a2":{"I":["1"]},"bk":{"d":["1"],"d.E":"1"},"bl":{"I":["1"]},"aE":{"Y":["1","2"]},"aU":{"aE":["1","2"],"Y":["1","2"]},"aW":{"aE":["1","2"],"Y":["1","2"]},"bd":{"a3":[],"n":[]},"bO":{"n":[]},"c6":{"n":[]},"bs":{"ad":[]},"a7":{"am":[]},"bD":{"am":[]},"bE":{"am":[]},"c4":{"am":[]},"c1":{"am":[]},"aB":{"am":[]},"c_":{"n":[]},"a1":{"D":["1","2"],"e1":["1","2"],"Y":["1","2"],"D.K":"1","D.V":"2"},"an":{"h":["1"],"d":["1"],"d.E":"1"},"b6":{"I":["1"]},"b4":{"h":["ac<1,2>"],"d":["ac<1,2>"],"d.E":"ac<1,2>"},"b5":{"I":["ac<1,2>"]},"b2":{"a1":["1","2"],"D":["1","2"],"e1":["1","2"],"Y":["1","2"],"D.K":"1","D.V":"2"},"aZ":{"hm":[],"cS":[]},"ch":{"bg":[],"aI":[]},"c7":{"d":["bg"],"d.E":"bg"},"c8":{"I":["bg"]},"c2":{"aI":[]},"ck":{"d":["aI"],"d.E":"aI"},"cl":{"I":["aI"]},"aJ":{"r":[],"l":[]},"bb":{"r":[]},"bQ":{"r":[],"l":[]},"aK":{"L":["1"],"r":[]},"b9":{"i":["j"],"f":["j"],"L":["j"],"h":["j"],"r":[],"d":["j"],"G":["j"]},"ba":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"]},"bR":{"i":["j"],"f":["j"],"L":["j"],"h":["j"],"r":[],"d":["j"],"G":["j"],"l":[],"i.E":"j"},"bS":{"i":["j"],"f":["j"],"L":["j"],"h":["j"],"r":[],"d":["j"],"G":["j"],"l":[],"i.E":"j"},"bT":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"b7":{"dY":[],"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"b8":{"dZ":[],"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"bU":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"bV":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"bc":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"bW":{"i":["b"],"f":["b"],"L":["b"],"h":["b"],"r":[],"d":["b"],"G":["b"],"l":[],"i.E":"b"},"cc":{"n":[]},"bt":{"a3":[],"n":[]},"R":{"n":[]},"y":{"a8":["1"]},"D":{"Y":["1","2"]},"cf":{"D":["o","@"],"Y":["o","@"],"D.K":"o","D.V":"@"},"cg":{"ao":["o"],"h":["o"],"d":["o"],"d.E":"o","ao.E":"o"},"b3":{"n":[]},"bP":{"n":[]},"j":{"K":[],"S":["K"]},"al":{"S":["al"]},"b":{"K":[],"S":["K"]},"f":{"h":["1"],"d":["1"]},"K":{"S":["K"]},"bg":{"aI":[]},"o":{"S":["o"],"cS":[]},"cb":{"cG":[]},"bB":{"n":[]},"a3":{"n":[]},"X":{"n":[]},"aL":{"n":[]},"bK":{"n":[]},"bj":{"n":[]},"c5":{"n":[]},"c0":{"n":[]},"bG":{"n":[]},"bX":{"n":[]},"bi":{"n":[]},"cm":{"ad":[]},"aM":{"hq":[]},"ce":{"e7":[]},"ci":{"e7":[]},"J":{"cG":[]},"be":{"cG":[]},"ae":{"cG":[]},"dZ":{"f":["b"],"h":["b"],"d":["b"]},"hv":{"f":["b"],"h":["b"],"d":["b"]},"hu":{"f":["b"],"h":["b"],"d":["b"]},"h9":{"f":["b"],"h":["b"],"d":["b"]},"hs":{"f":["b"],"h":["b"],"d":["b"]},"dY":{"f":["b"],"h":["b"],"d":["b"]},"ht":{"f":["b"],"h":["b"],"d":["b"]},"h6":{"f":["j"],"h":["j"],"d":["j"]},"h7":{"f":["j"],"h":["j"],"d":["j"]}}'))
A.hR(v.typeUniverse,JSON.parse('{"bx":2,"aK":1,"bF":2,"bH":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",g:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.au
return{n:s("R"),D:s("P"),U:s("S<@>"),d:s("al"),W:s("h<@>"),Y:s("C"),Q:s("n"),Z:s("am"),a:s("d<@>"),r:s("p<P>"),V:s("p<aC>"),B:s("p<f<f<b>>>"),S:s("p<f<b>>"),s:s("p<o>"),u:s("p<u>"),b:s("p<@>"),t:s("p<b>"),T:s("aX"),m:s("r"),g:s("aa"),E:s("L<@>"),G:s("f<P>"),c:s("f<aC>"),f:s("f<f<b>>"),j:s("f<@>"),e:s("f<b>"),h:s("Y<o,@>"),k:s("Y<@,@>"),P:s("x"),K:s("k"),q:s("jc"),x:s("bg"),l:s("ad"),N:s("o"),cl:s("ae"),R:s("l"),b7:s("a3"),cr:s("af"),_:s("y<@>"),y:s("u"),bG:s("u(k)"),i:s("j"),z:s("@"),O:s("@()"),v:s("@(k)"),C:s("@(k,ad)"),p:s("b"),J:s("bI?"),bc:s("a8<x>?"),aQ:s("r?"),L:s("f<@>?"),X:s("k?"),w:s("z?"),aD:s("o?"),F:s("ap<@,@>?"),cG:s("u?"),I:s("j?"),a3:s("b?"),ae:s("K?"),o:s("K"),H:s("~"),M:s("~()"),cQ:s("~(o,@)"),A:s("~(b,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.a6=J.bL.prototype
B.b=J.p.prototype
B.a=J.aF.prototype
B.t=J.aG.prototype
B.d=J.a9.prototype
B.a7=J.aa.prototype
B.a8=J.b0.prototype
B.h=A.b7.prototype
B.ax=A.b8.prototype
B.O=J.bY.prototype
B.C=J.af.prototype
B.D=new A.al()
B.E=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.P=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.U=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.Q=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.T=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.S=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.R=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.F=function(hooks) { return hooks; }

B.r=new A.cK()
B.V=new A.bX()
B.G=new A.cX()
B.l=new A.d1()
B.W=new A.ce()
B.X=new A.cm()
B.a9=new A.cL(null)
B.aa=new A.cM(null)
B.n=s([-1,1],t.t)
B.u=s([1,1],t.t)
B.af=s([B.n,B.u],t.S)
B.aB=new A.ae(0.5,0,"short")
B.az=new A.ae(1,1,"normal")
B.aA=new A.ae(2.5,2,"long")
B.ag=s([B.aB,B.az,B.aA],A.au("p<ae>"))
B.x=s([0,1],t.t)
B.y=s([0,-1],t.t)
B.z=s([1,0],t.t)
B.A=s([-1,0],t.t)
B.v=s([1,-1],t.t)
B.w=s([-1,-1],t.t)
B.ah=s([B.x,B.y,B.z,B.A,B.u,B.n,B.v,B.w],t.S)
B.ai=s([-50,-40,-30,-20,-20,-30,-40,-50,-30,-20,-10,0,0,-10,-20,-30,-30,-10,20,30,30,20,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,20,30,30,20,-10,-30,-30,-30,0,0,0,0,-30,-30,-50,-30,-30,-30,-30,-30,-30,-50],t.t)
B.m=s([B.z,B.A,B.x,B.y,B.u,B.v,B.n,B.w],t.S)
B.H=s([-50,-40,-30,-30,-30,-30,-40,-50,-40,-20,0,0,0,0,-20,-40,-30,0,10,15,15,10,0,-30,-30,5,15,20,20,15,5,-30,-30,0,15,20,20,15,0,-30,-30,5,10,15,15,10,5,-30,-40,-20,0,5,5,0,-20,-40,-50,-40,-30,-30,-30,-30,-40,-50],t.t)
B.aj=s([B.w,B.v],t.S)
B.I=s([-20,-10,-10,-5,-5,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,5,5,5,0,-10,-5,0,5,5,5,5,0,-5,0,0,5,5,5,5,0,-5,-10,5,5,5,5,5,0,-10,-10,0,5,0,0,0,0,-10,-20,-10,-10,-5,-5,-10,-10,-20],t.t)
B.Z=new A.C(1,1,200,300,0.45,!1)
B.a4=new A.C(2,2,300,120,0.2,!0)
B.a5=new A.C(3,3,500,70,0.1,!0)
B.Y=new A.C(4,3,1000,25,0,!0)
B.a2=new A.C(5,5,1800,8,0,!0)
B.a_=new A.C(6,6,3000,0,0,!0)
B.a1=new A.C(7,8,4000,0,0,!0)
B.a0=new A.C(8,64,6000,0,0,!0)
B.a3=new A.C(9,64,12e3,0,0,!0)
B.ak=s([B.Z,B.a4,B.a5,B.Y,B.a2,B.a_,B.a1,B.a0,B.a3],A.au("p<C>"))
B.J=s([0,0,0,0,0,0,0,0,50,50,50,50,50,50,50,50,10,10,20,30,30,20,10,10,5,5,10,25,25,10,5,5,0,0,0,20,20,0,0,0,5,-5,-10,0,0,-10,-5,5,5,10,10,-20,-20,10,10,5,0,0,0,0,0,0,0,0],t.t)
B.K=s([0,0,0,0,0,0,0,0,5,10,10,10,10,10,10,5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,0,0,0,5,5,0,0,0],t.t)
B.o=new A.J(1,"queen")
B.i=new A.J(2,"rook")
B.p=new A.J(3,"bishop")
B.q=new A.J(4,"knight")
B.al=s([B.o,B.i,B.p,B.q],A.au("p<J>"))
B.am=s([0,0,0,0,0,0,0,0,80,80,80,80,80,80,80,80,50,50,50,50,50,50,50,50,30,30,30,30,30,30,30,30,15,15,15,15,15,15,15,15,5,5,5,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],t.t)
B.aO=s([],t.V)
B.an=s([B.z,B.A,B.x,B.y],t.S)
B.ao=s([0,10,20,35,60,100,150,0],t.t)
B.L=s([0,5,10,15,25,40,60,0],t.t)
B.at=s([B.u,B.v,B.n,B.w],t.S)
B.M=s([-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-20,-30,-30,-40,-40,-30,-30,-20,-10,-20,-20,-20,-20,-20,-20,-10,20,20,0,0,0,0,20,20,20,30,10,0,0,10,30,20],t.t)
B.e=s([0,100,320,330,500,900,0],t.t)
B.au=s([!0,!1],t.u)
B.ab=s([1,2],t.t)
B.ad=s([2,1],t.t)
B.ae=s([2,-1],t.t)
B.ac=s([1,-2],t.t)
B.aq=s([-1,-2],t.t)
B.as=s([-2,-1],t.t)
B.ar=s([-2,1],t.t)
B.ap=s([-1,2],t.t)
B.B=s([B.ab,B.ad,B.ae,B.ac,B.aq,B.as,B.ar,B.ap],t.S)
B.N=s([-20,-10,-10,-10,-10,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,10,10,5,0,-10,-10,5,5,10,10,5,5,-10,-10,0,10,10,10,10,0,-10,-10,10,10,10,10,10,10,-10,-10,5,0,0,0,0,5,-10,-20,-10,-10,-10,-10,-10,-10,-20],t.t)
B.ay={k:0,q:1,r:2,b:3,n:4,p:5}
B.j=new A.J(0,"king")
B.k=new A.J(5,"pawn")
B.av=new A.aU(B.ay,[B.j,B.o,B.i,B.p,B.q,B.k],A.au("aU<o,J>"))
B.aw=new A.aW([B.j,"k",B.o,"q",B.i,"r",B.p,"b",B.q,"n",B.k,"p"],A.au("aW<J,o>"))
B.c=new A.be(0,"white")
B.f=new A.be(1,"black")
B.aC=A.W("j4")
B.aD=A.W("j5")
B.aE=A.W("h6")
B.aF=A.W("h7")
B.aG=A.W("h9")
B.aH=A.W("dY")
B.aI=A.W("dZ")
B.aJ=A.W("k")
B.aK=A.W("hs")
B.aL=A.W("ht")
B.aM=A.W("hu")
B.aN=A.W("hv")})();(function staticFields(){$.dk=null
$.O=A.m([],A.au("p<k>"))
$.eJ=null
$.cU=0
$.e6=A.ip()
$.ey=null
$.ex=null
$.fs=null
$.fm=null
$.fu=null
$.dE=null
$.dM=null
$.ek=null
$.aO=null
$.bz=null
$.bA=null
$.ef=!1
$.t=B.l})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"ja","fy",()=>A.dG("_$dart_dartClosure"))
s($,"j9","ep",()=>A.dG("_$dart_dartClosure_dartJSInterop"))
s($,"jr","fJ",()=>A.m([new J.bM()],A.au("p<bh>")))
s($,"jf","fz",()=>A.a4(A.d_({
toString:function(){return"$receiver$"}})))
s($,"jg","fA",()=>A.a4(A.d_({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"jh","fB",()=>A.a4(A.d_(null)))
s($,"ji","fC",()=>A.a4(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"jl","fF",()=>A.a4(A.d_(void 0)))
s($,"jm","fG",()=>A.a4(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"jk","fE",()=>A.a4(A.eS(null)))
s($,"jj","fD",()=>A.a4(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"jo","fI",()=>A.a4(A.eS(void 0)))
s($,"jn","fH",()=>A.a4(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"jp","er",()=>A.hw())
s($,"jq","es",()=>A.eo(B.aJ))
s($,"jd","eq",()=>{A.hk()
return $.cU})
s($,"j6","aS",()=>A.e5(16))
s($,"j8","dS",()=>A.e5(16))
s($,"j7","dR",()=>A.e5(16))
s($,"js","F",()=>A.hK())})();(function nativeSupport(){!function(){var s=function(a){var m={}
m[a]=1
return Object.keys(hunkHelpers.convertToFastObject(m))[0]}
v.getIsolateTag=function(a){return s("___dart_"+a+v.isolateTag)}
var r="___dart_isolate_tags_"
var q=Object[r]||(Object[r]=Object.create(null))
var p="_ZxYxX"
for(var o=0;;o++){var n=s(p+"_"+o+"_")
if(!(n in q)){q[n]=1
v.isolateTag=n
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.aJ,SharedArrayBuffer:A.aJ,ArrayBufferView:A.bb,DataView:A.bQ,Float32Array:A.bR,Float64Array:A.bS,Int16Array:A.bT,Int32Array:A.b7,Int8Array:A.b8,Uint16Array:A.bU,Uint32Array:A.bV,Uint8ClampedArray:A.bc,CanvasPixelArray:A.bc,Uint8Array:A.bW})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.aK.$nativeSuperclassTag="ArrayBufferView"
A.bo.$nativeSuperclassTag="ArrayBufferView"
A.bp.$nativeSuperclassTag="ArrayBufferView"
A.b9.$nativeSuperclassTag="ArrayBufferView"
A.bq.$nativeSuperclassTag="ArrayBufferView"
A.br.$nativeSuperclassTag="ArrayBufferView"
A.ba.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$1$1=function(a){return this(a)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$6=function(a,b,c,d,e,f){return this(a,b,c,d,e,f)}
Function.prototype.$1$0=function(){return this()}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var s=document.scripts
function onLoad(b){for(var q=0;q<s.length;++q){s[q].removeEventListener("load",onLoad,false)}a(b.target)}for(var r=0;r<s.length;++r){s[r].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var s=A.iZ
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()
//# sourceMappingURL=engine_worker.js.map
