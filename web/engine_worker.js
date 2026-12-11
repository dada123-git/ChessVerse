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
if(a[b]!==s){A.j_(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.m(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.ec(b)
return new s(c,this)}:function(){if(s===null)s=A.ec(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.ec(a).prototype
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
ei(a,b,c,d){return{i:a,p:b,e:c,x:d}},
ed(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.ef==null){A.iQ()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.e(A.eO("Return interceptor for "+A.r(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.dh
if(o==null)o=$.dh=A.dD(n)
p=q[o]}if(p!=null)return p
p=A.iV(a)
if(p!=null)return p
if(typeof a=="function")return B.a7
s=Object.getPrototypeOf(a)
if(s==null)return B.O
if(s===Object.prototype)return B.O
if(typeof q=="function"){o=$.dh
if(o==null)o=$.dh=A.dD(n)
Object.defineProperty(q,o,{value:B.D,enumerable:false,writable:true,configurable:true})
return B.D}return B.D},
h8(a,b){var s=t.U
return J.fK(s.a(a),s.a(b))},
eA(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
h9(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.eA(r))break;++b}return b},
ha(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.eA(q))break}return b},
au(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aD.prototype
return J.aY.prototype}if(typeof a=="string")return J.a8.prototype
if(a==null)return J.aX.prototype
if(typeof a=="boolean")return J.bK.prototype
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a9.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ed(a)},
dC(a){if(typeof a=="string")return J.a8.prototype
if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a9.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ed(a)},
av(a){if(a==null)return a
if(Array.isArray(a))return J.p.prototype
if(typeof a!="object"){if(typeof a=="function")return J.a9.prototype
if(typeof a=="symbol")return J.b1.prototype
if(typeof a=="bigint")return J.b_.prototype
return a}if(a instanceof A.k)return a
return J.ed(a)},
fn(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aD.prototype
return J.aY.prototype}if(a==null)return a
if(!(a instanceof A.k))return J.ad.prototype
return a},
iK(a){if(typeof a=="number")return J.aE.prototype
if(typeof a=="string")return J.a8.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.ad.prototype
return a},
iL(a){if(typeof a=="string")return J.a8.prototype
if(a==null)return a
if(!(a instanceof A.k))return J.ad.prototype
return a},
a5(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.au(a).J(a,b)},
dQ(a){if(typeof a=="number")return-a
return J.fn(a).b3(a)},
ah(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.iT(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.dC(a).m(a,b)},
fG(a,b,c){return J.av(a).j(a,b,c)},
fH(a){if(typeof a==="number")return Math.abs(a)
return J.fn(a).by(a)},
eo(a,b){return J.av(a).n(a,b)},
fI(a,b){return J.iL(a).aS(a,b)},
fJ(a,b){return J.av(a).a0(a,b)},
fK(a,b){return J.iK(a).aj(a,b)},
fL(a,b){return J.av(a).M(a,b)},
ep(a){return J.av(a).gbG(a)},
ai(a){return J.au(a).gv(a)},
fM(a){return J.dC(a).gC(a)},
fN(a){return J.av(a).gT(a)},
dR(a){return J.av(a).gB(a)},
cn(a){return J.dC(a).gl(a)},
fO(a){return J.au(a).gA(a)},
az(a){return J.au(a).i(a)},
bI:function bI(){},
bK:function bK(){},
aX:function aX(){},
b0:function b0(){},
aa:function aa(){},
bV:function bV(){},
ad:function ad(){},
a9:function a9(){},
b_:function b_(){},
b1:function b1(){},
p:function p(a){this.$ti=a},
bJ:function bJ(){},
cG:function cG(a){this.$ti=a},
Z:function Z(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aE:function aE(){},
aD:function aD(){},
aY:function aY(){},
a8:function a8(){}},A={dX:function dX(){},
fR(a,b,c){if(t.W.b(a))return new A.bl(a,b.h("@<0>").u(c).h("bl<1,2>"))
return new A.aj(a,b.h("@<0>").u(c).h("aj<1,2>"))},
hc(a){return new A.aF("Field '"+a+"' has not been initialized.")},
hb(a){return new A.aF("Field '"+a+"' has already been initialized.")},
c0(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
eL(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eb(a,b,c){return a},
eh(a){var s,r
for(s=$.K.length,r=0;r<s;++r)if(a===$.K[r])return!0
return!1},
ey(){return new A.bY("No element")},
ae:function ae(){},
aR:function aR(a,b){this.a=a
this.$ti=b},
aj:function aj(a,b){this.a=a
this.$ti=b},
bl:function bl(a,b){this.a=a
this.$ti=b},
bk:function bk(){},
a_:function a_(a,b){this.a=a
this.$ti=b},
aF:function aF(a){this.a=a},
cU:function cU(){},
h:function h(){},
an:function an(){},
a1:function a1(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
bi:function bi(a,b,c){this.a=a
this.b=b
this.$ti=c},
bj:function bj(a,b,c){this.a=a
this.b=b
this.$ti=c},
F:function F(){},
bv:function bv(){},
ft(a){var s=A.fs(a)
if(s!=null)return s
return"minified:"+a},
iT(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.E.b(a)},
r(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.az(a)
return s},
bd(a){var s,r=$.eE
if(r==null)r=$.eE=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
eF(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
if(3>=r.length)return A.a(r,3)
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
bW(a){var s,r,q,p
if(a instanceof A.k)return A.J(A.ax(a),null)
s=J.au(a)
if(s===B.a6||s===B.a8||t.cr.b(a)){r=B.E(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.J(A.ax(a),null)},
hi(a){var s,r,q
if(typeof a=="number"||A.e9(a))return J.az(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.a6)return a.i(0)
s=$.fF()
for(r=0;r<1;++r){q=s[r].bV(a)
if(q!=null)return q}return"Instance of '"+A.bW(a)+"'"},
hf(){return Date.now()},
hh(){var s,r
if($.cR!==0)return
$.cR=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.cR=1e6
$.e2=new A.cQ(r)},
A(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.k(s,10)|55296)>>>0,s&1023|56320)}throw A.e(A.cS(a,0,1114111,null,null))},
hg(a){var s=a.$thrownJsError
if(s==null)return null
return A.aw(s)},
ee(a){throw A.e(A.iC(a))},
a(a,b){if(a==null)J.cn(a)
throw A.e(A.dA(a,b))},
dA(a,b){var s,r="index"
if(!A.fb(b))return new A.W(!0,b,r,null)
s=J.cn(a)
if(b<0||b>=s)return A.ex(b,s,a,r)
return new A.aJ(null,null,!0,b,r,"Value not in range")},
iC(a){return new A.W(!0,a,null,null)},
e(a){return A.w(a,new Error())},
w(a,b){var s
if(a==null)a=new A.a2()
b.dartException=a
s=A.j0
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
j0(){return J.az(this.dartException)},
dN(a,b){throw A.w(a,b==null?new Error():b)},
c(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.dN(A.i_(a,b,c),s)},
i_(a,b,c){var s,r,q,p,o,n,m,l,k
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
return new A.bh("'"+s+"': Cannot "+o+" "+l+k+n)},
cm(a){throw A.e(A.aS(a))},
a3(a){var s,r,q,p,o,n
a=A.iY(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.m([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.cW(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
cX(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
eN(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
dY(a,b){var s=b==null,r=s?null:b.method
return new A.bL(a,r,s?null:b.receiver)},
Y(a){var s
if(a==null)return new A.cO(a)
if(a instanceof A.aV){s=a.a
return A.ag(a,s==null?A.bw(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.ag(a,a.dartException)
return A.iB(a)},
ag(a,b){if(t.Q.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
iB(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.k(r,16)&8191)===10)switch(q){case 438:return A.ag(a,A.dY(A.r(s)+" (Error "+q+")",null))
case 445:case 5007:A.r(s)
return A.ag(a,new A.bb())}}if(a instanceof TypeError){p=$.fv()
o=$.fw()
n=$.fx()
m=$.fy()
l=$.fB()
k=$.fC()
j=$.fA()
$.fz()
i=$.fE()
h=$.fD()
g=p.D(s)
if(g!=null)return A.ag(a,A.dY(A.U(s),g))
else{g=o.D(s)
if(g!=null){g.method="call"
return A.ag(a,A.dY(A.U(s),g))}else if(n.D(s)!=null||m.D(s)!=null||l.D(s)!=null||k.D(s)!=null||j.D(s)!=null||m.D(s)!=null||i.D(s)!=null||h.D(s)!=null){A.U(s)
return A.ag(a,new A.bb())}}return A.ag(a,new A.c3(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.bg()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.ag(a,new A.W(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.bg()
return a},
aw(a){var s
if(a instanceof A.aV)return a.b
if(a==null)return new A.bq(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.bq(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
ej(a){if(a==null)return J.ai(a)
if(typeof a=="object")return A.bd(a)
return J.ai(a)},
iG(a){if(typeof a=="number")return B.t.gv(a)
if(a instanceof A.ck)return A.bd(a)
return A.ej(a)},
fm(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
i8(a,b,c,d,e,f){t.Z.a(a)
switch(A.O(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.e(new A.d5("Unsupported number of arguments for wrapped closure"))},
cl(a,b){var s=a.$identity
if(!!s)return s
s=A.iH(a,b)
a.$identity=s
return s},
iH(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.i8)},
h_(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.bZ().constructor.prototype):Object.create(new A.aA(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.ev(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.fW(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.ev(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
fW(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.e("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.fP)}throw A.e("Error in functionType of tearoff")},
fX(a,b,c,d){var s=A.et
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
ev(a,b,c,d){if(c)return A.fZ(a,b,d)
return A.fX(b.length,d,a,b)},
fY(a,b,c,d){var s=A.et,r=A.fQ
switch(b?-1:a){case 0:throw A.e(new A.bX("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
fZ(a,b,c){var s,r
if($.er==null)$.er=A.eq("interceptor")
if($.es==null)$.es=A.eq("receiver")
s=b.length
r=A.fY(s,c,a,b)
return r},
ec(a){return A.h_(a)},
fP(a,b){return A.ds(v.typeUniverse,A.ax(a.a),b)},
et(a){return a.a},
fQ(a){return a.b},
eq(a){var s,r,q,p=new A.aA("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.e(A.co("Field name "+a+" not found.",null))},
dD(a){return v.getIsolateTag(a)},
iV(a){var s,r,q,p,o,n=A.U($.fo.$1(a)),m=$.dB[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dJ[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.f4($.fi.$2(a,n))
if(q!=null){m=$.dB[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.dJ[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.dM(s)
$.dB[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.dJ[n]=s
return s}if(p==="-"){o=A.dM(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.fp(a,s)
if(p==="*")throw A.e(A.eO(n))
if(v.leafTags[n]===true){o=A.dM(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.fp(a,s)},
fp(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.ei(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
dM(a){return J.ei(a,!1,null,!!a.$iI)},
iX(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.dM(s)
else return J.ei(s,c,null,null)},
iQ(){if(!0===$.ef)return
$.ef=!0
A.iR()},
iR(){var s,r,q,p,o,n,m,l
$.dB=Object.create(null)
$.dJ=Object.create(null)
A.iP()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.fq.$1(o)
if(n!=null){m=A.iX(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
iP(){var s,r,q,p,o,n,m=B.P()
m=A.aO(B.Q,A.aO(B.R,A.aO(B.F,A.aO(B.F,A.aO(B.S,A.aO(B.T,A.aO(B.U(B.E),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.fo=new A.dG(p)
$.fi=new A.dH(o)
$.fq=new A.dI(n)},
aO(a,b){return a(b)||b},
iJ(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
eB(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.e(A.dU("Illegal RegExp pattern ("+String(o)+")",a))},
iZ(a,b,c){var s=a.indexOf(b,c)
return s>=0},
iY(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
aC:function aC(){},
aT:function aT(a,b,c){this.a=a
this.b=b
this.$ti=c},
aW:function aW(a,b){this.a=a
this.$ti=b},
cQ:function cQ(a){this.a=a},
bf:function bf(){},
cW:function cW(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bb:function bb(){},
bL:function bL(a,b,c){this.a=a
this.b=b
this.c=c},
c3:function c3(a){this.a=a},
cO:function cO(a){this.a=a},
aV:function aV(a,b){this.a=a
this.b=b},
bq:function bq(a){this.a=a
this.b=null},
a6:function a6(){},
bB:function bB(){},
bC:function bC(){},
c1:function c1(){},
bZ:function bZ(){},
aA:function aA(a,b){this.a=a
this.b=b},
bX:function bX(a){this.a=a},
a0:function a0(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
cK:function cK(a,b){this.a=a
this.b=b
this.c=null},
am:function am(a,b){this.a=a
this.$ti=b},
b4:function b4(a,b,c,d){var _=this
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
dG:function dG(a){this.a=a},
dH:function dH(a){this.a=a},
dI:function dI(a){this.a=a},
aZ:function aZ(a,b){var _=this
_.a=a
_.b=b
_.e=_.c=null},
ce:function ce(a){this.b=a},
c4:function c4(a,b,c){this.a=a
this.b=b
this.c=c},
c5:function c5(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
c_:function c_(a,b){this.a=a
this.c=b},
ch:function ch(a,b,c){this.a=a
this.b=b
this.c=c},
ci:function ci(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
e1(a){return new Int8Array(a)},
a4(a,b,c){if(a>>>0!==a||a>=c)throw A.e(A.dA(b,a))},
aH:function aH(){},
b9:function b9(){},
bN:function bN(){},
aI:function aI(){},
b7:function b7(){},
b8:function b8(){},
bO:function bO(){},
bP:function bP(){},
bQ:function bQ(){},
b5:function b5(){},
b6:function b6(){},
bR:function bR(){},
bS:function bS(){},
ba:function ba(){},
bT:function bT(){},
bm:function bm(){},
bn:function bn(){},
bo:function bo(){},
bp:function bp(){},
e4(a,b){var s=b.c
return s==null?b.c=A.bt(a,"a7",[b.x]):s},
eI(a){var s=a.w
if(s===6||s===7)return A.eI(a.x)
return s===11||s===12},
hl(a){return a.as},
at(a){return A.dr(v.typeUniverse,a,!1)},
ar(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.ar(a1,s,a3,a4)
if(r===s)return a2
return A.eV(a1,r,!0)
case 7:s=a2.x
r=A.ar(a1,s,a3,a4)
if(r===s)return a2
return A.eU(a1,r,!0)
case 8:q=a2.y
p=A.aN(a1,q,a3,a4)
if(p===q)return a2
return A.bt(a1,a2.x,p)
case 9:o=a2.x
n=A.ar(a1,o,a3,a4)
m=a2.y
l=A.aN(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.e5(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.aN(a1,j,a3,a4)
if(i===j)return a2
return A.eW(a1,k,i)
case 11:h=a2.x
g=A.ar(a1,h,a3,a4)
f=a2.y
e=A.iy(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.eT(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.aN(a1,d,a3,a4)
o=a2.x
n=A.ar(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.e6(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.e(A.bA("Attempted to substitute unexpected RTI kind "+a0))}},
aN(a,b,c,d){var s,r,q,p,o=b.length,n=A.dt(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.ar(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
iz(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.dt(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.ar(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
iy(a,b,c,d){var s,r=b.a,q=A.aN(a,r,c,d),p=b.b,o=A.aN(a,p,c,d),n=b.c,m=A.iz(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.ca()
s.a=q
s.b=o
s.c=m
return s},
m(a,b){a[v.arrayRti]=b
return a},
fl(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.iN(s)
return a.$S()}return null},
iS(a,b){var s
if(A.eI(b))if(a instanceof A.a6){s=A.fl(a)
if(s!=null)return s}return A.ax(a)},
ax(a){if(a instanceof A.k)return A.P(a)
if(Array.isArray(a))return A.T(a)
return A.e8(J.au(a))},
T(a){var s=a[v.arrayRti],r=t.b
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
P(a){var s=a.$ti
return s!=null?s:A.e8(a)},
e8(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.i6(a,s)},
i6(a,b){var s=a instanceof A.a6?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.hR(v.typeUniverse,s.name)
b.$ccache=r
return r},
iN(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.dr(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
iM(a){return A.as(A.P(a))},
ix(a){var s=a instanceof A.a6?A.fl(a):null
if(s!=null)return s
if(t.R.b(a))return J.fO(a).a
if(Array.isArray(a))return A.T(a)
return A.ax(a)},
as(a){var s=a.r
return s==null?a.r=new A.ck(a):s},
V(a){return A.as(A.dr(v.typeUniverse,a,!1))},
i5(a){var s=this
s.b=A.iv(s)
return s.b(a)},
iv(a){var s,r,q,p,o
if(a===t.K)return A.ie
if(A.ay(a))return A.ij
s=a.w
if(s===6)return A.i3
if(s===1)return A.fd
if(s===7)return A.i9
r=A.iu(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.ay)){a.f="$i"+q
if(q==="f")return A.ic
if(a===t.m)return A.ib
return A.ii}}else if(s===10){p=A.iJ(a.x,a.y)
o=p==null?A.fd:p
return o==null?A.bw(o):o}return A.i1},
iu(a){if(a.w===8){if(a===t.p)return A.fb
if(a===t.i||a===t.o)return A.id
if(a===t.N)return A.ih
if(a===t.y)return A.e9}return null},
i4(a){var s=this,r=A.i0
if(A.ay(s))r=A.hW
else if(s===t.K)r=A.bw
else if(A.aP(s)){r=A.i2
if(s===t.a3)r=A.f1
else if(s===t.aD)r=A.f4
else if(s===t.cG)r=A.hT
else if(s===t.ae)r=A.f3
else if(s===t.I)r=A.hU
else if(s===t.aQ)r=A.hV}else if(s===t.p)r=A.O
else if(s===t.N)r=A.U
else if(s===t.y)r=A.f_
else if(s===t.o)r=A.f2
else if(s===t.i)r=A.f0
else if(s===t.m)r=A.du
s.a=r
return s.a(a)},
i1(a){var s=this
if(a==null)return A.aP(s)
return A.iU(v.typeUniverse,A.iS(a,s),s)},
i3(a){if(a==null)return!0
return this.x.b(a)},
ii(a){var s,r=this
if(a==null)return A.aP(r)
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.au(a)[s]},
ic(a){var s,r=this
if(a==null)return A.aP(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.k)return!!a[s]
return!!J.au(a)[s]},
ib(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.k)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
fc(a){if(typeof a=="object"){if(a instanceof A.k)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
i0(a){var s=this
if(a==null){if(A.aP(s))return a}else if(s.b(a))return a
throw A.w(A.f8(a,s),new Error())},
i2(a){var s=this
if(a==null||s.b(a))return a
throw A.w(A.f8(a,s),new Error())},
f8(a,b){return new A.br("TypeError: "+A.eP(a,A.J(b,null)))},
eP(a,b){return A.bG(a)+": type '"+A.J(A.ix(a),null)+"' is not a subtype of type '"+b+"'"},
N(a,b){return new A.br("TypeError: "+A.eP(a,b))},
i9(a){var s=this
return s.x.b(a)||A.e4(v.typeUniverse,s).b(a)},
ie(a){return a!=null},
bw(a){if(a!=null)return a
throw A.w(A.N(a,"Object"),new Error())},
ij(a){return!0},
hW(a){return a},
fd(a){return!1},
e9(a){return!0===a||!1===a},
f_(a){if(!0===a)return!0
if(!1===a)return!1
throw A.w(A.N(a,"bool"),new Error())},
hT(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.w(A.N(a,"bool?"),new Error())},
f0(a){if(typeof a=="number")return a
throw A.w(A.N(a,"double"),new Error())},
hU(a){if(typeof a=="number")return a
if(a==null)return a
throw A.w(A.N(a,"double?"),new Error())},
fb(a){return typeof a=="number"&&Math.floor(a)===a},
O(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.w(A.N(a,"int"),new Error())},
f1(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.w(A.N(a,"int?"),new Error())},
id(a){return typeof a=="number"},
f2(a){if(typeof a=="number")return a
throw A.w(A.N(a,"num"),new Error())},
f3(a){if(typeof a=="number")return a
if(a==null)return a
throw A.w(A.N(a,"num?"),new Error())},
ih(a){return typeof a=="string"},
U(a){if(typeof a=="string")return a
throw A.w(A.N(a,"String"),new Error())},
f4(a){if(typeof a=="string")return a
if(a==null)return a
throw A.w(A.N(a,"String?"),new Error())},
du(a){if(A.fc(a))return a
throw A.w(A.N(a,"JSObject"),new Error())},
hV(a){if(a==null)return a
if(A.fc(a))return a
throw A.w(A.N(a,"JSObject?"),new Error())},
ff(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.J(a[q],b)
return s},
ip(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.ff(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.J(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
f9(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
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
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.J(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.J(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.J(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.J(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.J(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
J(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.J(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.J(a.x,b)+">"
if(l===8){p=A.iA(a.x)
o=a.y
return o.length>0?p+("<"+A.ff(o,b)+">"):p}if(l===10)return A.ip(a,b)
if(l===11)return A.f9(a,b,null)
if(l===12)return A.f9(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
iA(a){var s=A.fs(a)
if(s!=null)return s
return"minified:"+a},
hS(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
hR(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.dr(a,b,!1)
else if(typeof m=="number"){s=m
r=A.bu(a,5,"#")
q=A.dt(s)
for(p=0;p<s;++p)q[p]=r
o=A.bt(a,b,q)
n[b]=o
return o}else return m},
hP(a,b){return A.eY(a.tR,b)},
hO(a,b){return A.eY(a.eT,b)},
dr(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.eX(a,null,b,!1)
r.set(b,s)
return s},
ds(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.eX(a,b,c,!0)
q.set(c,r)
return r},
hQ(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.e5(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
eX(a,b,c,d){return A.hF(A.hz(a,b,c,d))},
af(a,b){b.a=A.i4
b.b=A.i5
return b},
bu(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.S(null,null)
s.w=b
s.as=c
r=A.af(a,s)
a.eC.set(c,r)
return r},
eV(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.hM(a,b,r,c)
a.eC.set(r,s)
return s},
hM(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.ay(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.aP(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.S(null,null)
q.w=6
q.x=b
q.as=c
return A.af(a,q)},
eU(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.hK(a,b,r,c)
a.eC.set(r,s)
return s},
hK(a,b,c,d){var s,r
if(d){s=b.w
if(A.ay(b)||b===t.K)return b
else if(s===1)return A.bt(a,"a7",[b])
else if(b===t.P||b===t.T)return t.bc}r=new A.S(null,null)
r.w=7
r.x=b
r.as=c
return A.af(a,r)},
hN(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.S(null,null)
s.w=13
s.x=b
s.as=q
r=A.af(a,s)
a.eC.set(q,r)
return r},
bs(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
hJ(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
bt(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.bs(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.S(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.af(a,r)
a.eC.set(p,q)
return q},
e5(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.bs(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.S(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.af(a,o)
a.eC.set(q,n)
return n},
eW(a,b,c){var s,r,q="+"+(b+"("+A.bs(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.S(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.af(a,s)
a.eC.set(q,r)
return r},
eT(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.bs(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.bs(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.hJ(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.S(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.af(a,p)
a.eC.set(r,o)
return o},
e6(a,b,c,d){var s,r=b.as+("<"+A.bs(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.hL(a,b,c,r,d)
a.eC.set(r,s)
return s},
hL(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.dt(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.ar(a,b,r,0)
m=A.aN(a,c,r,0)
return A.e6(a,n,m,c!==m)}}l=new A.S(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.af(a,l)},
hz(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
hF(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.hB(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.eR(a,r,l,k,!1)
else if(q===46)r=A.eR(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.aq(a.u,a.e,k.pop()))
break
case 94:k.push(A.hN(a.u,k.pop()))
break
case 35:k.push(A.bu(a.u,5,"#"))
break
case 64:k.push(A.bu(a.u,2,"@"))
break
case 126:k.push(A.bu(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.hD(a,k)
break
case 38:A.hC(a,k)
break
case 63:p=a.u
k.push(A.eV(p,A.aq(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.eU(p,A.aq(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.hA(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.eS(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.hG(a.u,a.e,o)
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
return A.aq(a.u,a.e,m)},
hB(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
eR(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.hS(s,o.x)[p]
if(n==null)A.dN('No "'+p+'" in "'+A.hl(o)+'"')
d.push(A.ds(s,o,n))}else d.push(p)
return m},
hD(a,b){var s,r=a.u,q=A.eQ(a,b),p=b.pop()
if(typeof p=="string")b.push(A.bt(r,p,q))
else{s=A.aq(r,a.e,p)
switch(s.w){case 11:b.push(A.e6(r,s,q,a.n))
break
default:b.push(A.e5(r,s,q))
break}}},
hA(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.eQ(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.aq(p,a.e,o)
q=new A.ca()
q.a=s
q.b=n
q.c=m
b.push(A.eT(p,r,q))
return
case-4:b.push(A.eW(p,b.pop(),s))
return
default:throw A.e(A.bA("Unexpected state under `()`: "+A.r(o)))}},
hC(a,b){var s=b.pop()
if(0===s){b.push(A.bu(a.u,1,"0&"))
return}if(1===s){b.push(A.bu(a.u,4,"1&"))
return}throw A.e(A.bA("Unexpected extended operation "+A.r(s)))},
eQ(a,b){var s=b.splice(a.p)
A.eS(a.u,a.e,s)
a.p=b.pop()
return s},
aq(a,b,c){if(typeof c=="string")return A.bt(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.hE(a,b,c)}else return c},
eS(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.aq(a,b,c[s])},
hG(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.aq(a,b,c[s])},
hE(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.e(A.bA("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.e(A.bA("Bad index "+c+" for "+b.i(0)))},
iU(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.v(a,b,null,c,null)
r.set(c,s)}return s},
v(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.ay(d))return!0
s=b.w
if(s===4)return!0
if(A.ay(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.v(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.v(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.v(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.v(a,b.x,c,d,e))return!1
return A.v(a,A.e4(a,b),c,d,e)}if(s===6)return A.v(a,p,c,d,e)&&A.v(a,b.x,c,d,e)
if(q===7){if(A.v(a,b,c,d.x,e))return!0
return A.v(a,b,c,A.e4(a,d),e)}if(q===6)return A.v(a,b,c,p,e)||A.v(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.k)return!0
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
if(!A.v(a,j,c,i,e)||!A.v(a,i,e,j,c))return!1}return A.fa(a,b.x,c,d.x,e)}if(q===11){if(b===t.g)return!0
if(p)return!1
return A.fa(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.ia(a,b,c,d,e)}if(o&&q===10)return A.ig(a,b,c,d,e)
return!1},
fa(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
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
ia(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.ds(a,b,r[o])
return A.eZ(a,p,null,c,d.y,e)}return A.eZ(a,b.y,null,c,d.y,e)},
eZ(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.v(a,b[s],d,e[s],f))return!1
return!0},
ig(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.v(a,r[s],c,q[s],e))return!1
return!0},
aP(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.ay(a))if(s!==6)r=s===7&&A.aP(a.x)
return r},
ay(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
eY(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
dt(a){return a>0?new Array(a):v.typeUniverse.sEA},
S:function S(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
ca:function ca(){this.c=this.b=this.a=null},
ck:function ck(a){this.a=a},
c9:function c9(){},
br:function br(a){this.a=a},
ht(){var s,r,q
if(self.scheduleImmediate!=null)return A.iD()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.cl(new A.d2(s),1)).observe(r,{childList:true})
return new A.d1(s,r,q)}else if(self.setImmediate!=null)return A.iE()
return A.iF()},
hu(a){self.scheduleImmediate(A.cl(new A.d3(t.M.a(a)),0))},
hv(a){self.setImmediate(A.cl(new A.d4(t.M.a(a)),0))},
hw(a){A.eM(B.x,t.M.a(a))},
eM(a,b){return A.hI(0,b)},
hI(a,b){var s=new A.dp()
s.ba(a,b)
return s},
fe(a){return new A.c6(new A.y($.t,a.h("y<0>")),a.h("c6<0>"))},
f7(a,b){a.$2(0,null)
b.b=!0
return b.a},
e7(a,b){A.hX(a,b)},
f6(a,b){var s,r,q=b.$ti
q.h("1/?").a(a)
s=a==null?q.c.a(a):a
if(!b.b)b.a.be(s)
else{r=b.a
if(q.h("a7<1>").b(s))r.aE(s)
else r.aF(s)}},
f5(a,b){var s=A.Y(a),r=A.aw(a),q=b.b,p=b.a
if(q)p.a6(new A.Q(s,r))
else p.aD(new A.Q(s,r))},
hX(a,b){var s,r,q=new A.dv(b),p=new A.dw(b)
if(a instanceof A.y)a.aR(q,p,t.z)
else{s=t.z
if(a instanceof A.y)a.ar(q,p,s)
else{r=new A.y($.t,t._)
r.a=8
r.c=a
r.aR(q,p,s)}}},
fh(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.t
return r.aM(r,t.A.a(new A.dz(s)),t.H,t.p,t.z)},
dS(a){var s
if(t.Q.b(a)){s=a.gV()
if(s!=null)return s}return B.X},
ew(a,b){var s
if(!b.b(null))throw A.e(A.cp(null,"computation","The type parameter is not nullable"))
s=new A.y($.t,b.h("y<0>"))
A.ho(a,new A.cF(null,s,b))
return s},
d9(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.hm()
b.aD(new A.Q(new A.W(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.aK(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.P()
b.X(n.a)
A.ap(b,p)
return}b.a^=2
o=b.b
o.R(o,new A.da(n,b))},
ap(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.n,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.ab(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.ap(e.a,d)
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
if((d&15)===8)new A.de(q,e,n).$0()
else if(o){if((d&1)!==0)new A.dd(q,j).$0()}else if((d&2)!==0)new A.dc(e,q).$0()
if(h!=null)$.t=h
d=q.c
if(d instanceof A.y){p=q.a.$ti
p=p.h("a7<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.Z(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.d9(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.Z(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
iq(a,b){var s=t.C
if(s.b(a))return b.aM(b,s.a(a),t.z,t.K,t.l)
s=t.v
if(s.b(a))return b.aO(b,s.a(a),t.z,t.K)
throw A.e(A.cp(a,"onError",u.c))},
im(){var s,r
for(s=$.aM;s!=null;s=$.aM){$.by=null
r=s.b
$.aM=r
if(r==null)$.bx=null
s.a.$0()}},
iw(){$.ea=!0
try{A.im()}finally{$.by=null
$.ea=!1
if($.aM!=null)$.em().$1(A.fj())}},
fg(a){var s=new A.c7(a),r=$.bx
if(r==null){$.aM=$.bx=s
if(!$.ea)$.em().$1(A.fj())}else $.bx=r.b=s},
it(a){var s,r,q,p=$.aM
if(p==null){A.fg(a)
$.by=$.bx
return}s=new A.c7(a)
r=$.by
if(r==null){s.b=p
$.aM=$.by=s}else{q=r.b
s.b=q
$.by=r.b=s
if(q==null)$.bx=s}},
jb(a,b){A.eb(a,"stream",t.K)
return new A.cg(b.h("cg<0>"))},
ho(a,b){var s=$.t
if(s===B.l)return s.aG(s,a,t.M.a(b))
return s.aG(s,a,t.M.a(s.bA(b)))},
ir(a,b){A.it(new A.dy(a,b))},
is(a,b){if(B.l!==a)b=a.aT(b,t.H)
A.fg(b)},
d2:function d2(a){this.a=a},
d1:function d1(a,b,c){this.a=a
this.b=b
this.c=c},
d3:function d3(a){this.a=a},
d4:function d4(a){this.a=a},
dp:function dp(){},
dq:function dq(a,b){this.a=a
this.b=b},
c6:function c6(a,b){this.a=a
this.b=!1
this.$ti=b},
dv:function dv(a){this.a=a},
dw:function dw(a){this.a=a},
dz:function dz(a){this.a=a},
Q:function Q(a,b){this.a=a
this.b=b},
cF:function cF(a,b,c){this.a=a
this.b=b
this.c=c},
ao:function ao(a,b,c,d,e){var _=this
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
d6:function d6(a,b){this.a=a
this.b=b},
db:function db(a,b){this.a=a
this.b=b},
da:function da(a,b){this.a=a
this.b=b},
d8:function d8(a,b){this.a=a
this.b=b},
d7:function d7(a,b){this.a=a
this.b=b},
de:function de(a,b,c){this.a=a
this.b=b
this.c=c},
df:function df(a,b){this.a=a
this.b=b},
dg:function dg(a){this.a=a},
dd:function dd(a,b){this.a=a
this.b=b},
dc:function dc(a,b){this.a=a
this.b=b},
c7:function c7(a){this.a=a
this.b=null},
cg:function cg(a){this.$ti=a},
cZ:function cZ(){},
d0:function d0(a,b,c){this.a=a
this.b=b
this.c=c},
d_:function d_(a,b){this.a=a
this.b=b},
dy:function dy(a,b){this.a=a
this.b=b},
e_(a,b,c){return b.h("@<0>").u(c).h("dZ<1,2>").a(A.fm(a,new A.a0(b.h("@<0>").u(c).h("a0<1,2>"))))},
hd(a,b){return new A.a0(a.h("@<0>").u(b).h("a0<1,2>"))},
h6(a,b){var s,r=A.T(a),q=new J.Z(a,a.length,r.h("Z<1>"))
if(q.q()){s=q.d
return s==null?r.c.a(s):s}return null},
e0(a){var s,r
if(A.eh(a))return"{...}"
s=new A.aK("")
try{r={}
B.b.n($.K,a)
s.a+="{"
r.a=!0
a.I(0,new A.cN(r,s))
s.a+="}"}finally{if(0>=$.K.length)return A.a($.K,-1)
$.K.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
i:function i(){},
C:function C(){},
cN:function cN(a,b){this.a=a
this.b=b},
io(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.Y(r)
q=A.dU(String(s),null)
throw A.e(q)}q=A.dx(p)
return q},
dx(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.cc(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.dx(a[s])
return a},
eC(a,b,c){return new A.b3(a,b)},
hZ(a){return a.c3()},
hx(a,b){return new A.di(a,[],A.iI())},
hy(a,b,c){var s,r=new A.aK(""),q=A.hx(r,b)
q.a2(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
cc:function cc(a,b){this.a=a
this.b=b
this.c=null},
cd:function cd(a){this.a=a},
bD:function bD(){},
bF:function bF(){},
b3:function b3(a,b){this.a=a
this.b=b},
bM:function bM(a,b){this.a=a
this.b=b},
cH:function cH(){},
cJ:function cJ(a){this.b=a},
cI:function cI(a){this.a=a},
dj:function dj(){},
dk:function dk(a,b){this.a=a
this.b=b},
di:function di(a,b,c){this.c=a
this.a=b
this.b=c},
eg(a){var s=A.eF(a,null)
if(s!=null)return s
throw A.e(A.dU(a,null))},
h1(a,b){a=A.w(a,new Error())
if(a==null)a=A.bw(a)
a.stack=b.i(0)
throw a},
cM(a,b,c){var s,r,q
if(a>4294967295)A.dN(A.cS(a,0,4294967295,"length",null))
s=A.m(new Array(a),c.h("p<0>"))
s.$flags=1
r=s
if(a!==0&&b!=null)for(s=r.length,q=0;q<s;++q)r[q]=b
return r},
cL(a,b){var s=A.m(a.slice(0),b.h("p<0>"))
return s},
hk(a){return new A.aZ(a,A.eB(a,!1,!0,!1,!1,""))},
eK(a,b,c){var s=J.dR(b)
if(!s.q())return a
if(c.length===0){do a+=A.r(s.gt())
while(s.q())}else{a+=A.r(s.gt())
while(s.q())a=a+c+A.r(s.gt())}return a},
hm(){return A.aw(new Error())},
h0(a,b,c){var s,r
for(s=0;s<3;++s){r=a[s]
if(r.b===b)return r}throw A.e(A.cp(b,"name","No enum value with that name"))},
bG(a){if(typeof a=="number"||A.e9(a)||a==null)return J.az(a)
if(typeof a=="string")return JSON.stringify(a)
return A.hi(a)},
h2(a,b){A.eb(a,"error",t.K)
A.eb(b,"stackTrace",t.l)
A.h1(a,b)},
bA(a){return new A.bz(a)},
co(a,b){return new A.W(!1,null,b,a)},
cp(a,b,c){return new A.W(!0,a,b,c)},
eG(a){var s=null
return new A.aJ(s,s,!1,s,s,a)},
cS(a,b,c,d,e){return new A.aJ(b,c,!0,a,d,"Invalid value")},
eH(a,b,c){if(0>a||a>c)throw A.e(A.cS(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.e(A.cS(b,a,c,"end",null))
return b}return c},
ex(a,b,c,d){return new A.bH(b,!0,a,d,"Index out of range")},
cY(a){return new A.bh(a)},
eO(a){return new A.c2(a)},
aS(a){return new A.bE(a)},
dU(a,b){return new A.cE(a,b)},
h7(a,b,c){var s,r
if(A.eh(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.m([],t.s)
B.b.n($.K,a)
try{A.ik(a,s)}finally{if(0>=$.K.length)return A.a($.K,-1)
$.K.pop()}r=A.eK(b,t.a.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
ez(a,b,c){var s,r
if(A.eh(a))return b+"..."+c
s=new A.aK(b)
B.b.n($.K,a)
try{r=s
r.a=A.eK(r.a,a,", ")}finally{if(0>=$.K.length)return A.a($.K,-1)
$.K.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
ik(a,b){var s,r,q,p,o,n,m,l=a.gB(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.q())return
s=A.r(l.gt())
B.b.n(b,s)
k+=s.length+2;++j}if(!l.q()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gt();++j
if(!l.q()){if(j<=4){B.b.n(b,A.r(p))
return}r=A.r(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gt();++j
for(;l.q();p=o,o=n){n=l.gt();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.b.n(b,"...")
return}}q=A.r(p)
r=A.r(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.b.n(b,m)
B.b.n(b,q)
B.b.n(b,r)},
eD(a,b,c){var s
if(B.G===c){s=J.ai(a)
b=J.ai(b)
return A.eL(A.c0(A.c0($.en(),s),b))}s=J.ai(a)
b=J.ai(b)
c=J.ai(c)
c=A.eL(A.c0(A.c0(A.c0($.en(),s),b),c))
return c},
ak:function ak(){},
c8:function c8(){},
n:function n(){},
bz:function bz(a){this.a=a},
a2:function a2(){},
W:function W(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aJ:function aJ(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bH:function bH(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bh:function bh(a){this.a=a},
c2:function c2(a){this.a=a},
bY:function bY(a){this.a=a},
bE:function bE(a){this.a=a},
bU:function bU(){},
bg:function bg(){},
d5:function d5(a){this.a=a},
cE:function cE(a,b){this.a=a
this.b=b},
d:function d(){},
x:function x(){},
k:function k(){},
cj:function cj(){},
cV:function cV(){this.b=this.a=0},
aK:function aK(a){this.a=a},
cb:function cb(){},
cf:function cf(){this.b=this.a=0},
he(a){var s=B.av.m(0,a.toLowerCase())
if(s==null)return null
return new A.z(s,a===a.toUpperCase()?B.c:B.f)},
fV(a,b,c,d,e,f,g,h){return new A.aB(a,h,b,g,c,d,f,e)},
eu(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=null,a7=B.d.b5(B.d.bU(a9),A.hk("\\s+")),a8=A.cM(64,a6,t.w)
if(0>=a7.length)return A.a(a7,0)
s=a7[0].split("/")
for(r=0;r<8;++r){if(!(r<s.length))return A.a(s,r)
q=s[r].split("")
p=q.length
o=(7-r)*8
n=0
m=0
for(;m<p;++m){l=q[m]
k=A.eF(l,a6)
if(k!=null)n+=k
else{B.b.j(a8,o+n,A.he(l));++n}}}j=a7.length>2?a7[2]:"-"
i=A.m([!1,!1,!1,!1],t.u)
q=t.t
h=A.m([7,0,7,0],q)
for(p=j.split(""),o=p.length,g=t.p,f=b0,m=0;m<p.length;p.length===o||(0,A.cm)(p),++m){l=p[m]
if(l==="-")continue
e=l===l.toUpperCase()
d=e?0:7
c=e?B.c:B.f
b=A.m([],q)
for(a=d*8,a0=0;a0<8;++a0){a1=a+a0
if(!(a1<64))return A.a(a8,a1)
if(J.a5(a8[a1],new A.z(B.j,c)))b.push(a0)}a2=A.h6(b,g)
if(a2==null)continue
a3=new A.z(B.i,c)
a4=l.toUpperCase()
n=a6
if(a4==="K")for(a0=7;a0>a2;--a0){b=a+a0
if(!(b>=0&&b<64))return A.a(a8,b)
if(J.a5(a8[b],a3)){n=a0
break}}else if(a4==="Q")for(a0=0;a0<a2;++a0){b=a+a0
if(!(b<64))return A.a(a8,b)
if(J.a5(a8[b],a3)){n=a0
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
q=(A.eg(B.d.aB(q,1))-1)*8+(q.charCodeAt(0)-97)}else q=a6
o=a7.length>4?A.eg(a7[4]):0
return A.fV(a8,i,f,q,a7.length>5?A.eg(a7[5]):1,o,h,p)},
G:function G(a,b){this.a=a
this.b=b},
bc:function bc(a,b){this.a=a
this.b=b},
z:function z(a,b){this.a=a
this.b=b},
L:function L(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
aB:function aB(a,b,c,d,e,f,g,h){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=null},
cB:function cB(a){this.a=a},
cC:function cC(a){this.a=a},
cz:function cz(){},
cy:function cy(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cA:function cA(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
cx:function cx(a,b,c){this.a=a
this.b=b
this.c=c},
fT(){return!1},
fU(a){var s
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
cr(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=b6.a
for(s=0;s<16;++s){r=$.aQ()
r.$flags&2&&A.c(r)
r[s]=0
r=$.dP()
r.$flags&2&&A.c(r)
r[s]=8
r=$.dO()
r.$flags&2&&A.c(r)
r[s]=-1}for(q=0,p=0;p<64;++p){o=b5[p]
if(o!==0&&(o&7)===1){s=B.a.k(o,3)*8+(p&7)
n=p>>>3
r=$.aQ()
if(!(s<16))return A.a(r,s)
m=r[s]
r.$flags&2&&A.c(r)
r[s]=m+1;++q
r=$.dP()
if(n<r[s]){r.$flags&2&&A.c(r)
r[s]=n}r=$.dO()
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
if(a>0){m=$.aQ()
a1=d*8+a-1
if(!(a1<16))return A.a(m,a1)
a2=m[a1]}else a2=0
if(a<7){m=$.aQ()
a1=d*8+a+1
if(!(a1<16))return A.a(m,a1)
a3=m[a1]}else a3=0
if(a2===0&&a3===0){l-=b*12
k-=b*18}a4=((d^1)>>>0)*8
a6=Math.max(0,a-1)
m=Math.min(7,a+1)
for(;;){if(!(a6<=m)){a5=!0
break}a1=a4+a6
if(r){a7=$.dO()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]>n}else{a7=$.dP()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]<n}if(a1){a5=!1
break}++a6}if(a5){a8=r?n:7-n
if(!(a8>=0&&a8<8))return A.a(B.L,a8)
l+=b*B.L[a8]
k+=b*B.ao[a8]}break
case 2:if(r)++g
else ++f;++j
r=$.D().a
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
a9=A.dT(b5,p,d,4,8)
if(!(a0>=0&&a0<64))return A.a(B.N,a0)
r=b*(330+B.N[a0]+5*(a9-6))
l+=r
k+=r
break
case 4:j+=2
a9=A.dT(b5,p,d,0,4)
r=$.aQ()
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
a9=A.dT(b5,p,d,0,8)
if(!(a0>=0&&a0<64))return A.a(B.I,a0)
r=B.I[a0]
m=a9-13
l+=b*(900+r+m)
k+=b*(930+r+2*m)
e=c
break
case 6:if(!(a0>=0&&a0<64))return A.a(B.M,a0)
l+=b*(B.M[a0]+A.fS(b5,p,d))
k+=b*B.aj[a0]
break}}for(s=0;s<16;++s){r=$.aQ()[s]
if(r>1){b=s<8?1:-1;--r
l-=b*12*r
k-=b*25*r}}if(i>=2){l+=30
k+=50}if(h>=2){l-=30
k-=50}if(j>24)j=24
b4=B.a.p(l*j+k*(24-j),24)
if(q===0&&!e&&g<=1&&f<=1)b4=0
r=b6.e===0
b4+=r?10:-10
return r?b4:-b4},
dT(a,b,c,d,e){var s,r,q,p,o,n,m
for(s=d,r=0;s<e;++s){q=$.D().d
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
fS(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=b&7,g=b>>>3,f=c===0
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
E:function E(a,b,c,d,e,f){var _=this
_.a=a
_.f=b
_.r=c
_.w=d
_.x=e
_.y=f},
ac:function ac(a,b,c){this.e=a
this.a=b
this.b=c},
aU:function aU(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aL:function aL(){},
cq:function cq(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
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
cu:function cu(a){this.a=a},
cv:function cv(a){this.a=a},
cw:function cw(a){this.a=a},
ct:function ct(a,b){this.a=a
this.b=b},
cs:function cs(a){this.a=a},
dE(a,b){return A.iO(a,b)},
iO(a2,a3){var s=0,r=A.fe(t.N),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
var $async$dE=A.fh(function(a4,a5){if(a4===1){o.push(a5)
s=p}for(;;)switch(s){case 0:p=4
n=t.e.a(B.r.bC(a3,null))
m=A.f_(J.ah(n,"chess960"))
l=A.eu(A.U(J.ah(n,"fen")),m)
k=A.m([],t.V)
for(d=t.N,c=J.fJ(t.j.a(J.ah(n,"history")),d),b=c.$ti,c=new A.a1(c,c.gl(0),b.h("a1<i.E>")),b=b.h("i.E");c.q();){a=c.d
j=a==null?b.a(a):a
J.eo(k,A.eu(j,m))}i=k
h=B.b.am(B.ai,new A.dF(n))
g=A.h0(B.ag,A.U(J.ah(n,"think")),t.x)
s=7
return A.e7(a2.S(l,h,i,A.f1(J.ah(n,"maxTimeMs")),g),$async$dE)
case 7:f=a5
if(f==null){k=B.r.ak(A.e_(["move",null],d,t.P),null)
q=k
s=1
break}k=B.r.ak(A.e_(["move",f.a.gaZ(),"score",f.b,"depth",f.c,"nodes",f.d],d,t.K),null)
q=k
s=1
break
p=2
s=6
break
case 4:p=3
a1=o.pop()
e=A.Y(a1)
k=t.N
k=B.r.ak(A.e_(["error",J.az(e)],k,k),null)
q=k
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.f6(q,r)
case 2:return A.f5(o.at(-1),r)}})
return A.f7($async$dE,r)},
dF:function dF(a){this.a=a},
hH(){var s,r,q,p,o,n=t.S,m=A.m([],n),l=A.m([],n),k=t.B
n=A.m([A.m([],n),A.m([],n)],k)
k=A.m([],k)
s=new Int32Array(1024)
r=new Int32Array(1024)
q=new Int32Array(16)
p=new Int32Array(16)
o=new Int32Array(8)
n=new A.dl(m,l,n,k,s,r,q,p,o,new Int32Array(8))
n.b9()
return n},
eJ(a){var s=new Int8Array(64),r=new Int8Array(4),q=new Int8Array(64),p=new Int32Array(2),o=new Int8Array(1024),n=new Int8Array(1024),m=new Int8Array(1024),l=new Int32Array(1024),k=new Int32Array(1024),j=new Int32Array(1024),i=new Int32Array(2048),h=new Int32Array(2048)
s=new A.cT(s,r,q,p,o,n,m,l,k,j,i,h,new Int32Array(34816))
s.b7(a)
return s},
dl:function dl(a,b,c,d,e,f,g,h,i,j){var _=this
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
dn:function dn(a,b){this.a=a
this.b=b},
dm:function dm(a){this.a=a},
cT:function cT(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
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
iW(){var s,r=new Int32Array(524288),q=new Int32Array(524288),p=new Int32Array(524288),o=new Int8Array(524288),n=new Int8Array(524288),m=new Int32Array(272),l=new Int32Array(8192),k=new Int32Array(34816),j=A.cM(1024,0,t.p),i=A.cM(1024,!1,t.y),h=A.du(v.G.self)
i=new A.dL(new A.cq(B.W,r,q,p,o,n,m,l,k,j,i,A.fk()))
if(typeof i=="function")A.dN(A.co("Attempting to rewrap a JS function.",null))
s=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.hY,i)
s[$.ek()]=i
h.onmessage=s},
dL:function dL(a){this.a=a},
dK:function dK(){},
fs(a){return v.mangledGlobalNames[a]},
j_(a){throw A.w(new A.aF("Field '"+a+"' has been assigned during initialization."),new Error())},
B(){throw A.w(A.hc(""),new Error())},
fr(){throw A.w(A.hb(""),new Error())},
hY(a,b,c){t.Z.a(a)
if(A.O(c)>=1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.dX.prototype={}
J.bI.prototype={
J(a,b){return a===b},
gv(a){return A.bd(a)},
i(a){return"Instance of '"+A.bW(a)+"'"},
gA(a){return A.as(A.e8(this))}}
J.bK.prototype={
i(a){return String(a)},
gv(a){return a?519018:218159},
gA(a){return A.as(t.y)},
$il:1,
$iu:1}
J.aX.prototype={
J(a,b){return null==b},
i(a){return"null"},
gv(a){return 0},
$il:1,
$ix:1}
J.b0.prototype={$iq:1}
J.aa.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.bV.prototype={}
J.ad.prototype={}
J.a9.prototype={
i(a){var s=a[$.fu()]
if(s==null)s=a[$.ek()]
if(s==null)return this.b6(a)
return"JavaScript function for "+J.az(s)},
$ial:1}
J.b_.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.b1.prototype={
gv(a){return 0},
i(a){return String(a)}}
J.p.prototype={
a0(a,b){return new A.a_(a,A.T(a).h("@<1>").u(b).h("a_<1,2>"))},
n(a,b){A.T(a).c.a(b)
a.$flags&1&&A.c(a,29)
a.push(b)},
bz(a,b){var s
A.T(a).h("d<1>").a(b)
a.$flags&1&&A.c(a,"addAll",2)
for(s=b.gB(b);s.q();)a.push(s.gt())},
am(a,b){var s,r,q
A.T(a).h("u(1)").a(b)
s=a.length
for(r=0;r<s;++r){q=a[r]
if(b.$1(q))return q
if(a.length!==s)throw A.e(A.aS(a))}throw A.e(A.ey())},
M(a,b){return this.m(a,b)},
gbG(a){if(a.length>0)return a[0]
throw A.e(A.ey())},
b4(a,b){var s,r,q,p,o,n=A.T(a)
n.h("b(1,1)?").a(b)
a.$flags&2&&A.c(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.i7()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.a3()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.cl(b,2))
if(p>0)this.bs(a,p)},
bs(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
bL(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return A.a(a,s)
if(J.a5(a[s],b))return s}return-1},
gC(a){return a.length===0},
gT(a){return a.length!==0},
i(a){return A.ez(a,"[","]")},
gB(a){return new J.Z(a,a.length,A.T(a).h("Z<1>"))},
gv(a){return A.bd(a)},
gl(a){return a.length},
m(a,b){if(!(b>=0&&b<a.length))throw A.e(A.dA(a,b))
return a[b]},
j(a,b,c){A.T(a).c.a(c)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))throw A.e(A.dA(a,b))
a[b]=c},
$ih:1,
$id:1,
$if:1}
J.bJ.prototype={
bV(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.bW(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.cG.prototype={}
J.Z.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
q(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.cm(q)
throw A.e(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iM:1}
J.aE.prototype={
aj(a,b){var s
A.f2(b)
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
throw A.e(A.cY(""+a+".floor()"))},
bR(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.e(A.cY(""+a+".round()"))},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gv(a){var s,r,q,p,o=a|0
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
p(a,b){return(a|0)===a?a/b|0:this.bx(a,b)},
bx(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.e(A.cY("Result of truncating division is "+A.r(s)+": "+A.r(a)+" ~/ "+b))},
aQ(a,b){return b>31?0:a<<b>>>0},
k(a,b){var s
if(a>0)s=this.bv(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
bv(a,b){return b>31?0:a>>>b},
gA(a){return A.as(t.o)},
$iR:1,
$ij:1,
$iH:1}
J.aD.prototype={
by(a){return Math.abs(a)},
b3(a){return-a},
gA(a){return A.as(t.p)},
$il:1,
$ib:1}
J.aY.prototype={
gA(a){return A.as(t.i)},
$il:1}
J.a8.prototype={
aS(a,b){return new A.ch(b,a,0)},
b5(a,b){var s
if(typeof b=="string")return A.m(a.split(b),t.s)
else{if(b instanceof A.aZ){s=b.e
s=!(s==null?b.e=b.bj():s)}else s=!1
if(s)return A.m(a.split(b.b),t.s)
else return this.bl(a,b)}},
bl(a,b){var s,r,q,p,o,n,m=A.m([],t.s)
for(s=J.fI(b,a),s=s.gB(s),r=0,q=1;s.q();){p=s.gt()
o=p.gaA()
n=p.gal()
q=n-o
if(q===0&&r===o)continue
B.b.n(m,this.K(a,r,o))
r=n}if(r<a.length||q>0)B.b.n(m,this.aB(a,r))
return m},
K(a,b,c){return a.substring(b,A.eH(b,c,a.length))},
aB(a,b){return this.K(a,b,null)},
bU(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.h9(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.ha(p,r):o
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
A.U(b)
if(a===b)s=0
else s=a<b?-1:1
return s},
i(a){return a},
gv(a){var s,r,q
for(s=a.length,r=0,q=0;q<s;++q){r=r+a.charCodeAt(q)&536870911
r=r+((r&524287)<<10)&536870911
r^=r>>6}r=r+((r&67108863)<<3)&536870911
r^=r>>11
return r+((r&16383)<<15)&536870911},
gA(a){return A.as(t.N)},
gl(a){return a.length},
$il:1,
$iR:1,
$icP:1,
$io:1}
A.ae.prototype={
gB(a){return new A.aR(J.dR(this.gL()),A.P(this).h("aR<1,2>"))},
gl(a){return J.cn(this.gL())},
gC(a){return J.fM(this.gL())},
gT(a){return J.fN(this.gL())},
M(a,b){return A.P(this).y[1].a(J.fL(this.gL(),b))},
i(a){return J.az(this.gL())}}
A.aR.prototype={
q(){return this.a.q()},
gt(){return this.$ti.y[1].a(this.a.gt())},
$iM:1}
A.aj.prototype={
gL(){return this.a}}
A.bl.prototype={$ih:1}
A.bk.prototype={
m(a,b){return this.$ti.y[1].a(J.ah(this.a,b))},
j(a,b,c){var s=this.$ti
J.fG(this.a,b,s.c.a(s.y[1].a(c)))},
$ih:1,
$if:1}
A.a_.prototype={
a0(a,b){return new A.a_(this.a,this.$ti.h("@<1>").u(b).h("a_<1,2>"))},
gL(){return this.a}}
A.aF.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.cU.prototype={}
A.h.prototype={}
A.an.prototype={
gB(a){return new A.a1(this,this.gl(0),A.P(this).h("a1<an.E>"))},
gC(a){return this.a.gl(0)===0}}
A.a1.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
q(){var s,r=this,q=r.a,p=J.dC(q),o=p.gl(q)
if(r.b!==o)throw A.e(A.aS(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.M(q,s);++r.c
return!0},
$iM:1}
A.bi.prototype={
gB(a){return new A.bj(J.dR(this.a),this.b,this.$ti.h("bj<1>"))}}
A.bj.prototype={
q(){var s,r
for(s=this.a,r=this.b;s.q();)if(r.$1(s.gt()))return!0
return!1},
gt(){return this.a.gt()},
$iM:1}
A.F.prototype={}
A.bv.prototype={}
A.aC.prototype={
gC(a){return this.gl(this)===0},
i(a){return A.e0(this)},
$iX:1}
A.aT.prototype={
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
A.fm(s.a,r)
s.$map=r}return r},
m(a,b){return this.aa().m(0,b)},
I(a,b){this.$ti.h("~(1,2)").a(b)
this.aa().I(0,b)},
gl(a){return this.aa().a}}
A.cQ.prototype={
$0(){return B.t.bH(1000*this.a.now())},
$S:1}
A.bf.prototype={}
A.cW.prototype={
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
A.bb.prototype={
i(a){return"Null check operator used on a null value"}}
A.bL.prototype={
i(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.c3.prototype={
i(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.cO.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.aV.prototype={}
A.bq.prototype={
i(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iab:1}
A.a6.prototype={
i(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.ft(r==null?"unknown":r)+"'"},
$ial:1,
gbY(){return this},
$C:"$1",
$R:1,
$D:null}
A.bB.prototype={$C:"$0",$R:0}
A.bC.prototype={$C:"$2",$R:2}
A.c1.prototype={}
A.bZ.prototype={
i(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.ft(s)+"'"}}
A.aA.prototype={
J(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.aA))return!1
return this.$_target===b.$_target&&this.a===b.a},
gv(a){return(A.ej(this.a)^A.bd(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.bW(this.a)+"'")}}
A.bX.prototype={
i(a){return"RuntimeError: "+this.a}}
A.a0.prototype={
gl(a){return this.a},
gC(a){return this.a===0},
gN(){return new A.am(this,A.P(this).h("am<1>"))},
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
j(a,b,c){var s,r,q,p,o,n,m=this,l=A.P(m)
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
A.P(q).h("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.e(A.aS(q))
s=s.c}},
aC(a,b,c){var s,r=A.P(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.ae(b,c)
else s.b=c},
ae(a,b){var s=this,r=A.P(s),q=new A.cK(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else s.f=s.f.c=q;++s.a
s.r=s.r+1&1073741823
return q},
an(a){return J.ai(a)&1073741823},
bn(a,b){return a[this.an(b)]},
ao(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.a5(a[r].a,b))return r
return-1},
i(a){return A.e0(this)},
ad(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$idZ:1}
A.cK.prototype={}
A.am.prototype={
gl(a){return this.a.a},
gC(a){return this.a.a===0},
gB(a){var s=this.a
return new A.b4(s,s.r,s.e,this.$ti.h("b4<1>"))}}
A.b4.prototype={
gt(){return this.d},
q(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.e(A.aS(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iM:1}
A.b2.prototype={
an(a){return A.iG(a)&1073741823},
ao(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.a5(a[r].a,b))return r
return-1}}
A.dG.prototype={
$1(a){return this.a(a)},
$S:3}
A.dH.prototype={
$2(a,b){return this.a(a,b)},
$S:8}
A.dI.prototype={
$1(a){return this.a(A.U(a))},
$S:9}
A.aZ.prototype={
i(a){return"RegExp/"+this.a+"/"+this.b.flags},
gbp(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.eB(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
bj(){var s,r=this.a
if(!A.iZ(r,"(",0))return!1
s=this.b.unicode?"u":""
return new RegExp("(?:)|"+r,s).exec("").length>1},
aS(a,b){return new A.c4(this,b,0)},
bm(a,b){var s,r=this.gbp()
if(r==null)r=A.bw(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.ce(s)},
$icP:1,
$ihj:1}
A.ce.prototype={
gaA(){return this.b.index},
gal(){var s=this.b
return s.index+s[0].length},
$iaG:1,
$ibe:1}
A.c4.prototype={
gB(a){return new A.c5(this.a,this.b,this.c)}}
A.c5.prototype={
gt(){var s=this.d
return s==null?t.q.a(s):s},
q(){var s,r,q,p,o,n,m=this,l=m.b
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
$iM:1}
A.c_.prototype={
gal(){return this.a+this.c.length},
$iaG:1,
gaA(){return this.a}}
A.ch.prototype={
gB(a){return new A.ci(this.a,this.b,this.c)}}
A.ci.prototype={
q(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.c_(s,o)
q.c=r===q.c?r+1:r
return!0},
gt(){var s=this.d
s.toString
return s},
$iM:1}
A.aH.prototype={
gA(a){return B.aC},
$il:1}
A.b9.prototype={}
A.bN.prototype={
gA(a){return B.aD},
$il:1}
A.aI.prototype={
gl(a){return a.length},
$iI:1}
A.b7.prototype={
m(a,b){A.a4(b,a,a.length)
return a[b]},
j(a,b,c){A.f0(c)
a.$flags&2&&A.c(a)
A.a4(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.b8.prototype={
j(a,b,c){A.O(c)
a.$flags&2&&A.c(a)
A.a4(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.bO.prototype={
gA(a){return B.aE},
$il:1}
A.bP.prototype={
gA(a){return B.aF},
$il:1}
A.bQ.prototype={
gA(a){return B.aG},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1}
A.b5.prototype={
gA(a){return B.aH},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1,
$idV:1}
A.b6.prototype={
gA(a){return B.aI},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1,
$idW:1}
A.bR.prototype={
gA(a){return B.aK},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1}
A.bS.prototype={
gA(a){return B.aL},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1}
A.ba.prototype={
gA(a){return B.aM},
gl(a){return a.length},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1}
A.bT.prototype={
gA(a){return B.aN},
gl(a){return a.length},
m(a,b){A.a4(b,a,a.length)
return a[b]},
$il:1}
A.bm.prototype={}
A.bn.prototype={}
A.bo.prototype={}
A.bp.prototype={}
A.S.prototype={
h(a){return A.ds(v.typeUniverse,this,a)},
u(a){return A.hQ(v.typeUniverse,this,a)}}
A.ca.prototype={}
A.ck.prototype={
i(a){return A.J(this.a,null)}}
A.c9.prototype={
i(a){return this.a}}
A.br.prototype={$ia2:1}
A.d2.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:4}
A.d1.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:10}
A.d3.prototype={
$0(){this.a.$0()},
$S:5}
A.d4.prototype={
$0(){this.a.$0()},
$S:5}
A.dp.prototype={
ba(a,b){if(self.setTimeout!=null)self.setTimeout(A.cl(new A.dq(this,b),0),a)
else throw A.e(A.cY("`setTimeout()` not found."))}}
A.dq.prototype={
$0(){this.b.$0()},
$S:0}
A.c6.prototype={}
A.dv.prototype={
$1(a){return this.a.$2(0,a)},
$S:11}
A.dw.prototype={
$2(a,b){this.a.$2(1,new A.aV(a,t.l.a(b)))},
$S:12}
A.dz.prototype={
$2(a,b){this.a(A.O(a),b)},
$S:13}
A.Q.prototype={
i(a){return A.r(this.a)},
$in:1,
gV(){return this.b}}
A.cF.prototype={
$0(){this.c.a(null)
this.b.bh(null)},
$S:0}
A.ao.prototype={
bP(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.ag(s,t.bG.a(this.d),a.a,t.y,t.K)},
bJ(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.C.b(q))p=l.bt(l,q,m,a.b,o,n,t.l)
else p=l.ag(l,t.v.a(q),m,o,n)
try{o=r.$ti.h("2/").a(p)
return o}catch(s){if(t.b7.b(A.Y(s))){if((r.c&1)!==0)throw A.e(A.co("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.e(A.co("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.y.prototype={
ar(a,b,c){var s,r,q,p=this.$ti
p.u(c).h("1/(2)").a(a)
s=$.t
if(s===B.l){if(b!=null&&!t.C.b(b)&&!t.v.b(b))throw A.e(A.cp(b,"onError",u.c))}else{r=p.c
a=s.aO(s,c.h("@<0/>").u(r).h("1(2)").a(a),c.h("0/"),r)
if(b!=null)b=A.iq(b,s)}q=new A.y(s,c.h("y<0>"))
r=b==null?1:3
this.a4(new A.ao(q,r,a,b,p.h("@<1>").u(c).h("ao<1,2>")))
return q},
bT(a,b){return this.ar(a,null,b)},
aR(a,b,c){var s,r=this.$ti
r.u(c).h("1/(2)").a(a)
s=new A.y($.t,c.h("y<0>"))
this.a4(new A.ao(s,19,a,b,r.h("@<1>").u(c).h("ao<1,2>")))
return s},
bu(a){this.a=this.a&1|16
this.c=a},
X(a){this.a=a.a&30|this.a&1
this.c=a.c},
a4(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.a4(a)
return}r.X(s)}q=r.b
q.R(q,new A.d6(r,a))}},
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
return}m.X(n)}l.a=m.Z(a)
s=m.b
s.R(s,new A.db(l,m))}},
P(){var s=t.F.a(this.c)
this.c=null
return this.Z(s)},
Z(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
bh(a){var s,r=this,q=r.$ti
q.h("1/").a(a)
if(q.h("a7<1>").b(a))A.d9(a,r,!0)
else{s=r.P()
q.c.a(a)
r.a=8
r.c=a
A.ap(r,s)}},
aF(a){var s,r=this
r.$ti.c.a(a)
s=r.P()
r.a=8
r.c=a
A.ap(r,s)},
bi(a){var s=this.P()
this.X(a)
A.ap(this,s)},
a6(a){var s=this.P()
this.bu(a)
A.ap(this,s)},
be(a){var s=this.$ti
s.h("1/").a(a)
if(s.h("a7<1>").b(a)){this.aE(a)
return}this.bf(a)},
bf(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.R(s,new A.d8(r,a))},
aE(a){A.d9(this.$ti.h("a7<1>").a(a),this,!1)
return},
aD(a){var s
this.a^=2
s=this.b
s.R(s,new A.d7(this,a))},
$ia7:1}
A.d6.prototype={
$0(){A.ap(this.a,this.b)},
$S:0}
A.db.prototype={
$0(){A.ap(this.b,this.a.a)},
$S:0}
A.da.prototype={
$0(){A.d9(this.a.a,this.b,!0)},
$S:0}
A.d8.prototype={
$0(){this.a.aF(this.b)},
$S:0}
A.d7.prototype={
$0(){this.a.a6(this.b)},
$S:0}
A.de.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.ah(p,t.O.a(q.d),t.z)}catch(o){s=A.Y(o)
r=A.aw(o)
if(k.c&&t.n.a(k.b.a.c).a===s){q=k.a
q.c=t.n.a(k.b.a.c)}else{q=s
p=r
if(p==null)p=A.dS(q)
n=k.a
n.c=new A.Q(q,p)
q=n}q.b=!0
return}if(j instanceof A.y&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=t.n.a(j.c)
q.b=!0}return}if(j instanceof A.y){m=k.b.a
l=new A.y(m.b,m.$ti)
j.ar(new A.df(l,m),new A.dg(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.df.prototype={
$1(a){this.a.bi(this.b)},
$S:4}
A.dg.prototype={
$2(a,b){A.bw(a)
t.l.a(b)
this.a.a6(new A.Q(a,b))},
$S:14}
A.dd.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.ag(l,o.h("2/(1)").a(p.d),m,o.h("2/"),n)}catch(k){s=A.Y(k)
r=A.aw(k)
q=s
p=r
if(p==null)p=A.dS(q)
o=this.a
o.c=new A.Q(q,p)
o.b=!0}},
$S:0}
A.dc.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=t.n.a(l.a.a.c)
p=l.b
if(p.a.bP(s)&&p.a.e!=null){p.c=p.a.bJ(s)
p.b=!1}}catch(o){r=A.Y(o)
q=A.aw(o)
p=t.n.a(l.a.a.c)
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.dS(p)
m=l.b
m.c=new A.Q(p,n)
p=m}p.b=!0}},
$S:0}
A.c7.prototype={}
A.cg.prototype={}
A.cZ.prototype={
bS(a){var s,r,q,p,o=this
t.M.a(a)
try{q=o.ah(o,a,t.H)
return q}catch(p){s=A.Y(p)
r=A.aw(p)
o.ab(o,s,r)}},
aT(a,b){return new A.d0(this,this.aN(this,b.h("0()").a(a),b),b)},
bA(a){return new A.d_(this,this.aN(this,t.M.a(a),t.H))},
ab(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.ir(b,c)
return}r=s.gau()
q=r.gc0()
p=$.t
try{$.t=q
s.bI(r,r.gaf(),a,b,c)
$.t=p}catch(m){o=A.Y(m)
n=A.aw(m)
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
R(a,b){A.is(a,t.M.a(b))
return},
aG(a,b,c){t.M.a(c)
return A.eM(b,B.l!==a?a.aT(c,t.H):c)}}
A.d0.prototype={
$0(){var s=this.a
return s.ah(s,this.b,this.c)},
$S(){return this.c.h("0()")}}
A.d_.prototype={
$0(){return this.a.bS(this.b)},
$S:0}
A.dy.prototype={
$0(){A.h2(this.a,this.b)},
$S:0}
A.i.prototype={
gB(a){return new A.a1(a,this.gl(a),A.ax(a).h("a1<i.E>"))},
M(a,b){return this.m(a,b)},
gC(a){return this.gl(a)===0},
gT(a){return!this.gC(a)},
a0(a,b){return new A.a_(a,A.ax(a).h("@<i.E>").u(b).h("a_<1,2>"))},
aU(a,b,c,d){var s,r,q=A.ax(a)
q.h("i.E?").a(d)
s=d==null?q.h("i.E").a(d):d
A.eH(b,c,this.gl(a))
for(r=b;r<c;++r)this.j(a,r,s)},
i(a){return A.ez(a,"[","]")}}
A.C.prototype={
I(a,b){var s,r,q,p=A.P(this)
p.h("~(C.K,C.V)").a(b)
for(s=this.gN(),s=s.gB(s),p=p.h("C.V");s.q();){r=s.gt()
q=this.m(0,r)
b.$2(r,q==null?p.a(q):q)}},
gl(a){var s=this.gN()
return s.gl(s)},
gC(a){var s=this.gN()
return s.gC(s)},
i(a){return A.e0(this)},
$iX:1}
A.cN.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.r(a)
r.a=(r.a+=s)+": "
s=A.r(b)
r.a+=s},
$S:6}
A.cc.prototype={
m(a,b){var s,r=this.b
if(r==null)return this.c.m(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.bq(b):s}},
gl(a){return this.b==null?this.c.a:this.Y().length},
gC(a){return this.gl(0)===0},
gN(){if(this.b==null){var s=this.c
return new A.am(s,A.P(s).h("am<1>"))}return new A.cd(this)},
I(a,b){var s,r,q,p,o=this
t.cQ.a(b)
if(o.b==null)return o.c.I(0,b)
s=o.Y()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.dx(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.e(A.aS(o))}},
Y(){var s=t.aL.a(this.c)
if(s==null)s=this.c=A.m(Object.keys(this.a),t.s)
return s},
bq(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.dx(this.a[a])
return this.b[a]=s}}
A.cd.prototype={
gl(a){return this.a.gl(0)},
M(a,b){var s=this.a
if(s.b==null)s=s.gN().M(0,b)
else{s=s.Y()
if(!(b<s.length))return A.a(s,b)
s=s[b]}return s},
gB(a){var s=this.a
if(s.b==null){s=s.gN()
s=s.gB(s)}else{s=s.Y()
s=new J.Z(s,s.length,A.T(s).h("Z<1>"))}return s}}
A.bD.prototype={}
A.bF.prototype={}
A.b3.prototype={
i(a){var s=A.bG(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.bM.prototype={
i(a){return"Cyclic error in JSON stringify"}}
A.cH.prototype={
bC(a,b){var s=A.io(a,this.gbD().a)
return s},
ak(a,b){var s=A.hy(a,this.gbE().b,null)
return s},
gbE(){return B.aa},
gbD(){return B.a9}}
A.cJ.prototype={}
A.cI.prototype={}
A.dj.prototype={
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
if(a==null?p==null:a===p)throw A.e(new A.bM(a,null))}B.b.n(s,a)},
a2(a){var s,r,q,p,o=this
if(o.b0(a))return
o.a5(a)
try{s=o.b.$1(a)
if(!o.b0(s)){q=A.eC(a,null,o.gaI())
throw A.e(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.Y(p)
q=A.eC(a,r,o.gaI())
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
return!0}else if(t.h.b(a)){q.a5(a)
r=q.bX(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
bW(a){var s,r,q=this.c
q.a+="["
s=J.av(a)
if(s.gT(a)){this.a2(s.m(a,0))
for(r=1;r<s.gl(a);++r){q.a+=","
this.a2(s.m(a,r))}}q.a+="]"},
bX(a){var s,r,q,p,o,n,m=this,l={}
if(a.gC(a)){m.c.a+="{}"
return!0}s=a.gl(a)*2
r=A.cM(s,null,t.X)
q=l.a=0
l.b=!0
a.I(0,new A.dk(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.b1(A.U(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.a2(r[n])}p.a+="}"
return!0}}
A.dk.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.b.j(s,r.a++,a)
B.b.j(s,r.a++,b)},
$S:6}
A.di.prototype={
gaI(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.ak.prototype={
J(a,b){if(b==null)return!1
return b instanceof A.ak},
gv(a){return B.a.gv(0)},
aj(a,b){t.d.a(b)
return 0},
i(a){return"0:00:00."+B.d.bQ(B.a.i(0),6,"0")},
$iR:1}
A.c8.prototype={
i(a){return this.a7()},
$icD:1}
A.n.prototype={
gV(){return A.hg(this)}}
A.bz.prototype={
i(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.bG(s)
return"Assertion failed"}}
A.a2.prototype={}
A.W.prototype={
ga9(){return"Invalid argument"+(!this.a?"(s)":"")},
ga8(){return""},
i(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+p,n=s.ga9()+q+o
if(!s.a)return n
return n+s.ga8()+": "+A.bG(s.gap())},
gap(){return this.b}}
A.aJ.prototype={
gap(){return A.f3(this.b)},
ga9(){return"RangeError"},
ga8(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.r(q):""
else if(q==null)s=": Not greater than or equal to "+A.r(r)
else if(q>r)s=": Not in inclusive range "+A.r(r)+".."+A.r(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.r(r)
return s}}
A.bH.prototype={
gap(){return A.O(this.b)},
ga9(){return"RangeError"},
ga8(){if(A.O(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gl(a){return this.f}}
A.bh.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.c2.prototype={
i(a){return"UnimplementedError: "+this.a}}
A.bY.prototype={
i(a){return"Bad state: "+this.a}}
A.bE.prototype={
i(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.bG(s)+"."}}
A.bU.prototype={
i(a){return"Out of Memory"},
gV(){return null},
$in:1}
A.bg.prototype={
i(a){return"Stack Overflow"},
gV(){return null},
$in:1}
A.d5.prototype={
i(a){return"Exception: "+this.a}}
A.cE.prototype={
i(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=B.d.K(q,0,75)+"..."
return r+"\n"+q}else return r}}
A.d.prototype={
a0(a,b){return A.fR(this,A.P(this).h("d.E"),b)},
gl(a){var s,r=this.gB(this)
for(s=0;r.q();)++s
return s},
gC(a){return!this.gB(this).q()},
gT(a){return!this.gC(this)},
M(a,b){var s,r=this.gB(this)
for(s=b;r.q();){if(s===0)return r.gt();--s}throw A.e(A.ex(b,b-s,this,"index"))},
i(a){return A.h7(this,"(",")")}}
A.x.prototype={
gv(a){return A.k.prototype.gv.call(this,0)},
i(a){return"null"}}
A.k.prototype={$ik:1,
J(a,b){return this===b},
gv(a){return A.bd(this)},
i(a){return"Instance of '"+A.bW(this)+"'"},
gA(a){return A.iM(this)},
toString(){return this.i(this)}}
A.cj.prototype={
i(a){return""},
$iab:1}
A.cV.prototype={
ga1(){var s,r=this.b
if(r==null)r=$.e2.$0()
s=r-this.a
if($.el()===1000)return s
return B.a.p(s,1000)}}
A.aK.prototype={
gl(a){return this.a.length},
i(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$ihn:1}
A.cb.prototype={
U(a){if(a<=0||a>4294967296)throw A.e(A.eG(u.g+a))
return Math.random()*a>>>0},
aX(){return Math.random()},
$ie3:1}
A.cf.prototype={
b8(a){var s,r,q,p,o,n,m,l=this,k=4294967296
do{s=a>>>0
a=B.a.p(a-s,k)
r=a>>>0
a=B.a.p(a-r,k)
q=(~s>>>0)+(s<<21>>>0)
p=q>>>0
r=(~r>>>0)+((r<<21|s>>>11)>>>0)+B.a.p(q-p,k)>>>0
q=((p^(p>>>24|r<<8))>>>0)*265
s=q>>>0
r=((r^r>>>24)>>>0)*265+B.a.p(q-s,k)>>>0
q=((s^(s>>>14|r<<18))>>>0)*21
s=q>>>0
r=((r^r>>>14)>>>0)*21+B.a.p(q-s,k)>>>0
s=(s^(s>>>28|r<<4))>>>0
r=(r^r>>>28)>>>0
q=(s<<31>>>0)+s
p=q>>>0
o=B.a.p(q-p,k)
q=l.a*1037
n=l.a=q>>>0
m=l.b*1037+B.a.p(q-n,k)>>>0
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
s.b=B.a.p(o-n+(q-p)+(m-r),4294967296)>>>0},
U(a){var s,r,q,p=this
if(a<=0||a>4294967296)throw A.e(A.eG(u.g+a))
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
$ie3:1}
A.G.prototype={
a7(){return"PieceType."+this.b}}
A.bc.prototype={
a7(){return"PieceColor."+this.b}}
A.z.prototype={
J(a,b){if(b==null)return!1
return b instanceof A.z&&b.a===this.a&&b.b===this.b},
gv(a){return A.eD(this.a,this.b,B.G)}}
A.L.prototype={
gaZ(){var s,r,q,p=this.a,o="abcdefgh"[B.a.E(p,8)]
p=B.a.p(p,8)
s=this.b
r="abcdefgh"[B.a.E(s,8)]
s=B.a.p(s,8)
q=this.d
if(q==null)q=""
else{q=B.aw.m(0,q)
q.toString}return o+(p+1)+(r+(s+1))+q},
J(a,b){if(b==null)return!1
return b instanceof A.L&&b.a===this.a&&b.b===this.b&&b.d==this.d},
gv(a){return A.eD(this.a,this.b,this.d)},
i(a){return this.gaZ()}}
A.aB.prototype={
gbO(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2=this,a3=a2.x
if(a3==null){a3=A.m([],t.r)
for(s=a2.br(),r=s.length,q=a2.e,p=a2.d,o=t.p,n=a2.c,m=t.y,l=a2.a,k=t.w,j=0;j<s.length;s.length===r||(0,A.cm)(s),++j){i=s[j]
h=A.cL(l,k)
g=a2.b
f=A.cL(n,m)
e=A.cL(p,o)
d=a2.f
c=a2.r
b=a2.w
a=new A.aB(h,g,f,e,q,d,c,b)
a.bd(i)
g=a2.b
a0=B.b.bL(h,new A.z(B.j,g))
a1=a0<0?null:a0
if(a1!=null)h=a.aV(a1,g===B.c?B.f:B.c)
else h=!1
if(!h)a3.push(i)}a2.x=a3}return a3},
aV(a,b){var s,r,q,p,o,n,m,l,k,j,i=B.a.E(a,8),h=B.a.p(a,8),g=new A.cB(this),f=new A.cC(b),e=h+(b===B.c?-1:1)
if(f.$2(g.$2(i-1,e),B.k)||f.$2(g.$2(i+1,e),B.k))return!0
for(s=0;s<8;++s){r=B.C[s]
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
if(a.f){r=B.a.p(f,8)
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
B.b.j(g,B.a.p(f,8)*8+e,h)}g=s.a
if(g===B.j){k=s.b===B.c?0:2
e=i.c
B.b.j(e,k+1,!1)
B.b.j(e,k,!1)}for(e=i.d,s=a.b,q=i.c,k=0;k<4;++k){if(!(k<e.length))return A.a(e,k)
p=e[k]
j=(k<2?0:7)*8+p
if(f===j||s===j)B.b.j(q,k,!1)}g=g===B.k
i.f=g&&Math.abs(B.a.p(s,8)-B.a.p(f,8))===2?B.a.p(f+s,2):h
i.r=g||a.c!=null?0:i.r+1
g=i.b
if(g===B.f)++i.w
i.b=g===B.c?B.f:B.c
i.x=null},
br(){var s,r,q,p,o,n,m,l,k,j,i=this,h=A.m([],t.r),g=i.b,f=new A.cz()
for(s=i.a,r=0;r<64;++r){if(!(r<s.length))return A.a(s,r)
q=s[r]
if(q==null||q.b!==g)continue
p=B.a.E(r,8)
o=B.a.p(r,8)
n=new A.cy(i,g,h,r)
m=new A.cA(i,p,o,f,n)
switch(q.a.a){case 0:for(l=0;l<8;++l){k=B.m[l]
if(f.$2(p+k[0],o+k[1])){j=k[0]
n.$1((o+k[1])*8+(p+j))}}i.bb(r,h)
break
case 4:for(l=0;l<8;++l){k=B.C[l]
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
r=B.a.p(a,8)
q=b.b
p=q===B.c
o=p?1:-1
n=p?1:6
m=new A.cx(p?7:0,c,a)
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
if(B.a.p(a9,8)!==q)return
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
if(!J.a5(m[e],o))continue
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
B.b.n(b0,new A.L(a9,s?e:d,null,null,!1,!0,h))}}}
A.cB.prototype={
$2(a,b){var s,r
if(a<0||a>7||b<0||b>7)s=null
else{s=this.a.a
r=b*8+a
if(!(r>=0&&r<s.length))return A.a(s,r)
r=s[r]
s=r}return s},
$S:15}
A.cC.prototype={
$2(a,b){return a!=null&&a.b===this.a&&a.a===b},
$S:16}
A.cz.prototype={
$2(a,b){return a>=0&&a<8&&b>=0&&b<8},
$S:17}
A.cy.prototype={
$1(a){var s,r=this,q=r.a.a
if(!(a>=0&&a<q.length))return A.a(q,a)
s=q[a]
if(s==null||s.b!==r.b)B.b.n(r.c,new A.L(r.d,a,s,null,!1,!1,!1))},
$S:18}
A.cA.prototype={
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
A.cx.prototype={
$3$captured$ep(a,b,c){var s,r,q,p=this
if(B.a.p(a,8)===p.a)for(s=p.b,r=p.c,q=0;q<4;++q)B.b.n(s,new A.L(r,a,b,B.al[q],!1,!1,!1))
else B.b.n(p.b,new A.L(p.c,a,b,null,c,!1,!1))},
$1(a){return this.$3$captured$ep(a,null,!1)},
$2$captured(a,b){return this.$3$captured$ep(a,b,!1)},
$S:20}
A.E.prototype={}
A.ac.prototype={
a7(){return"ThinkTime."+this.b}}
A.aU.prototype={}
A.aL.prototype={}
A.cq.prototype={
S(a,b,c,d,e){return this.bF(a,b,t.c.a(c),d,e)},
bF(c0,c1,c2,c3,c4){var s=0,r=A.fe(t.J),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9
var $async$S=A.fh(function(c5,c6){if(c5===1){o.push(c6)
s=p}for(;;)A:switch(s){case 0:b8=c0.gbO()
if(b8.length===0){q=null
s=1
break}n.ch=A.fk()
a=c1.x
s=a>0&&n.a.aX()<a?3:4
break
case 3:s=5
return A.e7(A.ew(B.x,t.H),$async$S)
case 5:a=n.a.U(b8.length)
if(!(a>=0&&a<b8.length)){q=A.a(b8,a)
s=1
break}q=new A.aU(b8[a],0,0,0)
s=1
break
case 4:n.Q=A.eJ(c0)
for(a=c2.length,a0=0;a0<c2.length;c2.length===a||(0,A.cm)(c2),++a0){a1=c2[a0]
if(a1===c0||n.Q.cy>900)continue
a2=A.eJ(a1)
a3=n.Q
a4=a3.CW
a5=a3.cy
a6=a2.x
a4.$flags&2&&A.c(a4)
if(!(a5>=0&&a5<2048)){q=A.a(a4,a5)
s=1
break A}a4[a5]=a6
a6=a3.cx
a4=a2.y
a6.$flags&2&&A.c(a6)
a6[a5]=a4
a3.cy=a5+1}a=new A.cV()
$.el()
a3=$.e2.$0()
a.a=a3
a.b=null
n.as=a
a=B.t.bR(c1.r*c4.e)
n.at=a
if(c3!=null&&c3<a)n.at=A.O(Math.max(50,c3))
n.ax=c1.y
n.ay=0
B.h.aU(n.r,0,272,0)
for(a=n.w,a3=a.$flags|0,a7=0;a7<8192;++a7){a4=B.a.k(a[a7],3)
a3&2&&A.c(a)
a[a7]=a4}a8=n.Q.aw(0)
a=t.t
m=A.m([],a)
for(a7=0;a7<a8;++a7){a3=n.Q
a4=a3.db
if(!(a7<34816)){q=A.a(a4,a7)
s=1
break A}a9=a4[a7]
if(a3.aW(a9)){n.Q.O(a9)
J.eo(m,a9)}}a3=t.p
a3=A.hd(a3,a3)
for(a4=m,a5=a4.length,a6=n.a,b0=c1.w,b1=2*b0,b2=b1+1,b3=b0===0,a0=0;a0<a4.length;a4.length===a5||(0,A.cm)(a4),++a0){a9=a4[a0]
a3.j(0,a9,b3?0:a6.U(b2)-b0)}l=a3
m=n.bw(m)
k=null
j=0
i=0
h=1
a3=c1.f
a4=t.H
b0=b0<=0
case 6:a5=h
if(typeof a5!=="number"){q=a5.bZ()
s=1
break}if(!(a5<=a3)){s=7
break}b4={}
b4.a=null
g=-32e3
f=!1
p=9
e=0
case 12:a5=e
a6=J.cn(m)
if(typeof a5!=="number"){q=a5.c_()
s=1
break}if(!(a5<a6)){s=13
break}d=J.ah(m,e)
n.ac(d)
c=null
if(!b0||J.a5(e,0)){a5=h
if(typeof a5!=="number"){q=a5.W()
s=1
break}a6=g
if(typeof a6!=="number"){q=a6.W()
s=1
break}c=-n.G(a5-1,-32e3,-(a6-b1),1,!0)}else{a5=h
if(typeof a5!=="number"){q=a5.W()
s=1
break}c=-n.G(a5-1,J.dQ(g)-1,J.dQ(g),1,!0)
a5=c
a6=g
if(typeof a5!=="number"){q=a5.a3()
s=1
break}if(typeof a6!=="number"){q=A.ee(a6)
s=1
break}if(a5>a6){a5=h
if(typeof a5!=="number"){q=a5.W()
s=1
break}c=-n.G(a5-1,-32e3,J.dQ(g),1,!0)}}n.Q.O(d)
a5=c
a6=J.ah(l,d)
a6.toString
if(typeof a5!=="number"){q=a5.av()
s=1
break}c=a5+a6
a5=c
a6=g
if(typeof a5!=="number"){q=a5.a3()
s=1
break}if(typeof a6!=="number"){q=A.ee(a6)
s=1
break}if(a5>a6){g=c
b4.a=d}if(J.a5(e,0))f=!0
s=14
return A.e7(A.ew(B.x,a4),$async$S)
case 14:if(n.ch.$0()){q=null
s=1
break}a5=h
if(typeof a5!=="number"){q=a5.a3()
s=1
break}if(a5>1&&n.as.ga1()>n.at)throw A.e(new A.aL())
a5=e
if(typeof a5!=="number"){q=a5.av()
s=1
break}e=a5+1
s=12
break
case 13:p=2
s=11
break
case 9:p=8
b9=o.pop()
if(A.Y(b9) instanceof A.aL){for(a=n.y,a3=n.z;a4=n.Q.z,a4>0;){b=a4-1
a4=B.b.m(a3,b)
a5=n.Q
if(a4)a5.b_()
else a5.O(B.b.m(a,b))}a=b4.a
if(a!=null)a3=k==null||f
else a3=!1
if(a3){k=a
j=g
i=h}if(k==null)k=J.ep(m)
s=7
break}else throw b9
s=11
break
case 8:s=2
break
case 11:if(n.ch.$0()){q=null
s=1
break}b6=b4.a
if(b6==null)b6=b4.a=J.ep(m)
k=b6
j=g
i=h
a5=A.m([b6],a)
a6=m
b2=A.T(a6)
B.b.bz(a5,new A.bi(a6,b2.h("u(1)").a(new A.cu(b4)),b2.h("bi<1>")))
m=a5
if(J.fH(g)>29e3){s=7
break}if(n.as.ga1()>n.at*0.55){s=7
break}a5=h
if(typeof a5!=="number"){q=a5.av()
s=1
break}h=a5+1
s=6
break
case 7:a=k
a.toString
b7=(B.a.k(a,15)&2)!==0?B.b.am(b8,new A.cv(a)):B.b.am(b8,new A.cw(a))
q=new A.aU(b7,j,i,n.ay)
s=1
break
case 1:return A.f6(q,r)
case 2:return A.f5(o.at(-1),r)}})
return A.f7($async$S,r)},
bw(a){var s,r,q,p=this
t.L.a(a)
s=p.Q
s===$&&A.B()
r=s.x&524287
q=p.b[r]===s.y?p.c[r]:0
s=A.cL(a,t.p)
B.b.b4(s,new A.cs(new A.ct(p,q)))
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
s=s.ga1()
r=b3.at
r===$&&A.B()
s=s>r||b3.ch.$0()}else s=!1
if(s)throw A.e(new A.aL())
s=b3.Q
s===$&&A.B()
q=b6-b5>1
if(s.w>=100||s.bN())return 0
if(b7>=128)return A.cr(s)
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
return r?b3.aL(b5,b6,b7,0):A.cr(s)}l=s.x&524287
r=b3.b
if(r[l]===s.y&&b3.f[l]!==0){k=b3.c[l]
if(!q&&b3.e[l]>=b4){j=b3.d[l]
if(j>29e3)j-=b7
if(j<-29e3)j+=b7
i=b3.f[l]
n=!0
if(i!==1)if(!(i===2&&j>=b6))n=i===3&&j<=b5
if(n)return j}}else k=0
if(!q&&!m){h=A.cr(s)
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
if(e>=0){n=$.D()
e&=7
c=s.x=(c^n.x[e])>>>0
e=s.y=(b^n.y[e])>>>0
n=c}else{e=b
n=c}s.r=-1
s.w=d+1
s.e^=1
d=$.D()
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
a6=s.a_(a5)===0&&(B.a.k(a5,12)&7)===0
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
s=s.ga1()
r=h.at
r===$&&A.B()
r=s>r
s=r}else s=!1
if(s)throw A.e(new A.aL())
s=h.Q
s===$&&A.B()
q=A.cr(s)
if(q>=b)return q
if(q>a)a=q
if(d>10||c>=128)return a
p=c*256
o=s.az(p,!0)
h.aP(p,o,0,c)
for(r=-b,n=c+1,m=d+1,l=p;l<o;++l){k=h.aJ(l,o)
if((B.a.k(k,12)&7)===0){j=s.a_(k)&7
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
else{h=c.a_(j)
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
A.cu.prototype={
$1(a){return A.O(a)!==this.a.a},
$S:21}
A.cv.prototype={
$1(a){t.D.a(a)
return a.f&&a.r===((B.a.k(this.a,6)&7)===6)},
$S:7}
A.cw.prototype={
$1(a){var s
t.D.a(a)
s=this.a
return a.a===(s&63)&&a.b===(B.a.k(s,6)&63)&&A.fU(a.d)===(B.a.k(s,12)&7)},
$S:7}
A.ct.prototype={
$1(a){var s,r
if(a===this.b)return 16777216
s=this.a.Q
s===$&&A.B()
r=s.a_(a)
if(r===0)s=0
else{s=r&7
if(!(s<7))return A.a(B.e,s)
s=1000+B.e[s]}return s},
$S:22}
A.cs.prototype={
$2(a,b){var s,r
A.O(a)
s=this.a
r=s.$1(A.O(b))
s=s.$1(a)
if(typeof r!=="number")return r.W()
if(typeof s!=="number")return A.ee(s)
return r-s},
$S:23}
A.dF.prototype={
$1(a){return t.Y.a(a).a===this.a.m(0,"level")},
$S:24}
A.dl.prototype={
b9(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
for(s=e.a,r=e.b,q=e.c,p=0;p<64;++p){o=new A.dn(B.a.E(p,8),B.a.p(p,8))
B.b.n(s,o.$1(B.C))
B.b.n(r,o.$1(B.m))
B.b.n(q[0],o.$1(B.af))
B.b.n(q[1],o.$1(B.ak))}for(s=e.d,r=t.t,q=t.S,n=0;n<8;++n){m=B.ah[n]
l=A.m([],q)
for(p=0;p<64;++p){k=A.m([],r)
j=B.a.E(p,8)+m[0]
i=B.a.p(p,8)+m[1]
for(;;){if(!(j>=0&&j<8&&i>=0&&i<8))break
B.b.n(k,i*8+j)
j+=m[0]
i+=m[1]}B.b.n(l,k)}B.b.n(s,l)}h=new A.cf()
h.b8(20261211)
g=new A.dm(h)
for(s=e.e,r=e.f,f=0;f<1024;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}for(s=e.r,r=e.w,f=0;f<16;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}for(s=e.x,r=e.y,f=0;f<8;++f){B.h.j(s,f,g.$0())
B.h.j(r,f,g.$0())}s=A.O(g.$0())
e.z!==$&&A.fr()
e.z=s
s=A.O(g.$0())
e.Q!==$&&A.fr()
e.Q=s}}
A.dn.prototype={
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
A.dm.prototype={
$0(){var s=this.a
return(s.U(65536)<<16|s.U(65536))>>>0},
$S:1}
A.cT.prototype={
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
if(o!==0){n=$.D()
m=n.e
l=o*64+p
if(!(l>=0&&l<1024))return A.a(m,l)
r^=m[l]
q^=n.f[l]}}s=$.D()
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
ai(a,b){var s,r,q,p,o,n,m,l,k,j,i=this.a,h=b<<3,g=(h|1)>>>0,f=$.D().c,e=b^1
if(!(e<2))return A.a(f,e)
e=f[e]
if(!(a>=0&&a<e.length))return A.a(e,a)
e=e[a]
f=e.length
s=0
for(;s<f;++s){r=e[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===g)return!0}q=(h|2)>>>0
f=$.D().a
if(!(a<f.length))return A.a(f,a)
f=f[a]
e=f.length
s=0
for(;s<e;++s){r=f[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===q)return!0}p=(h|6)>>>0
f=$.D().b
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
h=$.D().d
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
a8[e]=(p|i+m<<6|131072)>>>0}else q=e}h=$.D().c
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
case 2:h=$.D().a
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
case 6:h=$.D().b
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
for(a5=a3;a5<a4;++a5){h=$.D().d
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
H(a,b){var s=this,r=s.x,q=$.D(),p=q.e,o=a*64+b
if(!(o>=0&&o<1024))return A.a(p,o)
s.x=(r^p[o])>>>0
s.y=(s.y^q.f[o])>>>0},
a_(a){var s=B.a.k(a,15)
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
aH(a,b,c,d,e,f,g){var s,r,q,p,o,n=this,m=n.x,l=$.D(),k=l.r,j=n.f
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
A.dL.prototype={
$1(a){A.dE(this.a,A.U(A.du(a).data)).bT(new A.dK(),t.H)},
$S:26}
A.dK.prototype={
$1(a){A.U(a)
return A.du(v.G.self).postMessage(a)},
$S:27};(function aliases(){var s=J.aa.prototype
s.b6=s.i})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1
s(J,"i7","h8",28)
r(A,"il","hf",1)
q(A,"iD","hu",2)
q(A,"iE","hv",2)
q(A,"iF","hw",2)
r(A,"fj","iw",0)
q(A,"iI","hZ",3)
r(A,"fk","fT",29)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.k,null)
q(A.k,[A.dX,J.bI,A.bf,J.Z,A.d,A.aR,A.n,A.cU,A.a1,A.bj,A.F,A.aC,A.a6,A.cW,A.cO,A.aV,A.bq,A.C,A.cK,A.b4,A.aZ,A.ce,A.c5,A.c_,A.ci,A.S,A.ca,A.ck,A.dp,A.c6,A.Q,A.ao,A.y,A.c7,A.cg,A.cZ,A.i,A.bD,A.bF,A.dj,A.ak,A.c8,A.bU,A.bg,A.d5,A.cE,A.x,A.cj,A.cV,A.aK,A.cb,A.cf,A.z,A.L,A.aB,A.E,A.aU,A.aL,A.cq,A.dl,A.cT])
q(J.bI,[J.bK,J.aX,J.b0,J.b_,J.b1,J.aE,J.a8])
q(J.b0,[J.aa,J.p,A.aH,A.b9])
q(J.aa,[J.bV,J.ad,J.a9])
r(J.bJ,A.bf)
r(J.cG,J.p)
q(J.aE,[J.aD,J.aY])
q(A.d,[A.ae,A.h,A.bi,A.c4,A.ch])
q(A.ae,[A.aj,A.bv])
r(A.bl,A.aj)
r(A.bk,A.bv)
r(A.a_,A.bk)
q(A.n,[A.aF,A.a2,A.bL,A.c3,A.bX,A.c9,A.b3,A.bz,A.W,A.bh,A.c2,A.bY,A.bE])
q(A.h,[A.an,A.am])
q(A.aC,[A.aT,A.aW])
q(A.a6,[A.bB,A.bC,A.c1,A.dG,A.dI,A.d2,A.d1,A.dv,A.df,A.cy,A.cA,A.cx,A.cu,A.cv,A.cw,A.ct,A.dF,A.dn,A.dL,A.dK])
q(A.bB,[A.cQ,A.d3,A.d4,A.dq,A.cF,A.d6,A.db,A.da,A.d8,A.d7,A.de,A.dd,A.dc,A.d0,A.d_,A.dy,A.dm])
r(A.bb,A.a2)
q(A.c1,[A.bZ,A.aA])
q(A.C,[A.a0,A.cc])
r(A.b2,A.a0)
q(A.bC,[A.dH,A.dw,A.dz,A.dg,A.cN,A.dk,A.cB,A.cC,A.cz,A.cs])
q(A.b9,[A.bN,A.aI])
q(A.aI,[A.bm,A.bo])
r(A.bn,A.bm)
r(A.b7,A.bn)
r(A.bp,A.bo)
r(A.b8,A.bp)
q(A.b7,[A.bO,A.bP])
q(A.b8,[A.bQ,A.b5,A.b6,A.bR,A.bS,A.ba,A.bT])
r(A.br,A.c9)
r(A.cd,A.an)
r(A.bM,A.b3)
r(A.cH,A.bD)
q(A.bF,[A.cJ,A.cI])
r(A.di,A.dj)
q(A.W,[A.aJ,A.bH])
q(A.c8,[A.G,A.bc,A.ac])
s(A.bv,A.i)
s(A.bm,A.i)
s(A.bn,A.F)
s(A.bo,A.i)
s(A.bp,A.F)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{b:"int",j:"double",H:"num",o:"String",u:"bool",x:"Null",f:"List",k:"Object",X:"Map",q:"JSObject"},mangledNames:{},types:["~()","b()","~(~())","@(@)","x(@)","x()","~(k?,k?)","u(L)","@(@,o)","@(o)","x(~())","~(@)","x(@,ab)","~(b,@)","x(k,ab)","z?(b,b)","u(z?,G)","u(b,b)","~(b)","~(f<f<b>>)","~(b{captured:z?,ep:u})","u(b)","b(b)","b(b,b)","u(E)","f<b>(f<f<b>>)","x(q)","~(o)","b(@,@)","u()"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.hP(v.typeUniverse,JSON.parse('{"a9":"aa","bV":"aa","ad":"aa","j8":"aH","bK":{"u":[],"l":[]},"aX":{"x":[],"l":[]},"b0":{"q":[]},"aa":{"q":[]},"p":{"f":["1"],"h":["1"],"q":[],"d":["1"]},"bJ":{"bf":[]},"cG":{"p":["1"],"f":["1"],"h":["1"],"q":[],"d":["1"]},"Z":{"M":["1"]},"aE":{"j":[],"H":[],"R":["H"]},"aD":{"j":[],"b":[],"H":[],"R":["H"],"l":[]},"aY":{"j":[],"H":[],"R":["H"],"l":[]},"a8":{"o":[],"R":["o"],"cP":[],"l":[]},"ae":{"d":["2"]},"aR":{"M":["2"]},"aj":{"ae":["1","2"],"d":["2"],"d.E":"2"},"bl":{"aj":["1","2"],"ae":["1","2"],"h":["2"],"d":["2"],"d.E":"2"},"bk":{"i":["2"],"f":["2"],"ae":["1","2"],"h":["2"],"d":["2"]},"a_":{"bk":["1","2"],"i":["2"],"f":["2"],"ae":["1","2"],"h":["2"],"d":["2"],"i.E":"2","d.E":"2"},"aF":{"n":[]},"h":{"d":["1"]},"an":{"h":["1"],"d":["1"]},"a1":{"M":["1"]},"bi":{"d":["1"],"d.E":"1"},"bj":{"M":["1"]},"aC":{"X":["1","2"]},"aT":{"aC":["1","2"],"X":["1","2"]},"aW":{"aC":["1","2"],"X":["1","2"]},"bb":{"a2":[],"n":[]},"bL":{"n":[]},"c3":{"n":[]},"bq":{"ab":[]},"a6":{"al":[]},"bB":{"al":[]},"bC":{"al":[]},"c1":{"al":[]},"bZ":{"al":[]},"aA":{"al":[]},"bX":{"n":[]},"a0":{"C":["1","2"],"dZ":["1","2"],"X":["1","2"],"C.K":"1","C.V":"2"},"am":{"h":["1"],"d":["1"],"d.E":"1"},"b4":{"M":["1"]},"b2":{"a0":["1","2"],"C":["1","2"],"dZ":["1","2"],"X":["1","2"],"C.K":"1","C.V":"2"},"aZ":{"hj":[],"cP":[]},"ce":{"be":[],"aG":[]},"c4":{"d":["be"],"d.E":"be"},"c5":{"M":["be"]},"c_":{"aG":[]},"ch":{"d":["aG"],"d.E":"aG"},"ci":{"M":["aG"]},"aH":{"q":[],"l":[]},"b9":{"q":[]},"bN":{"q":[],"l":[]},"aI":{"I":["1"],"q":[]},"b7":{"i":["j"],"f":["j"],"I":["j"],"h":["j"],"q":[],"d":["j"],"F":["j"]},"b8":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"]},"bO":{"i":["j"],"f":["j"],"I":["j"],"h":["j"],"q":[],"d":["j"],"F":["j"],"l":[],"i.E":"j"},"bP":{"i":["j"],"f":["j"],"I":["j"],"h":["j"],"q":[],"d":["j"],"F":["j"],"l":[],"i.E":"j"},"bQ":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"b5":{"dV":[],"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"b6":{"dW":[],"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"bR":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"bS":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"ba":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"bT":{"i":["b"],"f":["b"],"I":["b"],"h":["b"],"q":[],"d":["b"],"F":["b"],"l":[],"i.E":"b"},"c9":{"n":[]},"br":{"a2":[],"n":[]},"Q":{"n":[]},"y":{"a7":["1"]},"C":{"X":["1","2"]},"cc":{"C":["o","@"],"X":["o","@"],"C.K":"o","C.V":"@"},"cd":{"an":["o"],"h":["o"],"d":["o"],"d.E":"o","an.E":"o"},"b3":{"n":[]},"bM":{"n":[]},"j":{"H":[],"R":["H"]},"ak":{"R":["ak"]},"b":{"H":[],"R":["H"]},"f":{"h":["1"],"d":["1"]},"H":{"R":["H"]},"be":{"aG":[]},"o":{"R":["o"],"cP":[]},"c8":{"cD":[]},"bz":{"n":[]},"a2":{"n":[]},"W":{"n":[]},"aJ":{"n":[]},"bH":{"n":[]},"bh":{"n":[]},"c2":{"n":[]},"bY":{"n":[]},"bE":{"n":[]},"bU":{"n":[]},"bg":{"n":[]},"cj":{"ab":[]},"aK":{"hn":[]},"cb":{"e3":[]},"cf":{"e3":[]},"G":{"cD":[]},"bc":{"cD":[]},"ac":{"cD":[]},"dW":{"f":["b"],"h":["b"],"d":["b"]},"hs":{"f":["b"],"h":["b"],"d":["b"]},"hr":{"f":["b"],"h":["b"],"d":["b"]},"h5":{"f":["b"],"h":["b"],"d":["b"]},"hp":{"f":["b"],"h":["b"],"d":["b"]},"dV":{"f":["b"],"h":["b"],"d":["b"]},"hq":{"f":["b"],"h":["b"],"d":["b"]},"h3":{"f":["j"],"h":["j"],"d":["j"]},"h4":{"f":["j"],"h":["j"],"d":["j"]}}'))
A.hO(v.typeUniverse,JSON.parse('{"bv":2,"aI":1,"bD":2,"bF":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",g:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.at
return{n:s("Q"),D:s("L"),U:s("R<@>"),d:s("ak"),W:s("h<@>"),Y:s("E"),Q:s("n"),Z:s("al"),a:s("d<@>"),r:s("p<L>"),V:s("p<aB>"),B:s("p<f<f<b>>>"),S:s("p<f<b>>"),s:s("p<o>"),u:s("p<u>"),b:s("p<@>"),t:s("p<b>"),T:s("aX"),m:s("q"),g:s("a9"),E:s("I<@>"),G:s("f<L>"),c:s("f<aB>"),f:s("f<f<b>>"),j:s("f<@>"),L:s("f<b>"),e:s("X<o,@>"),h:s("X<@,@>"),P:s("x"),K:s("k"),k:s("j9"),q:s("be"),l:s("ab"),N:s("o"),x:s("ac"),R:s("l"),b7:s("a2"),cr:s("ad"),_:s("y<@>"),y:s("u"),bG:s("u(k)"),i:s("j"),z:s("@"),O:s("@()"),v:s("@(k)"),C:s("@(k,ab)"),p:s("b"),J:s("aU?"),bc:s("a7<x>?"),aQ:s("q?"),aL:s("f<@>?"),X:s("k?"),w:s("z?"),aD:s("o?"),F:s("ao<@,@>?"),cG:s("u?"),I:s("j?"),a3:s("b?"),ae:s("H?"),o:s("H"),H:s("~"),M:s("~()"),cQ:s("~(o,@)"),A:s("~(b,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.a6=J.bI.prototype
B.b=J.p.prototype
B.a=J.aD.prototype
B.t=J.aE.prototype
B.d=J.a8.prototype
B.a7=J.a9.prototype
B.a8=J.b0.prototype
B.h=A.b5.prototype
B.ax=A.b6.prototype
B.O=J.bV.prototype
B.D=J.ad.prototype
B.x=new A.ak()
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

B.r=new A.cH()
B.V=new A.bU()
B.G=new A.cU()
B.l=new A.cZ()
B.W=new A.cb()
B.X=new A.cj()
B.a9=new A.cI(null)
B.aa=new A.cJ(null)
B.n=s([-1,1],t.t)
B.u=s([1,1],t.t)
B.af=s([B.n,B.u],t.S)
B.aB=new A.ac(0.5,0,"short")
B.az=new A.ac(1,1,"normal")
B.aA=new A.ac(2.5,2,"long")
B.ag=s([B.aB,B.az,B.aA],A.at("p<ac>"))
B.y=s([0,1],t.t)
B.z=s([0,-1],t.t)
B.A=s([1,0],t.t)
B.B=s([-1,0],t.t)
B.v=s([1,-1],t.t)
B.w=s([-1,-1],t.t)
B.ah=s([B.y,B.z,B.A,B.B,B.u,B.n,B.v,B.w],t.S)
B.Z=new A.E(1,1,200,300,0.45,!1)
B.a3=new A.E(2,1,300,120,0.15,!1)
B.a_=new A.E(3,2,500,60,0.05,!0)
B.Y=new A.E(4,3,1000,25,0,!0)
B.a4=new A.E(5,5,1800,8,0,!0)
B.a0=new A.E(6,6,3000,0,0,!0)
B.a2=new A.E(7,8,4000,0,0,!0)
B.a1=new A.E(8,64,6000,0,0,!0)
B.a5=new A.E(9,64,12e3,0,0,!0)
B.ai=s([B.Z,B.a3,B.a_,B.Y,B.a4,B.a0,B.a2,B.a1,B.a5],A.at("p<E>"))
B.aj=s([-50,-40,-30,-20,-20,-30,-40,-50,-30,-20,-10,0,0,-10,-20,-30,-30,-10,20,30,30,20,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,20,30,30,20,-10,-30,-30,-30,0,0,0,0,-30,-30,-50,-30,-30,-30,-30,-30,-30,-50],t.t)
B.m=s([B.A,B.B,B.y,B.z,B.u,B.v,B.n,B.w],t.S)
B.H=s([-50,-40,-30,-30,-30,-30,-40,-50,-40,-20,0,0,0,0,-20,-40,-30,0,10,15,15,10,0,-30,-30,5,15,20,20,15,5,-30,-30,0,15,20,20,15,0,-30,-30,5,10,15,15,10,5,-30,-40,-20,0,5,5,0,-20,-40,-50,-40,-30,-30,-30,-30,-40,-50],t.t)
B.ak=s([B.w,B.v],t.S)
B.I=s([-20,-10,-10,-5,-5,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,5,5,5,0,-10,-5,0,5,5,5,5,0,-5,0,0,5,5,5,5,0,-5,-10,5,5,5,5,5,0,-10,-10,0,5,0,0,0,0,-10,-20,-10,-10,-5,-5,-10,-10,-20],t.t)
B.J=s([0,0,0,0,0,0,0,0,50,50,50,50,50,50,50,50,10,10,20,30,30,20,10,10,5,5,10,25,25,10,5,5,0,0,0,20,20,0,0,0,5,-5,-10,0,0,-10,-5,5,5,10,10,-20,-20,10,10,5,0,0,0,0,0,0,0,0],t.t)
B.K=s([0,0,0,0,0,0,0,0,5,10,10,10,10,10,10,5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,0,0,0,5,5,0,0,0],t.t)
B.o=new A.G(1,"queen")
B.i=new A.G(2,"rook")
B.p=new A.G(3,"bishop")
B.q=new A.G(4,"knight")
B.al=s([B.o,B.i,B.p,B.q],A.at("p<G>"))
B.am=s([0,0,0,0,0,0,0,0,80,80,80,80,80,80,80,80,50,50,50,50,50,50,50,50,30,30,30,30,30,30,30,30,15,15,15,15,15,15,15,15,5,5,5,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],t.t)
B.aO=s([],t.V)
B.an=s([B.A,B.B,B.y,B.z],t.S)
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
B.C=s([B.ab,B.ad,B.ae,B.ac,B.aq,B.as,B.ar,B.ap],t.S)
B.N=s([-20,-10,-10,-10,-10,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,10,10,5,0,-10,-10,5,5,10,10,5,5,-10,-10,0,10,10,10,10,0,-10,-10,10,10,10,10,10,10,-10,-10,5,0,0,0,0,5,-10,-20,-10,-10,-10,-10,-10,-10,-20],t.t)
B.ay={k:0,q:1,r:2,b:3,n:4,p:5}
B.j=new A.G(0,"king")
B.k=new A.G(5,"pawn")
B.av=new A.aT(B.ay,[B.j,B.o,B.i,B.p,B.q,B.k],A.at("aT<o,G>"))
B.aw=new A.aW([B.j,"k",B.o,"q",B.i,"r",B.p,"b",B.q,"n",B.k,"p"],A.at("aW<G,o>"))
B.c=new A.bc(0,"white")
B.f=new A.bc(1,"black")
B.aC=A.V("j1")
B.aD=A.V("j2")
B.aE=A.V("h3")
B.aF=A.V("h4")
B.aG=A.V("h5")
B.aH=A.V("dV")
B.aI=A.V("dW")
B.aJ=A.V("k")
B.aK=A.V("hp")
B.aL=A.V("hq")
B.aM=A.V("hr")
B.aN=A.V("hs")})();(function staticFields(){$.dh=null
$.K=A.m([],A.at("p<k>"))
$.eE=null
$.cR=0
$.e2=A.il()
$.es=null
$.er=null
$.fo=null
$.fi=null
$.fq=null
$.dB=null
$.dJ=null
$.ef=null
$.aM=null
$.bx=null
$.by=null
$.ea=!1
$.t=B.l})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"j7","fu",()=>A.dD("_$dart_dartClosure"))
s($,"j6","ek",()=>A.dD("_$dart_dartClosure_dartJSInterop"))
s($,"jo","fF",()=>A.m([new J.bJ()],A.at("p<bf>")))
s($,"jc","fv",()=>A.a3(A.cX({
toString:function(){return"$receiver$"}})))
s($,"jd","fw",()=>A.a3(A.cX({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"je","fx",()=>A.a3(A.cX(null)))
s($,"jf","fy",()=>A.a3(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"ji","fB",()=>A.a3(A.cX(void 0)))
s($,"jj","fC",()=>A.a3(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"jh","fA",()=>A.a3(A.eN(null)))
s($,"jg","fz",()=>A.a3(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"jl","fE",()=>A.a3(A.eN(void 0)))
s($,"jk","fD",()=>A.a3(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"jm","em",()=>A.ht())
s($,"jn","en",()=>A.ej(B.aJ))
s($,"ja","el",()=>{A.hh()
return $.cR})
s($,"j3","aQ",()=>A.e1(16))
s($,"j5","dP",()=>A.e1(16))
s($,"j4","dO",()=>A.e1(16))
s($,"jp","D",()=>A.hH())})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.aH,SharedArrayBuffer:A.aH,ArrayBufferView:A.b9,DataView:A.bN,Float32Array:A.bO,Float64Array:A.bP,Int16Array:A.bQ,Int32Array:A.b5,Int8Array:A.b6,Uint16Array:A.bR,Uint32Array:A.bS,Uint8ClampedArray:A.ba,CanvasPixelArray:A.ba,Uint8Array:A.bT})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.aI.$nativeSuperclassTag="ArrayBufferView"
A.bm.$nativeSuperclassTag="ArrayBufferView"
A.bn.$nativeSuperclassTag="ArrayBufferView"
A.b7.$nativeSuperclassTag="ArrayBufferView"
A.bo.$nativeSuperclassTag="ArrayBufferView"
A.bp.$nativeSuperclassTag="ArrayBufferView"
A.b8.$nativeSuperclassTag="ArrayBufferView"})()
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
var s=A.iW
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()
//# sourceMappingURL=engine_worker.js.map
