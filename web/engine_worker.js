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
if(a[b]!==s){A.jm(b)}a[b]=r}var q=a[b]
a[c]=function(){return q}
return q}}function makeConstList(a,b){if(b!=null)A.i(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var s=0;s<a.length;++s){convertToFastObject(a[s])}}var y=0
function instanceTearOffGetter(a,b){var s=null
return a?function(c){if(s===null)s=A.eE(b)
return new s(c,this)}:function(){if(s===null)s=A.eE(b)
return new s(this,null)}}function staticTearOffGetter(a){var s=null
return function(){if(s===null)s=A.eE(a).prototype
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
eJ(a,b,c,d){return{i:a,p:b,e:c,x:d}},
eF(a){var s,r,q,p,o,n="_$dart_js",m=a[v.dispatchPropertyName]
if(m==null)if($.eG==null){A.jc()
m=a[v.dispatchPropertyName]}if(m!=null){s=m.p
if(!1===s)return m.i
if(!0===s)return a
r=Object.getPrototypeOf(a)
if(s===r)return m.i
if(m.e===r)throw A.e(A.fg("Return interceptor for "+A.p(s(a,m))))}q=a.constructor
if(q==null)p=null
else{o=$.dA
if(o==null)o=$.dA=A.dV(n)
p=q[o]}if(p!=null)return p
p=A.jh(a)
if(p!=null)return p
if(typeof a=="function")return B.a8
s=Object.getPrototypeOf(a)
if(s==null)return B.Q
if(s===Object.prototype)return B.Q
if(typeof q=="function"){o=$.dA
if(o==null)o=$.dA=A.dV(n)
Object.defineProperty(q,o,{value:B.D,enumerable:false,writable:true,configurable:true})
return B.D}return B.D},
hv(a,b){var s=t.U
return J.h5(s.a(a),s.a(b))},
f1(a){if(a<256)switch(a){case 9:case 10:case 11:case 12:case 13:case 32:case 133:case 160:return!0
default:return!1}switch(a){case 5760:case 8192:case 8193:case 8194:case 8195:case 8196:case 8197:case 8198:case 8199:case 8200:case 8201:case 8202:case 8232:case 8233:case 8239:case 8287:case 12288:case 65279:return!0
default:return!1}},
hw(a,b){var s,r
for(s=a.length;b<s;){r=a.charCodeAt(b)
if(r!==32&&r!==13&&!J.f1(r))break;++b}return b},
hx(a,b){var s,r,q
for(s=a.length;b>0;b=r){r=b-1
if(!(r<s))return A.a(a,r)
q=a.charCodeAt(r)
if(q!==32&&q!==13&&!J.f1(q))break}return b},
aA(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aJ.prototype
return J.b3.prototype}if(typeof a=="string")return J.ad.prototype
if(a==null)return J.b2.prototype
if(typeof a=="boolean")return J.bY.prototype
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ae.prototype
if(typeof a=="symbol")return J.b7.prototype
if(typeof a=="bigint")return J.b5.prototype
return a}if(a instanceof A.l)return a
return J.eF(a)},
dU(a){if(typeof a=="string")return J.ad.prototype
if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ae.prototype
if(typeof a=="symbol")return J.b7.prototype
if(typeof a=="bigint")return J.b5.prototype
return a}if(a instanceof A.l)return a
return J.eF(a)},
aB(a){if(a==null)return a
if(Array.isArray(a))return J.r.prototype
if(typeof a!="object"){if(typeof a=="function")return J.ae.prototype
if(typeof a=="symbol")return J.b7.prototype
if(typeof a=="bigint")return J.b5.prototype
return a}if(a instanceof A.l)return a
return J.eF(a)},
fL(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.aJ.prototype
return J.b3.prototype}if(a==null)return a
if(!(a instanceof A.l))return J.aj.prototype
return a},
j6(a){if(typeof a=="number")return J.aK.prototype
if(typeof a=="string")return J.ad.prototype
if(a==null)return a
if(!(a instanceof A.l))return J.aj.prototype
return a},
j7(a){if(typeof a=="string")return J.ad.prototype
if(a==null)return a
if(!(a instanceof A.l))return J.aj.prototype
return a},
Y(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.aA(a).E(a,b)},
bK(a){if(typeof a=="number")return-a
return J.fL(a).bo(a)},
D(a,b){if(typeof b==="number")if(Array.isArray(a)||typeof a=="string"||A.jf(a,a[v.dispatchPropertyName]))if(b>>>0===b&&b<a.length)return a[b]
return J.dU(a).p(a,b)},
eO(a,b,c){return J.aB(a).j(a,b,c)},
eP(a){if(typeof a==="number")return Math.abs(a)
return J.fL(a).bY(a)},
eQ(a,b){return J.aB(a).m(a,b)},
h3(a,b){return J.j7(a).b9(a,b)},
h4(a,b){return J.aB(a).a6(a,b)},
h5(a,b){return J.j6(a).U(a,b)},
h6(a,b){return J.aB(a).K(a,b)},
eR(a){return J.aB(a).gV(a)},
a1(a){return J.aA(a).gA(a)},
h7(a){return J.dU(a).gC(a)},
h8(a){return J.aB(a).gS(a)},
bL(a){return J.aB(a).gu(a)},
bM(a){return J.dU(a).gk(a)},
h9(a){return J.aA(a).gB(a)},
aF(a){return J.aA(a).i(a)},
bW:function bW(){},
bY:function bY(){},
b2:function b2(){},
b6:function b6(){},
af:function af(){},
c8:function c8(){},
aj:function aj(){},
ae:function ae(){},
b5:function b5(){},
b7:function b7(){},
r:function r(a){this.$ti=a},
bX:function bX(){},
d_:function d_(a){this.$ti=a},
a2:function a2(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aK:function aK(){},
aJ:function aJ(){},
b3:function b3(){},
ad:function ad(){}},A={ef:function ef(){},
he(a,b,c){if(t.W.b(a))return new A.bt(a,b.h("@<0>").v(c).h("bt<1,2>"))
return new A.an(a,b.h("@<0>").v(c).h("an<1,2>"))},
hz(a){return new A.aL("Field '"+a+"' has not been initialized.")},
hy(a){return new A.aL("Field '"+a+"' has already been initialized.")},
cf(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
fd(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
eD(a,b,c){return a},
eI(a){var s,r
for(s=$.P.length,r=0;r<s;++r)if(a===$.P[r])return!0
return!1},
f0(){return new A.cb("No element")},
ak:function ak(){},
aY:function aY(a,b){this.a=a
this.$ti=b},
an:function an(a,b){this.a=a
this.$ti=b},
bt:function bt(a,b){this.a=a
this.$ti=b},
bs:function bs(){},
a3:function a3(a,b){this.a=a
this.$ti=b},
aL:function aL(a){this.a=a},
dc:function dc(){},
h:function h(){},
as:function as(){},
a6:function a6(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
a9:function a9(a,b,c){this.a=a
this.b=b
this.$ti=c},
br:function br(a,b,c){this.a=a
this.b=b
this.$ti=c},
I:function I(){},
bF:function bF(){},
fR(a){var s=A.fQ(a)
if(s!=null)return s
return"minified:"+a},
jf(a,b){var s
if(b!=null){s=b.x
if(s!=null)return s}return t.E.b(a)},
p(a){var s
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
s=J.aF(a)
return s},
bm(a){var s,r=$.f5
if(r==null)r=$.f5=Symbol("identityHashCode")
s=a[r]
if(s==null){s=Math.random()*0x3fffffff|0
a[r]=s}return s},
f6(a,b){var s,r=/^\s*[+-]?((0x[a-f0-9]+)|(\d+)|([a-z0-9]+))\s*$/i.exec(a)
if(r==null)return null
if(3>=r.length)return A.a(r,3)
s=r[3]
if(s!=null)return parseInt(a,10)
if(r[2]!=null)return parseInt(a,16)
return null},
c9(a){var s,r,q,p
if(a instanceof A.l)return A.O(A.aD(a),null)
s=J.aA(a)
if(s===B.a7||s===B.a9||t.cr.b(a)){r=B.E(a)
if(r!=="Object"&&r!=="")return r
q=a.constructor
if(typeof q=="function"){p=q.name
if(typeof p=="string"&&p!=="Object"&&p!=="")return p}}return A.O(A.aD(a),null)},
hF(a){var s,r,q
if(typeof a=="number"||A.ez(a))return J.aF(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.ab)return a.i(0)
s=$.h2()
for(r=0;r<1;++r){q=s[r].cp(a)
if(q!=null)return q}return"Instance of '"+A.c9(a)+"'"},
hC(){return Date.now()},
hE(){var s,r
if($.d9!==0)return
$.d9=1000
if(typeof window=="undefined")return
s=window
if(s==null)return
if(!!s.dartUseDateNowForTicks)return
r=s.performance
if(r==null)return
if(typeof r.now!="function")return
$.d9=1e6
$.el=new A.d8(r)},
C(a){var s
if(a<=65535)return String.fromCharCode(a)
if(a<=1114111){s=a-65536
return String.fromCharCode((B.a.l(s,10)|55296)>>>0,s&1023|56320)}throw A.e(A.da(a,0,1114111,null,null))},
hD(a){var s=a.$thrownJsError
if(s==null)return null
return A.aC(s)},
bJ(a){throw A.e(A.fG(a))},
a(a,b){if(a==null)J.bM(a)
throw A.e(A.dS(a,b))},
dS(a,b){var s,r="index"
if(!A.fz(b))return new A.Z(!0,b,r,null)
s=J.bM(a)
if(b<0||b>=s)return A.eb(b,s,a,r)
return new A.aP(null,null,!0,b,r,"Value not in range")},
fG(a){return new A.Z(!0,a,null,null)},
e(a){return A.x(a,new Error())},
x(a,b){var s
if(a==null)a=new A.a7()
b.dartException=a
s=A.jn
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:s})
b.name=""}else b.toString=s
return b},
jn(){return J.aF(this.dartException)},
e4(a,b){throw A.x(a,b==null?new Error():b)},
c(a,b,c){var s
if(b==null)b=0
if(c==null)c=0
s=Error()
A.e4(A.ip(a,b,c),s)},
ip(a,b,c){var s,r,q,p,o,n,m,l,k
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
return new A.bq("'"+s+"': Cannot "+o+" "+l+k+n)},
a0(a){throw A.e(A.a4(a))},
a8(a){var s,r,q,p,o,n
a=A.jk(a.replace(String({}),"$receiver$"))
s=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(s==null)s=A.i([],t.s)
r=s.indexOf("\\$arguments\\$")
q=s.indexOf("\\$argumentsExpr\\$")
p=s.indexOf("\\$expr\\$")
o=s.indexOf("\\$method\\$")
n=s.indexOf("\\$receiver\\$")
return new A.dd(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),r,q,p,o,n)},
de(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(s){return s.message}}(a)},
ff(a){return function($expr$){try{$expr$.$method$}catch(s){return s.message}}(a)},
eg(a,b){var s=b==null,r=s?null:b.method
return new A.bZ(a,r,s?null:b.receiver)},
X(a){var s
if(a==null)return new A.d6(a)
if(a instanceof A.b0){s=a.a
return A.am(a,s==null?A.bG(s):s)}if(typeof a!=="object")return a
if("dartException" in a)return A.am(a,a.dartException)
return A.iZ(a)},
am(a,b){if(t.R.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
iZ(a){var s,r,q,p,o,n,m,l,k,j,i,h,g
if(!("message" in a))return a
s=a.message
if("number" in a&&typeof a.number=="number"){r=a.number
q=r&65535
if((B.a.l(r,16)&8191)===10)switch(q){case 438:return A.am(a,A.eg(A.p(s)+" (Error "+q+")",null))
case 445:case 5007:A.p(s)
return A.am(a,new A.bk())}}if(a instanceof TypeError){p=$.fT()
o=$.fU()
n=$.fV()
m=$.fW()
l=$.fZ()
k=$.h_()
j=$.fY()
$.fX()
i=$.h1()
h=$.h0()
g=p.D(s)
if(g!=null)return A.am(a,A.eg(A.V(s),g))
else{g=o.D(s)
if(g!=null){g.method="call"
return A.am(a,A.eg(A.V(s),g))}else if(n.D(s)!=null||m.D(s)!=null||l.D(s)!=null||k.D(s)!=null||j.D(s)!=null||m.D(s)!=null||i.D(s)!=null||h.D(s)!=null){A.V(s)
return A.am(a,new A.bk())}}return A.am(a,new A.ci(typeof s=="string"?s:""))}if(a instanceof RangeError){if(typeof s=="string"&&s.indexOf("call stack")!==-1)return new A.bp()
s=function(b){try{return String(b)}catch(f){}return null}(a)
return A.am(a,new A.Z(!1,null,null,typeof s=="string"?s.replace(/^RangeError:\s*/,""):s))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof s=="string"&&s==="too much recursion")return new A.bp()
return a},
aC(a){var s
if(a instanceof A.b0)return a.b
if(a==null)return new A.bA(a)
s=a.$cachedTrace
if(s!=null)return s
s=new A.bA(a)
if(typeof a==="object")a.$cachedTrace=s
return s},
eK(a){if(a==null)return J.a1(a)
if(typeof a=="object")return A.bm(a)
return J.a1(a)},
j2(a){if(typeof a=="number")return B.p.gA(a)
if(a instanceof A.cB)return A.bm(a)
return A.eK(a)},
fK(a,b){var s,r,q,p=a.length
for(s=0;s<p;s=q){r=s+1
q=r+1
b.j(0,a[s],a[r])}return b},
iy(a,b,c,d,e,f){t.Z.a(a)
switch(A.A(b)){case 0:return a.$0()
case 1:return a.$1(c)
case 2:return a.$2(c,d)
case 3:return a.$3(c,d,e)
case 4:return a.$4(c,d,e,f)}throw A.e(new A.dn("Unsupported number of arguments for wrapped closure"))},
cC(a,b){var s=a.$identity
if(!!s)return s
s=A.j3(a,b)
a.$identity=s
return s},
j3(a,b){var s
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
return function(c,d,e){return function(f,g,h,i){return e(c,d,f,g,h,i)}}(a,b,A.iy)},
hm(a2){var s,r,q,p,o,n,m,l,k,j,i=a2.co,h=a2.iS,g=a2.iI,f=a2.nDA,e=a2.aI,d=a2.fs,c=a2.cs,b=d[0],a=c[0],a0=i[b],a1=a2.fT
a1.toString
s=h?Object.create(new A.cc().constructor.prototype):Object.create(new A.aG(null,null).constructor.prototype)
s.$initialize=s.constructor
r=h?function static_tear_off(){this.$initialize()}:function tear_off(a3,a4){this.$initialize(a3,a4)}
s.constructor=r
r.prototype=s
s.$_name=b
s.$_target=a0
q=!h
if(q)p=A.eZ(b,a0,g,f)
else{s.$static_name=b
p=a0}s.$S=A.hi(a1,h,g)
s[a]=p
for(o=p,n=1;n<d.length;++n){m=d[n]
if(typeof m=="string"){l=i[m]
k=m
m=l}else k=""
j=c[n]
if(j!=null){if(q)m=A.eZ(k,m,g,f)
s[j]=m}if(n===e)o=m}s.$C=o
s.$R=a2.rC
s.$D=a2.dV
return r},
hi(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.e("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.hc)}throw A.e("Error in functionType of tearoff")},
hj(a,b,c,d){var s=A.eW
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,s)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,s)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,s)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,s)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,s)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,s)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,s)}},
eZ(a,b,c,d){if(c)return A.hl(a,b,d)
return A.hj(b.length,d,a,b)},
hk(a,b,c,d){var s=A.eW,r=A.hd
switch(b?-1:a){case 0:throw A.e(new A.ca("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,r,s)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,r,s)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,r,s)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,r,s)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,r,s)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,r,s)
default:return function(e,f,g){return function(){var q=[g(this)]
Array.prototype.push.apply(q,arguments)
return e.apply(f(this),q)}}(d,r,s)}},
hl(a,b,c){var s,r
if($.eU==null)$.eU=A.eT("interceptor")
if($.eV==null)$.eV=A.eT("receiver")
s=b.length
r=A.hk(s,c,a,b)
return r},
eE(a){return A.hm(a)},
hc(a,b){return A.dK(v.typeUniverse,A.aD(a.a),b)},
eW(a){return a.a},
hd(a){return a.b},
eT(a){var s,r,q,p=new A.aG("receiver","interceptor"),o=Object.getOwnPropertyNames(p)
o.$flags=1
s=o
for(o=s.length,r=0;r<o;++r){q=s[r]
if(p[q]===a)return q}throw A.e(A.cF("Field name "+a+" not found.",null))},
dV(a){return v.getIsolateTag(a)},
jh(a){var s,r,q,p,o,n=A.V($.fM.$1(a)),m=$.dT[n]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.e0[n]
if(s!=null)return s
r=v.interceptorsByTag[n]
if(r==null){q=A.fv($.fE.$2(a,n))
if(q!=null){m=$.dT[q]
if(m!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}s=$.e0[q]
if(s!=null)return s
r=v.interceptorsByTag[q]
n=q}}if(r==null)return null
s=r.prototype
p=n[0]
if(p==="!"){m=A.e3(s)
$.dT[n]=m
Object.defineProperty(a,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
return m.i}if(p==="~"){$.e0[n]=s
return s}if(p==="-"){o=A.e3(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}if(p==="+")return A.fN(a,s)
if(p==="*")throw A.e(A.fg(n))
if(v.leafTags[n]===true){o=A.e3(s)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:o,enumerable:false,writable:true,configurable:true})
return o.i}else return A.fN(a,s)},
fN(a,b){var s=Object.getPrototypeOf(a)
Object.defineProperty(s,v.dispatchPropertyName,{value:J.eJ(b,s,null,null),enumerable:false,writable:true,configurable:true})
return b},
e3(a){return J.eJ(a,!1,null,!!a.$iM)},
jj(a,b,c){var s=b.prototype
if(v.leafTags[a]===true)return A.e3(s)
else return J.eJ(s,c,null,null)},
jc(){if(!0===$.eG)return
$.eG=!0
A.jd()},
jd(){var s,r,q,p,o,n,m,l
$.dT=Object.create(null)
$.e0=Object.create(null)
A.jb()
s=v.interceptorsByTag
r=Object.getOwnPropertyNames(s)
if(typeof window!="undefined"){window
q=function(){}
for(p=0;p<r.length;++p){o=r[p]
n=$.fO.$1(o)
if(n!=null){m=A.jj(o,s[o],n)
if(m!=null){Object.defineProperty(n,v.dispatchPropertyName,{value:m,enumerable:false,writable:true,configurable:true})
q.prototype=n}}}}for(p=0;p<r.length;++p){o=r[p]
if(/^[A-Za-z_]/.test(o)){l=s[o]
s["!"+o]=l
s["~"+o]=l
s["-"+o]=l
s["+"+o]=l
s["*"+o]=l}}},
jb(){var s,r,q,p,o,n,m=B.R()
m=A.aU(B.S,A.aU(B.T,A.aU(B.F,A.aU(B.F,A.aU(B.U,A.aU(B.V,A.aU(B.W(B.E),m)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){s=dartNativeDispatchHooksTransformer
if(typeof s=="function")s=[s]
if(Array.isArray(s))for(r=0;r<s.length;++r){q=s[r]
if(typeof q=="function")m=q(m)||m}}p=m.getTag
o=m.getUnknownTag
n=m.prototypeForTag
$.fM=new A.dY(p)
$.fE=new A.dZ(o)
$.fO=new A.e_(n)},
aU(a,b){return a(b)||b},
j5(a,b){var s=b.length,r=v.rttc[""+s+";"+a]
if(r==null)return null
if(s===0)return r
if(s===r.length)return r.apply(null,b)
return r(b)},
f2(a,b,c,d,e,f){var s=b?"m":"",r=c?"":"i",q=d?"u":"",p=e?"s":"",o=function(g,h){try{return new RegExp(g,h)}catch(n){return n}}(a,s+r+q+p+f)
if(o instanceof RegExp)return o
throw A.e(A.ea("Illegal RegExp pattern ("+String(o)+")",a))},
jl(a,b,c){var s=a.indexOf(b,c)
return s>=0},
jk(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
aH:function aH(){},
b_:function b_(a,b,c){this.a=a
this.b=b
this.$ti=c},
b1:function b1(a,b){this.a=a
this.$ti=b},
d8:function d8(a){this.a=a},
bo:function bo(){},
dd:function dd(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
bk:function bk(){},
bZ:function bZ(a,b,c){this.a=a
this.b=b
this.c=c},
ci:function ci(a){this.a=a},
d6:function d6(a){this.a=a},
b0:function b0(a,b){this.a=a
this.b=b},
bA:function bA(a){this.a=a
this.b=null},
ab:function ab(){},
bP:function bP(){},
bQ:function bQ(){},
cg:function cg(){},
cc:function cc(){},
aG:function aG(a,b){this.a=a
this.b=b},
ca:function ca(a){this.a=a},
a5:function a5(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
d3:function d3(a,b){this.a=a
this.b=b
this.c=null},
ar:function ar(a,b){this.a=a
this.$ti=b},
bb:function bb(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
aq:function aq(a,b){this.a=a
this.$ti=b},
ba:function ba(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
b8:function b8(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
dY:function dY(a){this.a=a},
dZ:function dZ(a){this.a=a},
e_:function e_(a){this.a=a},
b4:function b4(a,b){var _=this
_.a=a
_.b=b
_.e=_.c=null},
cu:function cu(a){this.b=a},
cj:function cj(a,b,c){this.a=a
this.b=b
this.c=c},
ck:function ck(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ce:function ce(a,b){this.a=a
this.c=b},
cx:function cx(a,b,c){this.a=a
this.b=b
this.c=c},
cy:function cy(a,b,c){var _=this
_.a=a
_.b=b
_.c=c
_.d=null},
ek(a){return new Int8Array(a)},
aa(a,b,c){if(a>>>0!==a||a>=c)throw A.e(A.dS(b,a))},
aN:function aN(){},
bi:function bi(){},
c0:function c0(){},
aO:function aO(){},
bg:function bg(){},
bh:function bh(){},
c1:function c1(){},
c2:function c2(){},
c3:function c3(){},
be:function be(){},
bf:function bf(){},
c4:function c4(){},
c5:function c5(){},
bj:function bj(){},
c6:function c6(){},
bv:function bv(){},
bw:function bw(){},
bx:function bx(){},
by:function by(){},
en(a,b){var s=b.c
return s==null?b.c=A.bD(a,"ac",[b.x]):s},
fa(a){var s=a.w
if(s===6||s===7)return A.fa(a.x)
return s===11||s===12},
hI(a){return a.as},
aV(a){return A.dJ(v.typeUniverse,a,!1)},
ay(a1,a2,a3,a4){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=a2.w
switch(a0){case 5:case 1:case 2:case 3:case 4:return a2
case 6:s=a2.x
r=A.ay(a1,s,a3,a4)
if(r===s)return a2
return A.fn(a1,r,!0)
case 7:s=a2.x
r=A.ay(a1,s,a3,a4)
if(r===s)return a2
return A.fm(a1,r,!0)
case 8:q=a2.y
p=A.aT(a1,q,a3,a4)
if(p===q)return a2
return A.bD(a1,a2.x,p)
case 9:o=a2.x
n=A.ay(a1,o,a3,a4)
m=a2.y
l=A.aT(a1,m,a3,a4)
if(n===o&&l===m)return a2
return A.eq(a1,n,l)
case 10:k=a2.x
j=a2.y
i=A.aT(a1,j,a3,a4)
if(i===j)return a2
return A.fo(a1,k,i)
case 11:h=a2.x
g=A.ay(a1,h,a3,a4)
f=a2.y
e=A.iW(a1,f,a3,a4)
if(g===h&&e===f)return a2
return A.fl(a1,g,e)
case 12:d=a2.y
a4+=d.length
c=A.aT(a1,d,a3,a4)
o=a2.x
n=A.ay(a1,o,a3,a4)
if(c===d&&n===o)return a2
return A.er(a1,n,c,!0)
case 13:b=a2.x
if(b<a4)return a2
a=a3[b-a4]
if(a==null)return a2
return a
default:throw A.e(A.bO("Attempted to substitute unexpected RTI kind "+a0))}},
aT(a,b,c,d){var s,r,q,p,o=b.length,n=A.dL(o)
for(s=!1,r=0;r<o;++r){q=b[r]
p=A.ay(a,q,c,d)
if(p!==q)s=!0
n[r]=p}return s?n:b},
iX(a,b,c,d){var s,r,q,p,o,n,m=b.length,l=A.dL(m)
for(s=!1,r=0;r<m;r+=3){q=b[r]
p=b[r+1]
o=b[r+2]
n=A.ay(a,o,c,d)
if(n!==o)s=!0
l.splice(r,3,q,p,n)}return s?l:b},
iW(a,b,c,d){var s,r=b.a,q=A.aT(a,r,c,d),p=b.b,o=A.aT(a,p,c,d),n=b.c,m=A.iX(a,n,c,d)
if(q===r&&o===p&&m===n)return b
s=new A.cp()
s.a=q
s.b=o
s.c=m
return s},
i(a,b){a[v.arrayRti]=b
return a},
fJ(a){var s=a.$S
if(s!=null){if(typeof s=="number")return A.j9(s)
return a.$S()}return null},
je(a,b){var s
if(A.fa(b))if(a instanceof A.ab){s=A.fJ(a)
if(s!=null)return s}return A.aD(a)},
aD(a){if(a instanceof A.l)return A.N(a)
if(Array.isArray(a))return A.K(a)
return A.ey(J.aA(a))},
K(a){var s=a[v.arrayRti],r=t.b
if(s==null)return r
if(s.constructor!==r.constructor)return r
return s},
N(a){var s=a.$ti
return s!=null?s:A.ey(a)},
ey(a){var s=a.constructor,r=s.$ccache
if(r!=null)return r
return A.iw(a,s)},
iw(a,b){var s=a instanceof A.ab?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,r=A.ie(v.typeUniverse,s.name)
b.$ccache=r
return r},
j9(a){var s,r=v.types,q=r[a]
if(typeof q=="string"){s=A.dJ(v.typeUniverse,q,!1)
r[a]=s
return s}return q},
j8(a){return A.az(A.N(a))},
iV(a){var s=a instanceof A.ab?A.fJ(a):null
if(s!=null)return s
if(t.bW.b(a))return J.h9(a).a
if(Array.isArray(a))return A.K(a)
return A.aD(a)},
az(a){var s=a.r
return s==null?a.r=new A.cB(a):s},
W(a){return A.az(A.dJ(v.typeUniverse,a,!1))},
iv(a){var s=this
s.b=A.iT(s)
return s.b(a)},
iT(a){var s,r,q,p,o
if(a===t.K)return A.iE
if(A.aE(a))return A.iI
s=a.w
if(s===6)return A.it
if(s===1)return A.fB
if(s===7)return A.iz
r=A.iS(a)
if(r!=null)return r
if(s===8){q=a.x
if(a.y.every(A.aE)){a.f="$i"+q
if(q==="f")return A.iC
if(a===t.m)return A.iB
return A.iH}}else if(s===10){p=A.j5(a.x,a.y)
o=p==null?A.fB:p
return o==null?A.bG(o):o}return A.ir},
iS(a){if(a.w===8){if(a===t.S)return A.fz
if(a===t.i||a===t.o)return A.iD
if(a===t.N)return A.iG
if(a===t.y)return A.ez}return null},
iu(a){var s=this,r=A.iq
if(A.aE(s))r=A.ik
else if(s===t.K)r=A.bG
else if(A.aW(s)){r=A.is
if(s===t.a3)r=A.ft
else if(s===t.aD)r=A.fv
else if(s===t.cG)r=A.ih
else if(s===t.ae)r=A.fu
else if(s===t.dd)r=A.ii
else if(s===t.aQ)r=A.ij}else if(s===t.S)r=A.A
else if(s===t.N)r=A.V
else if(s===t.y)r=A.es
else if(s===t.o)r=A.et
else if(s===t.i)r=A.fs
else if(s===t.m)r=A.dM
s.a=r
return s.a(a)},
ir(a){var s=this
if(a==null)return A.aW(s)
return A.jg(v.typeUniverse,A.je(a,s),s)},
it(a){if(a==null)return!0
return this.x.b(a)},
iH(a){var s,r=this
if(a==null)return A.aW(r)
s=r.f
if(a instanceof A.l)return!!a[s]
return!!J.aA(a)[s]},
iC(a){var s,r=this
if(a==null)return A.aW(r)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
s=r.f
if(a instanceof A.l)return!!a[s]
return!!J.aA(a)[s]},
iB(a){var s=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.l)return!!a[s.f]
return!0}if(typeof a=="function")return!0
return!1},
fA(a){if(typeof a=="object"){if(a instanceof A.l)return t.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
iq(a){var s=this
if(a==null){if(A.aW(s))return a}else if(s.b(a))return a
throw A.x(A.fw(a,s),new Error())},
is(a){var s=this
if(a==null||s.b(a))return a
throw A.x(A.fw(a,s),new Error())},
fw(a,b){return new A.bB("TypeError: "+A.fh(a,A.O(b,null)))},
fh(a,b){return A.bU(a)+": type '"+A.O(A.iV(a),null)+"' is not a subtype of type '"+b+"'"},
R(a,b){return new A.bB("TypeError: "+A.fh(a,b))},
iz(a){var s=this
return s.x.b(a)||A.en(v.typeUniverse,s).b(a)},
iE(a){return a!=null},
bG(a){if(a!=null)return a
throw A.x(A.R(a,"Object"),new Error())},
iI(a){return!0},
ik(a){return a},
fB(a){return!1},
ez(a){return!0===a||!1===a},
es(a){if(!0===a)return!0
if(!1===a)return!1
throw A.x(A.R(a,"bool"),new Error())},
ih(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.x(A.R(a,"bool?"),new Error())},
fs(a){if(typeof a=="number")return a
throw A.x(A.R(a,"double"),new Error())},
ii(a){if(typeof a=="number")return a
if(a==null)return a
throw A.x(A.R(a,"double?"),new Error())},
fz(a){return typeof a=="number"&&Math.floor(a)===a},
A(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.x(A.R(a,"int"),new Error())},
ft(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.x(A.R(a,"int?"),new Error())},
iD(a){return typeof a=="number"},
et(a){if(typeof a=="number")return a
throw A.x(A.R(a,"num"),new Error())},
fu(a){if(typeof a=="number")return a
if(a==null)return a
throw A.x(A.R(a,"num?"),new Error())},
iG(a){return typeof a=="string"},
V(a){if(typeof a=="string")return a
throw A.x(A.R(a,"String"),new Error())},
fv(a){if(typeof a=="string")return a
if(a==null)return a
throw A.x(A.R(a,"String?"),new Error())},
dM(a){if(A.fA(a))return a
throw A.x(A.R(a,"JSObject"),new Error())},
ij(a){if(a==null)return a
if(A.fA(a))return a
throw A.x(A.R(a,"JSObject?"),new Error())},
fC(a,b){var s,r,q
for(s="",r="",q=0;q<a.length;++q,r=", ")s+=r+A.O(a[q],b)
return s},
iN(a,b){var s,r,q,p,o,n,m=a.x,l=a.y
if(""===m)return"("+A.fC(l,b)+")"
s=l.length
r=m.split(",")
q=r.length-s
for(p="(",o="",n=0;n<s;++n,o=", "){p+=o
if(q===0)p+="{"
p+=A.O(l[n],b)
if(q>=0)p+=" "+r[q];++q}return p+"})"},
fx(a3,a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1=", ",a2=null
if(a5!=null){s=a5.length
if(a4==null)a4=A.i([],t.s)
else a2=a4.length
r=a4.length
for(q=s;q>0;--q)B.b.m(a4,"T"+(r+q))
for(p=t.X,o="<",n="",q=0;q<s;++q,n=a1){m=a4.length
l=m-1-q
if(!(l>=0))return A.a(a4,l)
o=o+n+a4[l]
k=a5[q]
j=k.w
if(!(j===2||j===3||j===4||j===5||k===p))o+=" extends "+A.O(k,a4)}o+=">"}else o=""
p=a3.x
i=a3.y
h=i.a
g=h.length
f=i.b
e=f.length
d=i.c
c=d.length
b=A.O(p,a4)
for(a="",a0="",q=0;q<g;++q,a0=a1)a+=a0+A.O(h[q],a4)
if(e>0){a+=a0+"["
for(a0="",q=0;q<e;++q,a0=a1)a+=a0+A.O(f[q],a4)
a+="]"}if(c>0){a+=a0+"{"
for(a0="",q=0;q<c;q+=3,a0=a1){a+=a0
if(d[q+1])a+="required "
a+=A.O(d[q+2],a4)+" "+d[q]}a+="}"}if(a2!=null){a4.toString
a4.length=a2}return o+"("+a+") => "+b},
O(a,b){var s,r,q,p,o,n,m,l=a.w
if(l===5)return"erased"
if(l===2)return"dynamic"
if(l===3)return"void"
if(l===1)return"Never"
if(l===4)return"any"
if(l===6){s=a.x
r=A.O(s,b)
q=s.w
return(q===11||q===12?"("+r+")":r)+"?"}if(l===7)return"FutureOr<"+A.O(a.x,b)+">"
if(l===8){p=A.iY(a.x)
o=a.y
return o.length>0?p+("<"+A.fC(o,b)+">"):p}if(l===10)return A.iN(a,b)
if(l===11)return A.fx(a,b,null)
if(l===12)return A.fx(a.x,b,a.y)
if(l===13){n=a.x
m=b.length
n=m-1-n
if(!(n>=0&&n<m))return A.a(b,n)
return b[n]}return"?"},
iY(a){var s=A.fQ(a)
if(s!=null)return s
return"minified:"+a},
ig(a,b){var s=a.tR[b]
while(typeof s=="string")s=a.tR[s]
return s},
ie(a,b){var s,r,q,p,o,n=a.eT,m=n[b]
if(m==null)return A.dJ(a,b,!1)
else if(typeof m=="number"){s=m
r=A.bE(a,5,"#")
q=A.dL(s)
for(p=0;p<s;++p)q[p]=r
o=A.bD(a,b,q)
n[b]=o
return o}else return m},
ic(a,b){return A.fq(a.tR,b)},
ib(a,b){return A.fq(a.eT,b)},
dJ(a,b,c){var s,r=a.eC,q=r.get(b)
if(q!=null)return q
s=A.fp(a,null,b,!1)
r.set(b,s)
return s},
dK(a,b,c){var s,r,q=b.z
if(q==null)q=b.z=new Map()
s=q.get(c)
if(s!=null)return s
r=A.fp(a,b,c,!0)
q.set(c,r)
return r},
id(a,b,c){var s,r,q,p=b.Q
if(p==null)p=b.Q=new Map()
s=c.as
r=p.get(s)
if(r!=null)return r
q=A.eq(a,b,c.w===9?c.y:[c])
p.set(s,q)
return q},
fp(a,b,c,d){return A.i2(A.hX(a,b,c,d))},
al(a,b){b.a=A.iu
b.b=A.iv
return b},
bE(a,b,c){var s,r,q=a.eC.get(c)
if(q!=null)return q
s=new A.U(null,null)
s.w=b
s.as=c
r=A.al(a,s)
a.eC.set(c,r)
return r},
fn(a,b,c){var s,r=b.as+"?",q=a.eC.get(r)
if(q!=null)return q
s=A.i9(a,b,r,c)
a.eC.set(r,s)
return s},
i9(a,b,c,d){var s,r,q
if(d){s=b.w
r=!0
if(!A.aE(b))if(!(b===t.P||b===t.T))if(s!==6)r=s===7&&A.aW(b.x)
if(r)return b
else if(s===1)return t.P}q=new A.U(null,null)
q.w=6
q.x=b
q.as=c
return A.al(a,q)},
fm(a,b,c){var s,r=b.as+"/",q=a.eC.get(r)
if(q!=null)return q
s=A.i7(a,b,r,c)
a.eC.set(r,s)
return s},
i7(a,b,c,d){var s,r
if(d){s=b.w
if(A.aE(b)||b===t.K)return b
else if(s===1)return A.bD(a,"ac",[b])
else if(b===t.P||b===t.T)return t.bc}r=new A.U(null,null)
r.w=7
r.x=b
r.as=c
return A.al(a,r)},
ia(a,b){var s,r,q=""+b+"^",p=a.eC.get(q)
if(p!=null)return p
s=new A.U(null,null)
s.w=13
s.x=b
s.as=q
r=A.al(a,s)
a.eC.set(q,r)
return r},
bC(a){var s,r,q,p=a.length
for(s="",r="",q=0;q<p;++q,r=",")s+=r+a[q].as
return s},
i6(a){var s,r,q,p,o,n=a.length
for(s="",r="",q=0;q<n;q+=3,r=","){p=a[q]
o=a[q+1]?"!":":"
s+=r+p+o+a[q+2].as}return s},
bD(a,b,c){var s,r,q,p=b
if(c.length>0)p+="<"+A.bC(c)+">"
s=a.eC.get(p)
if(s!=null)return s
r=new A.U(null,null)
r.w=8
r.x=b
r.y=c
if(c.length>0)r.c=c[0]
r.as=p
q=A.al(a,r)
a.eC.set(p,q)
return q},
eq(a,b,c){var s,r,q,p,o,n
if(b.w===9){s=b.x
r=b.y.concat(c)}else{r=c
s=b}q=s.as+(";<"+A.bC(r)+">")
p=a.eC.get(q)
if(p!=null)return p
o=new A.U(null,null)
o.w=9
o.x=s
o.y=r
o.as=q
n=A.al(a,o)
a.eC.set(q,n)
return n},
fo(a,b,c){var s,r,q="+"+(b+"("+A.bC(c)+")"),p=a.eC.get(q)
if(p!=null)return p
s=new A.U(null,null)
s.w=10
s.x=b
s.y=c
s.as=q
r=A.al(a,s)
a.eC.set(q,r)
return r},
fl(a,b,c){var s,r,q,p,o,n=b.as,m=c.a,l=m.length,k=c.b,j=k.length,i=c.c,h=i.length,g="("+A.bC(m)
if(j>0){s=l>0?",":""
g+=s+"["+A.bC(k)+"]"}if(h>0){s=l>0?",":""
g+=s+"{"+A.i6(i)+"}"}r=n+(g+")")
q=a.eC.get(r)
if(q!=null)return q
p=new A.U(null,null)
p.w=11
p.x=b
p.y=c
p.as=r
o=A.al(a,p)
a.eC.set(r,o)
return o},
er(a,b,c,d){var s,r=b.as+("<"+A.bC(c)+">"),q=a.eC.get(r)
if(q!=null)return q
s=A.i8(a,b,c,r,d)
a.eC.set(r,s)
return s},
i8(a,b,c,d,e){var s,r,q,p,o,n,m,l
if(e){s=c.length
r=A.dL(s)
for(q=0,p=0;p<s;++p){o=c[p]
if(o.w===1){r[p]=o;++q}}if(q>0){n=A.ay(a,b,r,0)
m=A.aT(a,c,r,0)
return A.er(a,n,m,c!==m)}}l=new A.U(null,null)
l.w=12
l.x=b
l.y=c
l.as=d
return A.al(a,l)},
hX(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
i2(a){var s,r,q,p,o,n,m,l=a.r,k=a.s
for(s=l.length,r=0;r<s;){q=l.charCodeAt(r)
if(q>=48&&q<=57)r=A.hZ(r+1,q,l,k)
else if((((q|32)>>>0)-97&65535)<26||q===95||q===36||q===124)r=A.fj(a,r,l,k,!1)
else if(q===46)r=A.fj(a,r,l,k,!0)
else{++r
switch(q){case 44:break
case 58:k.push(!1)
break
case 33:k.push(!0)
break
case 59:k.push(A.ax(a.u,a.e,k.pop()))
break
case 94:k.push(A.ia(a.u,k.pop()))
break
case 35:k.push(A.bE(a.u,5,"#"))
break
case 64:k.push(A.bE(a.u,2,"@"))
break
case 126:k.push(A.bE(a.u,3,"~"))
break
case 60:k.push(a.p)
a.p=k.length
break
case 62:A.i0(a,k)
break
case 38:A.i_(a,k)
break
case 63:p=a.u
k.push(A.fn(p,A.ax(p,a.e,k.pop()),a.n))
break
case 47:p=a.u
k.push(A.fm(p,A.ax(p,a.e,k.pop()),a.n))
break
case 40:k.push(-3)
k.push(a.p)
a.p=k.length
break
case 41:A.hY(a,k)
break
case 91:k.push(a.p)
a.p=k.length
break
case 93:o=k.splice(a.p)
A.fk(a.u,a.e,o)
a.p=k.pop()
k.push(o)
k.push(-1)
break
case 123:k.push(a.p)
a.p=k.length
break
case 125:o=k.splice(a.p)
A.i3(a.u,a.e,o)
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
return A.ax(a.u,a.e,m)},
hZ(a,b,c,d){var s,r,q=b-48
for(s=c.length;a<s;++a){r=c.charCodeAt(a)
if(!(r>=48&&r<=57))break
q=q*10+(r-48)}d.push(q)
return a},
fj(a,b,c,d,e){var s,r,q,p,o,n,m=b+1
for(s=c.length;m<s;++m){r=c.charCodeAt(m)
if(r===46){if(e)break
e=!0}else{if(!((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124))q=r>=48&&r<=57
else q=!0
if(!q)break}}p=c.substring(b,m)
if(e){s=a.u
o=a.e
if(o.w===9)o=o.x
n=A.ig(s,o.x)[p]
if(n==null)A.e4('No "'+p+'" in "'+A.hI(o)+'"')
d.push(A.dK(s,o,n))}else d.push(p)
return m},
i0(a,b){var s,r=a.u,q=A.fi(a,b),p=b.pop()
if(typeof p=="string")b.push(A.bD(r,p,q))
else{s=A.ax(r,a.e,p)
switch(s.w){case 11:b.push(A.er(r,s,q,a.n))
break
default:b.push(A.eq(r,s,q))
break}}},
hY(a,b){var s,r,q,p=a.u,o=b.pop(),n=null,m=null
if(typeof o=="number")switch(o){case-1:n=b.pop()
break
case-2:m=b.pop()
break
default:b.push(o)
break}else b.push(o)
s=A.fi(a,b)
o=b.pop()
switch(o){case-3:o=b.pop()
if(n==null)n=p.sEA
if(m==null)m=p.sEA
r=A.ax(p,a.e,o)
q=new A.cp()
q.a=s
q.b=n
q.c=m
b.push(A.fl(p,r,q))
return
case-4:b.push(A.fo(p,b.pop(),s))
return
default:throw A.e(A.bO("Unexpected state under `()`: "+A.p(o)))}},
i_(a,b){var s=b.pop()
if(0===s){b.push(A.bE(a.u,1,"0&"))
return}if(1===s){b.push(A.bE(a.u,4,"1&"))
return}throw A.e(A.bO("Unexpected extended operation "+A.p(s)))},
fi(a,b){var s=b.splice(a.p)
A.fk(a.u,a.e,s)
a.p=b.pop()
return s},
ax(a,b,c){if(typeof c=="string")return A.bD(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.i1(a,b,c)}else return c},
fk(a,b,c){var s,r=c.length
for(s=0;s<r;++s)c[s]=A.ax(a,b,c[s])},
i3(a,b,c){var s,r=c.length
for(s=2;s<r;s+=3)c[s]=A.ax(a,b,c[s])},
i1(a,b,c){var s,r,q=b.w
if(q===9){if(c===0)return b.x
s=b.y
r=s.length
if(c<=r)return s[c-1]
c-=r
b=b.x
q=b.w}else if(c===0)return b
if(q!==8)throw A.e(A.bO("Indexed base must be an interface type"))
s=b.y
if(c<=s.length)return s[c-1]
throw A.e(A.bO("Bad index "+c+" for "+b.i(0)))},
jg(a,b,c){var s,r=b.d
if(r==null)r=b.d=new Map()
s=r.get(c)
if(s==null){s=A.w(a,b,null,c,null)
r.set(c,s)}return s},
w(a,b,c,d,e){var s,r,q,p,o,n,m,l,k,j,i
if(b===d)return!0
if(A.aE(d))return!0
s=b.w
if(s===4)return!0
if(A.aE(b))return!1
if(b.w===1)return!0
r=s===13
if(r)if(A.w(a,c[b.x],c,d,e))return!0
q=d.w
p=t.P
if(b===p||b===t.T){if(q===7)return A.w(a,b,c,d.x,e)
return d===p||d===t.T||q===6}if(d===t.K){if(s===7)return A.w(a,b.x,c,d,e)
return s!==6}if(s===7){if(!A.w(a,b.x,c,d,e))return!1
return A.w(a,A.en(a,b),c,d,e)}if(s===6)return A.w(a,p,c,d,e)&&A.w(a,b.x,c,d,e)
if(q===7){if(A.w(a,b,c,d.x,e))return!0
return A.w(a,b,c,A.en(a,d),e)}if(q===6)return A.w(a,b,c,p,e)||A.w(a,b,c,d.x,e)
if(r)return!1
p=s!==11
if((!p||s===12)&&d===t.Z)return!0
o=s===10
if(o&&d===t.k)return!0
if(q===12){if(b===t.L)return!0
if(s!==12)return!1
n=b.y
m=d.y
l=n.length
if(l!==m.length)return!1
c=c==null?n:n.concat(c)
e=e==null?m:m.concat(e)
for(k=0;k<l;++k){j=n[k]
i=m[k]
if(!A.w(a,j,c,i,e)||!A.w(a,i,e,j,c))return!1}return A.fy(a,b.x,c,d.x,e)}if(q===11){if(b===t.L)return!0
if(p)return!1
return A.fy(a,b,c,d,e)}if(s===8){if(q!==8)return!1
return A.iA(a,b,c,d,e)}if(o&&q===10)return A.iF(a,b,c,d,e)
return!1},
fy(a3,a4,a5,a6,a7){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2
if(!A.w(a3,a4.x,a5,a6.x,a7))return!1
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
if(!A.w(a3,p[h],a7,g,a5))return!1}for(h=0;h<m;++h){g=l[h]
if(!A.w(a3,p[o+h],a7,g,a5))return!1}for(h=0;h<i;++h){g=l[m+h]
if(!A.w(a3,k[h],a7,g,a5))return!1}f=s.c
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
if(!A.w(a3,e[a+2],a7,g,a5))return!1
break}}while(b<d){if(f[b+1])return!1
b+=3}return!0},
iA(a,b,c,d,e){var s,r,q,p,o,n=b.x,m=d.x
while(n!==m){s=a.tR[n]
if(s==null)return!1
if(typeof s=="string"){n=s
continue}r=s[m]
if(r==null)return!1
q=r.length
p=q>0?new Array(q):v.typeUniverse.sEA
for(o=0;o<q;++o)p[o]=A.dK(a,b,r[o])
return A.fr(a,p,null,c,d.y,e)}return A.fr(a,b.y,null,c,d.y,e)},
fr(a,b,c,d,e,f){var s,r=b.length
for(s=0;s<r;++s)if(!A.w(a,b[s],d,e[s],f))return!1
return!0},
iF(a,b,c,d,e){var s,r=b.y,q=d.y,p=r.length
if(p!==q.length)return!1
if(b.x!==d.x)return!1
for(s=0;s<p;++s)if(!A.w(a,r[s],c,q[s],e))return!1
return!0},
aW(a){var s=a.w,r=!0
if(!(a===t.P||a===t.T))if(!A.aE(a))if(s!==6)r=s===7&&A.aW(a.x)
return r},
aE(a){var s=a.w
return s===2||s===3||s===4||s===5||a===t.X},
fq(a,b){var s,r,q=Object.keys(b),p=q.length
for(s=0;s<p;++s){r=q[s]
a[r]=b[r]}},
dL(a){return a>0?new Array(a):v.typeUniverse.sEA},
U:function U(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
cp:function cp(){this.c=this.b=this.a=null},
cB:function cB(a){this.a=a},
co:function co(){},
bB:function bB(a){this.a=a},
hQ(){var s,r,q
if(self.scheduleImmediate!=null)return A.j_()
if(self.MutationObserver!=null&&self.document!=null){s={}
r=self.document.createElement("div")
q=self.document.createElement("span")
s.a=null
new self.MutationObserver(A.cC(new A.dk(s),1)).observe(r,{childList:true})
return new A.dj(s,r,q)}else if(self.setImmediate!=null)return A.j0()
return A.j1()},
hR(a){self.scheduleImmediate(A.cC(new A.dl(t.M.a(a)),0))},
hS(a){self.setImmediate(A.cC(new A.dm(t.M.a(a)),0))},
hT(a){A.fe(B.x,t.M.a(a))},
fe(a,b){return A.i5(0,b)},
i5(a,b){var s=new A.dH()
s.bw(a,b)
return s},
eB(a){return new A.cl(new A.z($.u,a.h("z<0>")),a.h("cl<0>"))},
ex(a,b){a.$2(0,null)
b.b=!0
return b.a},
eu(a,b){A.il(a,b)},
ew(a,b){var s,r,q=b.$ti
q.h("1/?").a(a)
s=a==null?q.c.a(a):a
if(!b.b)b.a.bC(s)
else{r=b.a
if(q.h("ac<1>").b(s))r.aR(s)
else r.aT(s)}},
ev(a,b){var s=A.X(a),r=A.aC(a),q=b.b,p=b.a
if(q)p.ag(new A.S(s,r))
else p.aQ(new A.S(s,r))},
il(a,b){var s,r,q=new A.dN(b),p=new A.dO(b)
if(a instanceof A.z)a.b7(q,p,t.z)
else{s=t.z
if(a instanceof A.z)a.aH(q,p,s)
else{r=new A.z($.u,t._)
r.a=8
r.c=a
r.b7(q,p,s)}}},
eC(a){var s=function(b,c){return function(d,e){while(true){try{b(d,e)
break}catch(q){e=q
d=c}}}}(a,1),r=$.u
return r.b1(r,t.A.a(new A.dR(s)),t.H,t.S,t.z)},
e8(a){var s
if(t.R.b(a)){s=a.ga0()
if(s!=null)return s}return B.Y},
f_(a,b){var s
if(!b.b(null))throw A.e(A.cG(null,"computation","The type parameter is not nullable"))
s=new A.z($.u,b.h("z<0>"))
A.hL(a,new A.cZ(null,s,b))
return s},
ds(a,b,c){var s,r,q,p,o,n={},m=n.a=a
for(s=t._;r=m.a,(r&4)!==0;m=a){a=s.a(m.c)
n.a=a}if(m===b){s=A.hJ()
b.aQ(new A.S(new A.Z(!0,m,null,"Cannot complete a future with itself"),s))
return}q=b.a&1
s=m.a=r|q
if((s&24)===0){p=t.F.a(b.c)
b.a=b.a&1|4
b.c=m
m.aZ(p)
return}if(!c)if(b.c==null)m=(s&16)===0||q!==0
else m=!1
else m=!0
if(m){p=b.Y()
b.a2(n.a)
A.av(b,p)
return}b.a^=2
o=b.b
o.Z(o,new A.dt(n,b))},
av(a,b){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e={},d=e.a=a
for(s=t.n,r=t.F;;){q={}
p=d.a
o=(p&16)===0
n=!o
if(b==null){if(n&&(p&1)===0){m=s.a(d.c)
d=d.b
d.am(d,m.a,m.b)}return}q.a=b
l=b.a
for(d=b;l!=null;d=l,l=k){d.a=null
A.av(e.a,d)
q.a=l
k=l.a}j=e.a.c
q.b=n
q.c=j
if(o){p=d.c
p=(p&1)!==0||(p&15)===8}else p=!0
if(p){i=d.b.b
h=$.u
if(h!==i)$.u=i
else h=null
d=d.c
if((d&15)===8)new A.dx(q,e,n).$0()
else if(o){if((d&1)!==0)new A.dw(q,j).$0()}else if((d&2)!==0)new A.dv(e,q).$0()
if(h!=null)$.u=h
d=q.c
if(d instanceof A.z){p=q.a.$ti
p=p.h("ac<2>").b(d)||!p.y[1].b(d)}else p=!1
if(p){g=q.a.b
if((d.a&24)!==0){f=r.a(g.c)
g.c=null
b=g.a4(f)
g.a=d.a&30|g.a&1
g.c=d.c
e.a=d
continue}else A.ds(d,g,!0)
return}}g=q.a.b
f=r.a(g.c)
g.c=null
b=g.a4(f)
d=q.b
p=q.c
if(!d){g.$ti.c.a(p)
g.a=8
g.c=p}else{s.a(p)
g.a=g.a&1|16
g.c=p}e.a=g
d=g}},
iO(a,b){var s=t.Q
if(s.b(a))return b.b1(b,s.a(a),t.z,t.K,t.l)
s=t.v
if(s.b(a))return b.b3(b,s.a(a),t.z,t.K)
throw A.e(A.cG(a,"onError",u.c))},
iL(){var s,r
for(s=$.aS;s!=null;s=$.aS){$.bI=null
r=s.b
$.aS=r
if(r==null)$.bH=null
s.a.$0()}},
iU(){$.eA=!0
try{A.iL()}finally{$.bI=null
$.eA=!1
if($.aS!=null)$.eM().$1(A.fH())}},
fD(a){var s=new A.cm(a),r=$.bH
if(r==null){$.aS=$.bH=s
if(!$.eA)$.eM().$1(A.fH())}else $.bH=r.b=s},
iR(a){var s,r,q,p=$.aS
if(p==null){A.fD(a)
$.bI=$.bH
return}s=new A.cm(a)
r=$.bI
if(r==null){s.b=p
$.aS=$.bI=s}else{q=r.b
s.b=q
$.bI=r.b=s
if(q==null)$.bH=s}},
jy(a,b){A.eD(a,"stream",t.K)
return new A.cw(b.h("cw<0>"))},
hL(a,b){var s=$.u
if(s===B.o)return s.aU(s,a,t.M.a(b))
return s.aU(s,a,t.M.a(s.c_(b)))},
iP(a,b){A.iR(new A.dQ(a,b))},
iQ(a,b){if(B.o!==a)b=a.ba(b,t.H)
A.fD(b)},
dk:function dk(a){this.a=a},
dj:function dj(a,b,c){this.a=a
this.b=b
this.c=c},
dl:function dl(a){this.a=a},
dm:function dm(a){this.a=a},
dH:function dH(){},
dI:function dI(a,b){this.a=a
this.b=b},
cl:function cl(a,b){this.a=a
this.b=!1
this.$ti=b},
dN:function dN(a){this.a=a},
dO:function dO(a){this.a=a},
dR:function dR(a){this.a=a},
S:function S(a,b){this.a=a
this.b=b},
cZ:function cZ(a,b,c){this.a=a
this.b=b
this.c=c},
au:function au(a,b,c,d,e){var _=this
_.a=null
_.b=a
_.c=b
_.d=c
_.e=d
_.$ti=e},
z:function z(a,b){var _=this
_.a=0
_.b=a
_.c=null
_.$ti=b},
dp:function dp(a,b){this.a=a
this.b=b},
du:function du(a,b){this.a=a
this.b=b},
dt:function dt(a,b){this.a=a
this.b=b},
dr:function dr(a,b){this.a=a
this.b=b},
dq:function dq(a,b){this.a=a
this.b=b},
dx:function dx(a,b,c){this.a=a
this.b=b
this.c=c},
dy:function dy(a,b){this.a=a
this.b=b},
dz:function dz(a){this.a=a},
dw:function dw(a,b){this.a=a
this.b=b},
dv:function dv(a,b){this.a=a
this.b=b},
cm:function cm(a){this.a=a
this.b=null},
cw:function cw(a){this.$ti=a},
dg:function dg(){},
di:function di(a,b,c){this.a=a
this.b=b
this.c=c},
dh:function dh(a,b){this.a=a
this.b=b},
dQ:function dQ(a,b){this.a=a
this.b=b},
ei(a,b,c){return b.h("@<0>").v(c).h("eh<1,2>").a(A.fK(a,new A.a5(b.h("@<0>").v(c).h("a5<1,2>"))))},
bc(a,b){return new A.a5(a.h("@<0>").v(b).h("a5<1,2>"))},
hA(a){return new A.bu(a.h("bu<0>"))},
ep(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
hW(a,b,c){var s=new A.aw(a,b,c.h("aw<0>"))
s.c=a.e
return s},
ht(a,b){var s,r=A.K(a),q=new J.a2(a,a.length,r.h("a2<1>"))
if(q.n()){s=q.d
return s==null?r.c.a(s):s}return null},
ej(a){var s,r
if(A.eI(a))return"{...}"
s=new A.at("")
try{r={}
B.b.m($.P,a)
s.a+="{"
r.a=!0
a.L(0,new A.d5(r,s))
s.a+="}"}finally{if(0>=$.P.length)return A.a($.P,-1)
$.P.pop()}r=s.a
return r.charCodeAt(0)==0?r:r},
bu:function bu(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
ct:function ct(a){this.a=a
this.c=this.b=null},
aw:function aw(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
j:function j(){},
G:function G(){},
d5:function d5(a,b){this.a=a
this.b=b},
aQ:function aQ(){},
bz:function bz(){},
iM(a,b){var s,r,q,p=null
try{p=JSON.parse(a)}catch(r){s=A.X(r)
q=A.ea(String(s),null)
throw A.e(q)}q=A.dP(p)
return q},
dP(a){var s
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.cr(a,Object.create(null))
for(s=0;s<a.length;++s)a[s]=A.dP(a[s])
return a},
f3(a,b,c){return new A.b9(a,b)},
io(a){return a.cA()},
hU(a,b){return new A.dB(a,[],A.j4())},
hV(a,b,c){var s,r=new A.at(""),q=A.hU(r,b)
q.ab(a)
s=r.a
return s.charCodeAt(0)==0?s:s},
cr:function cr(a,b){this.a=a
this.b=b
this.c=null},
cs:function cs(a){this.a=a},
bR:function bR(){},
bT:function bT(){},
b9:function b9(a,b){this.a=a
this.b=b},
c_:function c_(a,b){this.a=a
this.b=b},
d0:function d0(){},
d2:function d2(a){this.b=a},
d1:function d1(a){this.a=a},
dC:function dC(){},
dD:function dD(a,b){this.a=a
this.b=b},
dB:function dB(a,b,c){this.c=a
this.a=b
this.b=c},
eH(a){var s=A.f6(a,null)
if(s!=null)return s
throw A.e(A.ea(a,null))},
ho(a,b){a=A.x(a,new Error())
if(a==null)a=A.bG(a)
a.stack=b.i(0)
throw a},
d4(a,b,c){var s,r,q
if(a>4294967295)A.e4(A.da(a,0,4294967295,"length",null))
s=A.i(new Array(a),c.h("r<0>"))
s.$flags=1
r=s
if(a!==0&&b!=null)for(s=r.length,q=0;q<s;++q)r[q]=b
return r},
bd(a,b){var s,r
if(Array.isArray(a))return A.i(a.slice(0),b.h("r<0>"))
s=A.i([],b.h("r<0>"))
for(r=J.bL(a);r.n();)B.b.m(s,r.gt())
return s},
hH(a){return new A.b4(a,A.f2(a,!1,!0,!1,!1,""))},
fc(a,b,c){var s=J.bL(b)
if(!s.n())return a
if(c.length===0){do a+=A.p(s.gt())
while(s.n())}else{a+=A.p(s.gt())
while(s.n())a=a+c+A.p(s.gt())}return a},
hJ(){return A.aC(new Error())},
hn(a,b,c){var s,r
for(s=0;s<3;++s){r=a[s]
if(r.b===b)return r}throw A.e(A.cG(b,"name","No enum value with that name"))},
bU(a){if(typeof a=="number"||A.ez(a)||a==null)return J.aF(a)
if(typeof a=="string")return JSON.stringify(a)
return A.hF(a)},
hp(a,b){A.eD(a,"error",t.K)
A.eD(b,"stackTrace",t.l)
A.ho(a,b)},
bO(a){return new A.bN(a)},
cF(a,b){return new A.Z(!1,null,b,a)},
cG(a,b,c){return new A.Z(!0,a,b,c)},
f7(a){var s=null
return new A.aP(s,s,!1,s,s,a)},
da(a,b,c,d,e){return new A.aP(b,c,!0,a,d,"Invalid value")},
f9(a,b,c){if(0>a||a>c)throw A.e(A.da(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.e(A.da(b,a,c,"end",null))
return b}return c},
f8(a,b){return a},
eb(a,b,c,d){return new A.bV(b,!0,a,d,"Index out of range")},
df(a){return new A.bq(a)},
fg(a){return new A.ch(a)},
a4(a){return new A.bS(a)},
ea(a,b){return new A.cY(a,b)},
hu(a,b,c){var s,r
if(A.eI(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}s=A.i([],t.s)
B.b.m($.P,a)
try{A.iJ(a,s)}finally{if(0>=$.P.length)return A.a($.P,-1)
$.P.pop()}r=A.fc(b,t.a.a(s),", ")+c
return r.charCodeAt(0)==0?r:r},
ee(a,b,c){var s,r
if(A.eI(a))return b+"..."+c
s=new A.at(b)
B.b.m($.P,a)
try{r=s
r.a=A.fc(r.a,a,", ")}finally{if(0>=$.P.length)return A.a($.P,-1)
$.P.pop()}s.a+=c
r=s.a
return r.charCodeAt(0)==0?r:r},
iJ(a,b){var s,r,q,p,o,n,m,l=a.gu(a),k=0,j=0
for(;;){if(!(k<80||j<3))break
if(!l.n())return
s=A.p(l.gt())
B.b.m(b,s)
k+=s.length+2;++j}if(!l.n()){if(j<=5)return
if(0>=b.length)return A.a(b,-1)
r=b.pop()
if(0>=b.length)return A.a(b,-1)
q=b.pop()}else{p=l.gt();++j
if(!l.n()){if(j<=4){B.b.m(b,A.p(p))
return}r=A.p(p)
if(0>=b.length)return A.a(b,-1)
q=b.pop()
k+=r.length+2}else{o=l.gt();++j
for(;l.n();p=o,o=n){n=l.gt();++j
if(j>100){for(;;){if(!(k>75&&j>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2;--j}B.b.m(b,"...")
return}}q=A.p(p)
r=A.p(o)
k+=r.length+q.length+4}}if(j>b.length+2){k+=5
m="..."}else m=null
for(;;){if(!(k>80&&b.length>3))break
if(0>=b.length)return A.a(b,-1)
k-=b.pop().length+2
if(m==null){k+=5
m="..."}}if(m!=null)B.b.m(b,m)
B.b.m(b,q)
B.b.m(b,r)},
f4(a,b,c){var s
if(B.G===c){s=J.a1(a)
b=J.a1(b)
return A.fd(A.cf(A.cf($.eN(),s),b))}s=J.a1(a)
b=J.a1(b)
c=J.a1(c)
c=A.fd(A.cf(A.cf(A.cf($.eN(),s),b),c))
return c},
ao:function ao(){},
cn:function cn(){},
o:function o(){},
bN:function bN(a){this.a=a},
a7:function a7(){},
Z:function Z(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aP:function aP(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bV:function bV(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
bq:function bq(a){this.a=a},
ch:function ch(a){this.a=a},
cb:function cb(a){this.a=a},
bS:function bS(a){this.a=a},
c7:function c7(){},
bp:function bp(){},
dn:function dn(a){this.a=a},
cY:function cY(a,b){this.a=a
this.b=b},
d:function d(){},
ag:function ag(a,b,c){this.a=a
this.b=b
this.$ti=c},
y:function y(){},
l:function l(){},
cz:function cz(){},
cd:function cd(){this.b=this.a=0},
at:function at(a){this.a=a},
cq:function cq(){},
cv:function cv(){this.b=this.a=0},
hB(a){var s=B.ay.p(0,a.toLowerCase())
if(s==null)return null
return new A.v(s,a===a.toUpperCase()?B.c:B.e)},
eX(a,b,c,d,e,f,g,h,i){return new A.aZ(a,i,c,h,d,b,e,g,f)},
eY(a9,b0,b1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=null,a7=B.d.br(B.d.co(a9),A.hH("\\s+")),a8=A.d4(64,a6,t.w)
if(0>=a7.length)return A.a(a7,0)
s=a7[0].split("/")
for(r=0;r<8;++r){if(!(r<s.length))return A.a(s,r)
q=s[r].split("")
p=q.length
o=(7-r)*8
n=0
m=0
for(;m<p;++m){l=q[m]
k=A.f6(l,a6)
if(k!=null)n+=k
else{B.b.j(a8,o+n,A.hB(l));++n}}}j=a7.length>2?a7[2]:"-"
i=A.i([!1,!1,!1,!1],t.u)
q=t.t
h=A.i([7,0,7,0],q)
p=b0?B.ap:A.i(j.split(""),t.s)
o=p.length
g=t.S
f=b1
m=0
for(;m<p.length;p.length===o||(0,A.a0)(p),++m){l=p[m]
if(l==="-")continue
e=l===l.toUpperCase()
d=e?0:7
c=e?B.c:B.e
b=A.i([],q)
for(a=d*8,a0=0;a0<8;++a0){a1=a+a0
if(!(a1<64))return A.a(a8,a1)
if(J.Y(a8[a1],new A.v(B.j,c)))b.push(a0)}a2=A.ht(b,g)
if(a2==null)continue
a3=new A.v(B.h,c)
a4=l.toUpperCase()
n=a6
if(a4==="K")for(a0=7;a0>a2;--a0){b=a+a0
if(!(b>=0&&b<64))return A.a(a8,b)
if(J.Y(a8[b],a3)){n=a0
break}}else if(a4==="Q")for(a0=0;a0<a2;++a0){b=a+a0
if(!(b<64))return A.a(a8,b)
if(J.Y(a8[b],a3)){n=a0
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
p=q>1&&a7[1]==="b"?B.e:B.c
if(q>3&&a7[3]!=="-"){if(3>=q)return A.a(a7,3)
q=a7[3]
if(0>=q.length)return A.a(q,0)
q=(A.eH(B.d.aN(q,1))-1)*8+(q.charCodeAt(0)-97)}else q=a6
o=a7.length>4?A.eH(a7[4]):0
return A.eX(a8,b0,i,f,q,a7.length>5?A.eH(a7[5]):1,o,h,p)},
J:function J(a,b){this.a=a
this.b=b},
bl:function bl(a,b){this.a=a
this.b=b},
v:function v(a,b){this.a=a
this.b=b},
Q:function Q(a,b,c,d,e,f,g){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g},
aZ:function aZ(a,b,c,d,e,f,g,h,i){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=null},
cV:function cV(a){this.a=a},
cT:function cT(a){this.a=a},
cU:function cU(a){this.a=a},
cR:function cR(){},
cQ:function cQ(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cS:function cS(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
cO:function cO(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
cW:function cW(){},
cP:function cP(a){this.a=a},
ha(){return!1},
hb(a,b){var s,r,q,p,o,n
if(b.length<2)return b
s=t.r
r=A.i([],s)
q=A.i([],s)
for(s=b.length,p=0;p<b.length;b.length===s||(0,A.a0)(b),++p){o=b[p]
n=a.a7()
n.a1(o)
B.b.m(n.f&&n.gG().length!==0&&B.b.gV(n.gG()).c!=null?r:q,o)}s=A.bd(r,t.C)
B.b.a_(s,q)
return s},
eS(a){var s=a.b,r=a.be(s),q=a.be(s===B.c?B.e:B.c)
if(r===0)return 3e4
return 100*(q-r)+2*Math.min(a.gG().length,20)},
cD:function cD(a,b,c){var _=this
_.a=a
_.c=_.b=$
_.d=0
_.e=b
_.f=c},
cE:function cE(a){this.a=a},
cA:function cA(){},
hg(){return!1},
hh(a){var s
switch(a){case B.m:s=2
break
case B.l:s=3
break
case B.h:s=4
break
case B.k:s=5
break
default:s=0
break}return s},
cI(b6){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=b6.a
for(s=0;s<16;++s){r=$.aX()
r.$flags&2&&A.c(r)
r[s]=0
r=$.e6()
r.$flags&2&&A.c(r)
r[s]=8
r=$.e5()
r.$flags&2&&A.c(r)
r[s]=-1}for(q=0,p=0;p<64;++p){o=b5[p]
if(o!==0&&(o&7)===1){s=B.a.l(o,3)*8+(p&7)
n=p>>>3
r=$.aX()
if(!(s<16))return A.a(r,s)
m=r[s]
r.$flags&2&&A.c(r)
r[s]=m+1;++q
r=$.e6()
if(n<r[s]){r.$flags&2&&A.c(r)
r[s]=n}r=$.e5()
if(n>r[s]){r.$flags&2&&A.c(r)
r[s]=n}}}for(l=0,k=0,j=0,i=0,h=0,g=0,f=0,e=!1,p=0;p<64;++p){o=b5[p]
if(o===0)continue
d=B.a.l(o,3)
r=d===0
c=!0
b=r?1:-1
a=p&7
n=p>>>3
a0=r?(7-n)*8+a:n*8+a
switch(o&7){case 1:if(!(a0>=0&&a0<64))return A.a(B.K,a0)
l+=b*(100+B.K[a0])
k+=b*(120+B.an[a0])
if(a>0){m=$.aX()
a1=d*8+a-1
if(!(a1<16))return A.a(m,a1)
a2=m[a1]}else a2=0
if(a<7){m=$.aX()
a1=d*8+a+1
if(!(a1<16))return A.a(m,a1)
a3=m[a1]}else a3=0
if(a2===0&&a3===0){l-=b*12
k-=b*18}a4=((d^1)>>>0)*8
a6=Math.max(0,a-1)
m=Math.min(7,a+1)
for(;;){if(!(a6<=m)){a5=!0
break}a1=a4+a6
if(r){a7=$.e5()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]>n}else{a7=$.e6()
if(!(a1>=0&&a1<16))return A.a(a7,a1)
a1=a7[a1]<n}if(a1){a5=!1
break}++a6}if(a5){a8=r?n:7-n
if(!(a8>=0&&a8<8))return A.a(B.M,a8)
l+=b*B.M[a8]
k+=b*B.ar[a8]}break
case 2:if(r)++g
else ++f;++j
r=$.H().a
if(!(p<r.length))return A.a(r,p)
r=r[p]
m=r.length
a9=0
b0=0
for(;b0<m;++b0){b1=r[b0]
if(!(b1>=0&&b1<64))return A.a(b5,b1)
b2=b5[b1]
if(b2===0||B.a.l(b2,3)!==d)++a9}if(!(a0>=0&&a0<64))return A.a(B.I,a0)
r=B.I[a0]
m=4*(a9-4)
l+=b*(320+r+m)
k+=b*(300+r+m)
break
case 3:if(r){++g;++i}else{++f;++h}++j
a9=A.e9(b5,p,d,4,8)
if(!(a0>=0&&a0<64))return A.a(B.O,a0)
r=b*(330+B.O[a0]+5*(a9-6))
l+=r
k+=r
break
case 4:j+=2
a9=A.e9(b5,p,d,0,4)
r=$.aX()
m=d*8+a
if(!(m<16))return A.a(r,m)
if(r[m]===0){m=((d^1)>>>0)*8+a
if(!(m<16))return A.a(r,m)
b3=r[m]===0?25:12}else b3=0
if(!(a0>=0&&a0<64))return A.a(B.L,a0)
r=a9-7
l+=b*(500+B.L[a0]+b3+2*r)
k+=b*(520+b3+4*r)
e=c
break
case 5:j+=4
a9=A.e9(b5,p,d,0,8)
if(!(a0>=0&&a0<64))return A.a(B.J,a0)
r=B.J[a0]
m=a9-13
l+=b*(900+r+m)
k+=b*(930+r+2*m)
e=c
break
case 6:if(!(a0>=0&&a0<64))return A.a(B.N,a0)
l+=b*(B.N[a0]+A.hf(b5,p,d))
k+=b*B.aj[a0]
break}}for(s=0;s<16;++s){r=$.aX()[s]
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
e9(a,b,c,d,e){var s,r,q,p,o,n,m
for(s=d,r=0;s<e;++s){q=$.H().d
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
else{if(B.a.l(m,3)!==c)++r
break}}}return r},
hf(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h=b&7,g=b>>>3,f=c===0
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
_.w=b
_.x=c
_.y=d
_.z=e
_.Q=f},
ai:function ai(a,b,c){this.e=a
this.a=b
this.b=c},
aI:function aI(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aR:function aR(){},
cH:function cH(a,b,c,d,e,f,g,h,i,j,k,l){var _=this
_.a=a
_.b=null
_.c=b
_.d=c
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.y=i
_.z=j
_.Q=k
_.ay=_.ax=_.at=_.as=$
_.ch=0
_.CW=l},
cL:function cL(a){this.a=a},
cM:function cM(a){this.a=a},
cN:function cN(a){this.a=a},
cK:function cK(a,b){this.a=a
this.b=b},
cJ:function cJ(a){this.a=a},
dW(a,b){return A.ja(a,b)},
ja(a4,a5){var s=0,r=A.eB(t.N),q,p=2,o=[],n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3
var $async$dW=A.eC(function(a6,a7){if(a6===1){o.push(a7)
s=p}for(;;)switch(s){case 0:p=4
n=t.e.a(B.t.c2(a5,null))
m=A.es(J.D(n,"chess960"))
l=J.Y(J.D(n,"antichess"),!0)
k=A.eY(A.V(J.D(n,"fen")),l,m)
j=A.i([],t.V)
for(b=t.N,a=J.h4(t.j.a(J.D(n,"history")),b),a0=a.$ti,a=new A.a6(a,a.gk(0),a0.h("a6<j.E>")),a0=a0.h("j.E");a.n();){a1=a.d
i=a1==null?a0.a(a1):a1
J.eQ(j,A.eY(i,l,m))}h=j
g=t.O.a(J.D(n,"lv"))
f=g==null?B.b.aC(B.al,new A.dX(n)):new A.E(A.A(J.D(n,"level")),A.A(J.D(g,0)),A.A(J.D(g,1)),A.A(J.D(g,2)),A.et(J.D(g,3)),A.es(J.D(g,4)))
e=A.hn(B.ah,A.V(J.D(n,"think")),t.x)
s=7
return A.eu(a4.a8(k,f,h,A.ft(J.D(n,"maxTimeMs")),e),$async$dW)
case 7:d=a7
if(d==null){j=B.t.aA(A.ei(["move",null],b,t.P),null)
q=j
s=1
break}j=B.t.aA(A.ei(["move",d.a.gbi(),"score",d.b,"depth",d.c,"nodes",d.d],b,t.K),null)
q=j
s=1
break
p=2
s=6
break
case 4:p=3
a3=o.pop()
c=A.X(a3)
j=t.N
j=B.t.aA(A.ei(["error",J.aF(c)],j,j),null)
q=j
s=1
break
s=6
break
case 3:s=2
break
case 6:case 1:return A.ew(q,r)
case 2:return A.ev(o.at(-1),r)}})
return A.ex($async$dW,r)},
dX:function dX(a){this.a=a},
i4(){var s,r,q,p,o,n=t.p,m=A.i([],n),l=A.i([],n),k=t.B
n=A.i([A.i([],n),A.i([],n)],k)
k=A.i([],k)
s=new Int32Array(1024)
r=new Int32Array(1024)
q=new Int32Array(16)
p=new Int32Array(16)
o=new Int32Array(8)
n=new A.dE(m,l,n,k,s,r,q,p,o,new Int32Array(8))
n.bv()
return n},
fb(a){var s=new Int8Array(64),r=new Int8Array(4),q=new Int8Array(64),p=new Int32Array(2),o=new Int8Array(1024),n=new Int8Array(1024),m=new Int8Array(1024),l=new Int32Array(1024),k=new Int32Array(1024),j=new Int32Array(1024),i=new Int32Array(2048),h=new Int32Array(2048)
s=new A.db(s,r,q,p,o,n,m,l,k,j,i,h,new Int32Array(34816))
s.bt(a)
return s},
dE:function dE(a,b,c,d,e,f,g,h,i,j){var _=this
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
dG:function dG(a,b){this.a=a
this.b=b},
dF:function dF(a){this.a=a},
db:function db(a,b,c,d,e,f,g,h,i,j,k,l,m){var _=this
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
ji(){var s,r=new Int32Array(524288),q=new Int32Array(524288),p=new Int32Array(524288),o=new Int8Array(524288),n=new Int8Array(524288),m=new Int32Array(272),l=new Int32Array(8192),k=new Int32Array(34816),j=A.d4(1024,0,t.S),i=A.d4(1024,!1,t.y),h=A.dM(v.G.self)
i=new A.e2(new A.cH(B.H,r,q,p,o,n,m,l,k,j,i,A.fI()))
if(typeof i=="function")A.e4(A.cF("Attempting to rewrap a JS function.",null))
s=function(a,b){return function(c){return a(b,c,arguments.length)}}(A.im,i)
s[$.eL()]=i
h.onmessage=s},
e2:function e2(a){this.a=a},
e1:function e1(){},
fQ(a){return v.mangledGlobalNames[a]},
jm(a){throw A.x(new A.aL("Field '"+a+"' has been assigned during initialization."),new Error())},
B(){throw A.x(A.hz(""),new Error())},
fP(){throw A.x(A.hy(""),new Error())},
im(a,b,c){t.Z.a(a)
if(A.A(c)>=1)return a.$1(b)
return a.$0()}},B={}
var w=[A,J,B]
var $={}
A.ef.prototype={}
J.bW.prototype={
E(a,b){return a===b},
gA(a){return A.bm(a)},
i(a){return"Instance of '"+A.c9(a)+"'"},
gB(a){return A.az(A.ey(this))}}
J.bY.prototype={
i(a){return String(a)},
gA(a){return a?519018:218159},
gB(a){return A.az(t.y)},
$im:1,
$iq:1}
J.b2.prototype={
E(a,b){return null==b},
i(a){return"null"},
gA(a){return 0},
$im:1,
$iy:1}
J.b6.prototype={$it:1}
J.af.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.c8.prototype={}
J.aj.prototype={}
J.ae.prototype={
i(a){var s=a[$.fS()]
if(s==null)s=a[$.eL()]
if(s==null)return this.bs(a)
return"JavaScript function for "+J.aF(s)},
$iap:1}
J.b5.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.b7.prototype={
gA(a){return 0},
i(a){return String(a)}}
J.r.prototype={
a6(a,b){return new A.a3(a,A.K(a).h("@<1>").v(b).h("a3<1,2>"))},
m(a,b){A.K(a).c.a(b)
a.$flags&1&&A.c(a,29)
a.push(b)},
a_(a,b){var s
A.K(a).h("d<1>").a(b)
a.$flags&1&&A.c(a,"addAll",2)
if(Array.isArray(b)){this.by(a,b)
return}for(s=J.bL(b);s.n();)a.push(s.gt())},
by(a,b){var s,r
t.b.a(b)
s=b.length
if(s===0)return
if(a===b)throw A.e(A.a4(a))
for(r=0;r<s;++r)a.push(b[r])},
aC(a,b){var s,r,q
A.K(a).h("q(1)").a(b)
s=a.length
for(r=0;r<s;++r){q=a[r]
if(b.$1(q))return q
if(a.length!==s)throw A.e(A.a4(a))}throw A.e(A.f0())},
K(a,b){if(!(b<a.length))return A.a(a,b)
return a[b]},
gV(a){if(a.length>0)return a[0]
throw A.e(A.f0())},
bZ(a,b){var s,r
A.K(a).h("q(1)").a(b)
s=a.length
for(r=0;r<s;++r){if(b.$1(a[r]))return!0
if(a.length!==s)throw A.e(A.a4(a))}return!1},
bq(a,b){var s,r,q,p,o,n=A.K(a)
n.h("b(1,1)?").a(b)
a.$flags&2&&A.c(a,"sort")
s=a.length
if(s<2)return
if(b==null)b=J.ix()
if(s===2){r=a[0]
q=a[1]
n=b.$2(r,q)
if(typeof n!=="number")return n.N()
if(n>0){a[0]=q
a[1]=r}return}p=0
if(n.c.b(null))for(o=0;o<a.length;++o)if(a[o]===void 0){a[o]=null;++p}a.sort(A.cC(b,2))
if(p>0)this.bS(a,p)},
bS(a,b){var s,r=a.length
for(;s=r-1,r>0;r=s)if(a[s]===null){a[s]=void 0;--b
if(b===0)break}},
bp(a,b){var s,r,q,p
a.$flags&2&&A.c(a,"shuffle")
if(b==null)b=B.H
s=a.length
while(s>1){r=b.M(s);--s
q=a.length
if(!(s<q))return A.a(a,s)
p=a[s]
if(!(r>=0&&r<q))return A.a(a,r)
a[s]=a[r]
a[r]=p}},
cc(a,b){var s,r=a.length
if(0>=r)return-1
for(s=0;s<r;++s){if(!(s<a.length))return A.a(a,s)
if(J.Y(a[s],b))return s}return-1},
gC(a){return a.length===0},
gS(a){return a.length!==0},
i(a){return A.ee(a,"[","]")},
gu(a){return new J.a2(a,a.length,A.K(a).h("a2<1>"))},
gA(a){return A.bm(a)},
gk(a){return a.length},
p(a,b){if(!(b>=0&&b<a.length))throw A.e(A.dS(a,b))
return a[b]},
j(a,b,c){A.K(a).c.a(c)
a.$flags&2&&A.c(a)
if(!(b>=0&&b<a.length))throw A.e(A.dS(a,b))
a[b]=c},
$ih:1,
$id:1,
$if:1}
J.bX.prototype={
cp(a){var s,r,q
if(!Array.isArray(a))return null
s=a.$flags|0
if((s&4)!==0)r="const, "
else if((s&2)!==0)r="unmodifiable, "
else r=(s&1)!==0?"fixed, ":""
q="Instance of '"+A.c9(a)+"'"
if(r==="")return q
return q+" ("+r+"length: "+a.length+")"}}
J.d_.prototype={}
J.a2.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s,r=this,q=r.a,p=q.length
if(r.b!==p){q=A.a0(q)
throw A.e(q)}s=r.c
if(s>=p){r.d=null
return!1}r.d=q[s]
r.c=s+1
return!0},
$iF:1}
J.aK.prototype={
U(a,b){var s
A.et(b)
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){s=this.gaF(b)
if(this.gaF(a)===s)return 0
if(this.gaF(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gaF(a){return a===0?1/a<0:a<0},
c8(a){var s,r
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){s=a|0
return a===s?s:s-1}r=Math.floor(a)
if(isFinite(r))return r
throw A.e(A.df(""+a+".floor()"))},
bh(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.e(A.df(""+a+".round()"))},
c0(a,b,c){if(B.a.U(b,c)>0)throw A.e(A.fG(b))
if(this.U(a,b)<0)return b
if(this.U(a,c)>0)return c
return a},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gA(a){var s,r,q,p,o=a|0
if(a===o)return o&536870911
s=Math.abs(a)
r=Math.log(s)/0.6931471805599453|0
q=Math.pow(2,r)
p=s<1?s/q:q/s
return((p*9007199254740992|0)+(p*3542243181176521|0))*599197+r*1259&536870911},
F(a,b){var s=a%b
if(s===0)return 0
if(s>0)return s
return s+b},
q(a,b){return(a|0)===a?a/b|0:this.bX(a,b)},
bX(a,b){var s=a/b
if(s>=-2147483648&&s<=2147483647)return s|0
if(s>0){if(s!==1/0)return Math.floor(s)}else if(s>-1/0)return Math.ceil(s)
throw A.e(A.df("Result of truncating division is "+A.p(s)+": "+A.p(a)+" ~/ "+b))},
b6(a,b){return b>31?0:a<<b>>>0},
l(a,b){var s
if(a>0)s=this.bV(a,b)
else{s=b>31?31:b
s=a>>s>>>0}return s},
bV(a,b){return b>31?0:a>>>b},
gB(a){return A.az(t.o)},
$iT:1,
$ik:1,
$iL:1}
J.aJ.prototype={
bY(a){return Math.abs(a)},
bo(a){return-a},
gB(a){return A.az(t.S)},
$im:1,
$ib:1}
J.b3.prototype={
gB(a){return A.az(t.i)},
$im:1}
J.ad.prototype={
b9(a,b){return new A.cx(b,a,0)},
br(a,b){var s
if(typeof b=="string")return A.i(a.split(b),t.s)
else{if(b instanceof A.b4){s=b.e
s=!(s==null?b.e=b.bJ():s)}else s=!1
if(s)return A.i(a.split(b.b),t.s)
else return this.bM(a,b)}},
bM(a,b){var s,r,q,p,o,n,m=A.i([],t.s)
for(s=J.h3(b,a),s=s.gu(s),r=0,q=1;s.n();){p=s.gt()
o=p.gaL()
n=p.gaB()
q=n-o
if(q===0&&r===o)continue
B.b.m(m,this.O(a,r,o))
r=n}if(r<a.length||q>0)B.b.m(m,this.aN(a,r))
return m},
O(a,b,c){return a.substring(b,A.f9(b,c,a.length))},
aN(a,b){return this.O(a,b,null)},
co(a){var s,r,q,p=a.trim(),o=p.length
if(o===0)return p
if(0>=o)return A.a(p,0)
if(p.charCodeAt(0)===133){s=J.hw(p,1)
if(s===o)return""}else s=0
r=o-1
if(!(r>=0))return A.a(p,r)
q=p.charCodeAt(r)===133?J.hx(p,r):o
if(s===0&&q===o)return p
return p.substring(s,q)},
bn(a,b){var s,r
if(0>=b)return""
if(b===1||a.length===0)return a
if(b!==b>>>0)throw A.e(B.X)
for(s=a,r="";;){if((b&1)===1)r=s+r
b=b>>>1
if(b===0)break
s+=s}return r},
ck(a,b,c){var s=b-a.length
if(s<=0)return a
return this.bn(c,s)+a},
U(a,b){var s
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
gB(a){return A.az(t.N)},
gk(a){return a.length},
$im:1,
$iT:1,
$id7:1,
$in:1}
A.ak.prototype={
gu(a){return new A.aY(J.bL(this.gP()),A.N(this).h("aY<1,2>"))},
gk(a){return J.bM(this.gP())},
gC(a){return J.h7(this.gP())},
gS(a){return J.h8(this.gP())},
K(a,b){return A.N(this).y[1].a(J.h6(this.gP(),b))},
i(a){return J.aF(this.gP())}}
A.aY.prototype={
n(){return this.a.n()},
gt(){return this.$ti.y[1].a(this.a.gt())},
$iF:1}
A.an.prototype={
gP(){return this.a}}
A.bt.prototype={$ih:1}
A.bs.prototype={
p(a,b){return this.$ti.y[1].a(J.D(this.a,b))},
j(a,b,c){var s=this.$ti
J.eO(this.a,b,s.c.a(s.y[1].a(c)))},
$ih:1,
$if:1}
A.a3.prototype={
a6(a,b){return new A.a3(this.a,this.$ti.h("@<1>").v(b).h("a3<1,2>"))},
gP(){return this.a}}
A.aL.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.dc.prototype={}
A.h.prototype={}
A.as.prototype={
gu(a){var s=this
return new A.a6(s,s.gk(s),A.N(s).h("a6<as.E>"))},
gC(a){return this.gk(this)===0}}
A.a6.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s,r=this,q=r.a,p=J.dU(q),o=p.gk(q)
if(r.b!==o)throw A.e(A.a4(q))
s=r.c
if(s>=o){r.d=null
return!1}r.d=p.K(q,s);++r.c
return!0},
$iF:1}
A.a9.prototype={
gu(a){return new A.br(J.bL(this.a),this.b,this.$ti.h("br<1>"))}}
A.br.prototype={
n(){var s,r
for(s=this.a,r=this.b;s.n();)if(r.$1(s.gt()))return!0
return!1},
gt(){return this.a.gt()},
$iF:1}
A.I.prototype={}
A.bF.prototype={}
A.aH.prototype={
gC(a){return this.gk(this)===0},
i(a){return A.ej(this)},
$ia_:1}
A.b_.prototype={
gk(a){return this.b.length},
gbO(){var s=this.$keys
if(s==null){s=Object.keys(this.a)
this.$keys=s}return s},
az(a){if(typeof a!="string")return!1
if("__proto__"===a)return!1
return this.a.hasOwnProperty(a)},
p(a,b){if(!this.az(b))return null
return this.b[this.a[b]]},
L(a,b){var s,r,q,p
this.$ti.h("~(1,2)").a(b)
s=this.gbO()
r=this.b
for(q=s.length,p=0;p<q;++p)b.$2(s[p],r[p])}}
A.b1.prototype={
al(){var s=this,r=s.$map
if(r==null){r=new A.b8(s.$ti.h("b8<1,2>"))
A.fK(s.a,r)
s.$map=r}return r},
p(a,b){return this.al().p(0,b)},
L(a,b){this.$ti.h("~(1,2)").a(b)
this.al().L(0,b)},
gk(a){return this.al().a}}
A.d8.prototype={
$0(){return B.p.c8(1000*this.a.now())},
$S:2}
A.bo.prototype={}
A.dd.prototype={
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
A.bk.prototype={
i(a){return"Null check operator used on a null value"}}
A.bZ.prototype={
i(a){var s,r=this,q="NoSuchMethodError: method not found: '",p=r.b
if(p==null)return"NoSuchMethodError: "+r.a
s=r.c
if(s==null)return q+p+"' ("+r.a+")"
return q+p+"' on '"+s+"' ("+r.a+")"}}
A.ci.prototype={
i(a){var s=this.a
return s.length===0?"Error":"Error: "+s}}
A.d6.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.b0.prototype={}
A.bA.prototype={
i(a){var s,r=this.b
if(r!=null)return r
r=this.a
s=r!==null&&typeof r==="object"?r.stack:null
return this.b=s==null?"":s},
$iah:1}
A.ab.prototype={
i(a){var s=this.constructor,r=s==null?null:s.name
return"Closure '"+A.fR(r==null?"unknown":r)+"'"},
$iap:1,
gcs(){return this},
$C:"$1",
$R:1,
$D:null}
A.bP.prototype={$C:"$0",$R:0}
A.bQ.prototype={$C:"$2",$R:2}
A.cg.prototype={}
A.cc.prototype={
i(a){var s=this.$static_name
if(s==null)return"Closure of unknown static method"
return"Closure '"+A.fR(s)+"'"}}
A.aG.prototype={
E(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.aG))return!1
return this.$_target===b.$_target&&this.a===b.a},
gA(a){return(A.eK(this.a)^A.bm(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.c9(this.a)+"'")}}
A.ca.prototype={
i(a){return"RuntimeError: "+this.a}}
A.a5.prototype={
gk(a){return this.a},
gC(a){return this.a===0},
gW(){return new A.ar(this,A.N(this).h("ar<1>"))},
az(a){var s=this.cd(a)
return s},
cd(a){var s=this.d
if(s==null)return!1
return this.aa(this.aW(s,a),a)>=0},
p(a,b){var s,r,q,p,o=null
if(typeof b=="string"){s=this.b
if(s==null)return o
r=s[b]
q=r==null?o:r.b
return q}else if(typeof b=="number"&&(b&0x3fffffff)===b){p=this.c
if(p==null)return o
r=p[b]
q=r==null?o:r.b
return q}else return this.ce(b)},
ce(a){var s,r,q=this.d
if(q==null)return null
s=this.aW(q,a)
r=this.aa(s,a)
if(r<0)return null
return s[r].b},
j(a,b,c){var s,r,q,p,o,n,m=this,l=A.N(m)
l.c.a(b)
l.y[1].a(c)
if(typeof b=="string"){s=m.b
m.aO(s==null?m.b=m.ap():s,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){r=m.c
m.aO(r==null?m.c=m.ap():r,b,c)}else{q=m.d
if(q==null)q=m.d=m.ap()
p=m.aD(b)
o=q[p]
if(o==null)q[p]=[m.aq(b,c)]
else{n=m.aa(o,b)
if(n>=0)o[n].b=c
else o.push(m.aq(b,c))}}},
L(a,b){var s,r,q=this
A.N(q).h("~(1,2)").a(b)
s=q.e
r=q.r
while(s!=null){b.$2(s.a,s.b)
if(r!==q.r)throw A.e(A.a4(q))
s=s.c}},
aO(a,b,c){var s,r=A.N(this)
r.c.a(b)
r.y[1].a(c)
s=a[b]
if(s==null)a[b]=this.aq(b,c)
else s.b=c},
aq(a,b){var s=this,r=A.N(s),q=new A.d3(r.c.a(a),r.y[1].a(b))
if(s.e==null)s.e=s.f=q
else s.f=s.f.c=q;++s.a
s.r=s.r+1&1073741823
return q},
aD(a){return J.a1(a)&1073741823},
aW(a,b){return a[this.aD(b)]},
aa(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.Y(a[r].a,b))return r
return-1},
i(a){return A.ej(this)},
ap(){var s=Object.create(null)
s["<non-identifier-key>"]=s
delete s["<non-identifier-key>"]
return s},
$ieh:1}
A.d3.prototype={}
A.ar.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gu(a){var s=this.a
return new A.bb(s,s.r,s.e,this.$ti.h("bb<1>"))}}
A.bb.prototype={
gt(){return this.d},
n(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.e(A.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=s.a
r.c=s.c
return!0}},
$iF:1}
A.aq.prototype={
gk(a){return this.a.a},
gC(a){return this.a.a===0},
gu(a){var s=this.a
return new A.ba(s,s.r,s.e,this.$ti.h("ba<1,2>"))}}
A.ba.prototype={
gt(){var s=this.d
s.toString
return s},
n(){var s,r=this,q=r.a
if(r.b!==q.r)throw A.e(A.a4(q))
s=r.c
if(s==null){r.d=null
return!1}else{r.d=new A.ag(s.a,s.b,r.$ti.h("ag<1,2>"))
r.c=s.c
return!0}},
$iF:1}
A.b8.prototype={
aD(a){return A.j2(a)&1073741823},
aa(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.Y(a[r].a,b))return r
return-1}}
A.dY.prototype={
$1(a){return this.a(a)},
$S:4}
A.dZ.prototype={
$2(a,b){return this.a(a,b)},
$S:9}
A.e_.prototype={
$1(a){return this.a(A.V(a))},
$S:10}
A.b4.prototype={
i(a){return"RegExp/"+this.a+"/"+this.b.flags},
gbP(){var s=this,r=s.c
if(r!=null)return r
r=s.b
return s.c=A.f2(s.a,r.multiline,!r.ignoreCase,r.unicode,r.dotAll,"g")},
bJ(){var s,r=this.a
if(!A.jl(r,"(",0))return!1
s=this.b.unicode?"u":""
return new RegExp("(?:)|"+r,s).exec("").length>1},
b9(a,b){return new A.cj(this,b,0)},
bN(a,b){var s,r=this.gbP()
if(r==null)r=A.bG(r)
r.lastIndex=b
s=r.exec(a)
if(s==null)return null
return new A.cu(s)},
$id7:1,
$ihG:1}
A.cu.prototype={
gaL(){return this.b.index},
gaB(){var s=this.b
return s.index+s[0].length},
$iaM:1,
$ibn:1}
A.cj.prototype={
gu(a){return new A.ck(this.a,this.b,this.c)}}
A.ck.prototype={
gt(){var s=this.d
return s==null?t.q.a(s):s},
n(){var s,r,q,p,o,n,m=this,l=m.b
if(l==null)return!1
s=m.c
r=l.length
if(s<=r){q=m.a
p=q.bN(l,s)
if(p!=null){m.d=p
o=p.gaB()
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
$iF:1}
A.ce.prototype={
gaB(){return this.a+this.c.length},
$iaM:1,
gaL(){return this.a}}
A.cx.prototype={
gu(a){return new A.cy(this.a,this.b,this.c)}}
A.cy.prototype={
n(){var s,r,q=this,p=q.c,o=q.b,n=o.length,m=q.a,l=m.length
if(p+n>l){q.d=null
return!1}s=m.indexOf(o,p)
if(s<0){q.c=l+1
q.d=null
return!1}r=s+n
q.d=new A.ce(s,o)
q.c=r===q.c?r+1:r
return!0},
gt(){var s=this.d
s.toString
return s},
$iF:1}
A.aN.prototype={
gB(a){return B.aE},
$im:1}
A.bi.prototype={}
A.c0.prototype={
gB(a){return B.aF},
$im:1}
A.aO.prototype={
gk(a){return a.length},
$iM:1}
A.bg.prototype={
p(a,b){A.aa(b,a,a.length)
return a[b]},
j(a,b,c){A.fs(c)
a.$flags&2&&A.c(a)
A.aa(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.bh.prototype={
j(a,b,c){A.A(c)
a.$flags&2&&A.c(a)
A.aa(b,a,a.length)
a[b]=c},
$ih:1,
$id:1,
$if:1}
A.c1.prototype={
gB(a){return B.aG},
$im:1}
A.c2.prototype={
gB(a){return B.aH},
$im:1}
A.c3.prototype={
gB(a){return B.aI},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1}
A.be.prototype={
gB(a){return B.aJ},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1,
$iec:1}
A.bf.prototype={
gB(a){return B.aK},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1,
$ied:1}
A.c4.prototype={
gB(a){return B.aM},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1}
A.c5.prototype={
gB(a){return B.aN},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1}
A.bj.prototype={
gB(a){return B.aO},
gk(a){return a.length},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1}
A.c6.prototype={
gB(a){return B.aP},
gk(a){return a.length},
p(a,b){A.aa(b,a,a.length)
return a[b]},
$im:1}
A.bv.prototype={}
A.bw.prototype={}
A.bx.prototype={}
A.by.prototype={}
A.U.prototype={
h(a){return A.dK(v.typeUniverse,this,a)},
v(a){return A.id(v.typeUniverse,this,a)}}
A.cp.prototype={}
A.cB.prototype={
i(a){return A.O(this.a,null)}}
A.co.prototype={
i(a){return this.a}}
A.bB.prototype={$ia7:1}
A.dk.prototype={
$1(a){var s=this.a,r=s.a
s.a=null
r.$0()},
$S:5}
A.dj.prototype={
$1(a){var s,r
this.a.a=t.M.a(a)
s=this.b
r=this.c
s.firstChild?s.removeChild(r):s.appendChild(r)},
$S:11}
A.dl.prototype={
$0(){this.a.$0()},
$S:6}
A.dm.prototype={
$0(){this.a.$0()},
$S:6}
A.dH.prototype={
bw(a,b){if(self.setTimeout!=null)self.setTimeout(A.cC(new A.dI(this,b),0),a)
else throw A.e(A.df("`setTimeout()` not found."))}}
A.dI.prototype={
$0(){this.b.$0()},
$S:0}
A.cl.prototype={}
A.dN.prototype={
$1(a){return this.a.$2(0,a)},
$S:12}
A.dO.prototype={
$2(a,b){this.a.$2(1,new A.b0(a,t.l.a(b)))},
$S:13}
A.dR.prototype={
$2(a,b){this.a(A.A(a),b)},
$S:14}
A.S.prototype={
i(a){return A.p(this.a)},
$io:1,
ga0(){return this.b}}
A.cZ.prototype={
$0(){this.c.a(null)
this.b.bH(null)},
$S:0}
A.au.prototype={
ci(a){var s
if((this.c&15)!==6)return!0
s=this.b.b
return s.au(s,t.bG.a(this.d),a.a,t.y,t.K)},
ca(a){var s,r=this,q=r.e,p=null,o=t.z,n=t.K,m=a.a,l=r.b.b
if(t.Q.b(q))p=l.bT(l,q,m,a.b,o,n,t.l)
else p=l.au(l,t.v.a(q),m,o,n)
try{o=r.$ti.h("2/").a(p)
return o}catch(s){if(t.b7.b(A.X(s))){if((r.c&1)!==0)throw A.e(A.cF("The error handler of Future.then must return a value of the returned future's type","onError"))
throw A.e(A.cF("The error handler of Future.catchError must return a value of the future's type","onError"))}else throw s}}}
A.z.prototype={
aH(a,b,c){var s,r,q,p=this.$ti
p.v(c).h("1/(2)").a(a)
s=$.u
if(s===B.o){if(b!=null&&!t.Q.b(b)&&!t.v.b(b))throw A.e(A.cG(b,"onError",u.c))}else{r=p.c
a=s.b3(s,c.h("@<0/>").v(r).h("1(2)").a(a),c.h("0/"),r)
if(b!=null)b=A.iO(b,s)}q=new A.z(s,c.h("z<0>"))
r=b==null?1:3
this.ad(new A.au(q,r,a,b,p.h("@<1>").v(c).h("au<1,2>")))
return q},
cn(a,b){return this.aH(a,null,b)},
b7(a,b,c){var s,r=this.$ti
r.v(c).h("1/(2)").a(a)
s=new A.z($.u,c.h("z<0>"))
this.ad(new A.au(s,19,a,b,r.h("@<1>").v(c).h("au<1,2>")))
return s},
bU(a){this.a=this.a&1|16
this.c=a},
a2(a){this.a=a.a&30|this.a&1
this.c=a.c},
ad(a){var s,r=this,q=r.a
if(q<=3){a.a=t.F.a(r.c)
r.c=a}else{if((q&4)!==0){s=t._.a(r.c)
if((s.a&24)===0){s.ad(a)
return}r.a2(s)}q=r.b
q.Z(q,new A.dp(r,a))}},
aZ(a){var s,r,q,p,o,n,m=this,l={}
l.a=a
if(a==null)return
s=m.a
if(s<=3){r=t.F.a(m.c)
m.c=a
if(r!=null){q=a.a
for(p=a;q!=null;p=q,q=o)o=q.a
p.a=r}}else{if((s&4)!==0){n=t._.a(m.c)
if((n.a&24)===0){n.aZ(a)
return}m.a2(n)}l.a=m.a4(a)
s=m.b
s.Z(s,new A.du(l,m))}},
Y(){var s=t.F.a(this.c)
this.c=null
return this.a4(s)},
a4(a){var s,r,q
for(s=a,r=null;s!=null;r=s,s=q){q=s.a
s.a=r}return r},
bH(a){var s,r=this,q=r.$ti
q.h("1/").a(a)
if(q.h("ac<1>").b(a))A.ds(a,r,!0)
else{s=r.Y()
q.c.a(a)
r.a=8
r.c=a
A.av(r,s)}},
aT(a){var s,r=this
r.$ti.c.a(a)
s=r.Y()
r.a=8
r.c=a
A.av(r,s)},
bI(a){var s=this.Y()
this.a2(a)
A.av(this,s)},
ag(a){var s=this.Y()
this.bU(a)
A.av(this,s)},
bC(a){var s=this.$ti
s.h("1/").a(a)
if(s.h("ac<1>").b(a)){this.aR(a)
return}this.bD(a)},
bD(a){var s,r=this
r.$ti.c.a(a)
r.a^=2
s=r.b
s.Z(s,new A.dr(r,a))},
aR(a){A.ds(this.$ti.h("ac<1>").a(a),this,!1)
return},
aQ(a){var s
this.a^=2
s=this.b
s.Z(s,new A.dq(this,a))},
$iac:1}
A.dp.prototype={
$0(){A.av(this.a,this.b)},
$S:0}
A.du.prototype={
$0(){A.av(this.b,this.a.a)},
$S:0}
A.dt.prototype={
$0(){A.ds(this.a.a,this.b,!0)},
$S:0}
A.dr.prototype={
$0(){this.a.aT(this.b)},
$S:0}
A.dq.prototype={
$0(){this.a.ag(this.b)},
$S:0}
A.dx.prototype={
$0(){var s,r,q,p,o,n,m,l,k=this,j=null
try{q=k.a.a
p=q.b.b
j=p.av(p,t.bd.a(q.d),t.z)}catch(o){s=A.X(o)
r=A.aC(o)
if(k.c&&t.n.a(k.b.a.c).a===s){q=k.a
q.c=t.n.a(k.b.a.c)}else{q=s
p=r
if(p==null)p=A.e8(q)
n=k.a
n.c=new A.S(q,p)
q=n}q.b=!0
return}if(j instanceof A.z&&(j.a&24)!==0){if((j.a&16)!==0){q=k.a
q.c=t.n.a(j.c)
q.b=!0}return}if(j instanceof A.z){m=k.b.a
l=new A.z(m.b,m.$ti)
j.aH(new A.dy(l,m),new A.dz(l),t.H)
q=k.a
q.c=l
q.b=!1}},
$S:0}
A.dy.prototype={
$1(a){this.a.bI(this.b)},
$S:5}
A.dz.prototype={
$2(a,b){A.bG(a)
t.l.a(b)
this.a.ag(new A.S(a,b))},
$S:15}
A.dw.prototype={
$0(){var s,r,q,p,o,n,m,l,k
try{q=this.a
p=q.a
o=p.$ti
n=o.c
m=n.a(this.b)
l=p.b.b
q.c=l.au(l,o.h("2/(1)").a(p.d),m,o.h("2/"),n)}catch(k){s=A.X(k)
r=A.aC(k)
q=s
p=r
if(p==null)p=A.e8(q)
o=this.a
o.c=new A.S(q,p)
o.b=!0}},
$S:0}
A.dv.prototype={
$0(){var s,r,q,p,o,n,m,l=this
try{s=t.n.a(l.a.a.c)
p=l.b
if(p.a.ci(s)&&p.a.e!=null){p.c=p.a.ca(s)
p.b=!1}}catch(o){r=A.X(o)
q=A.aC(o)
p=t.n.a(l.a.a.c)
if(p.a===r){n=l.b
n.c=p
p=n}else{p=r
n=q
if(n==null)n=A.e8(p)
m=l.b
m.c=new A.S(p,n)
p=m}p.b=!0}},
$S:0}
A.cm.prototype={}
A.cw.prototype={}
A.dg.prototype={
cm(a){var s,r,q,p,o=this
t.M.a(a)
try{q=o.av(o,a,t.H)
return q}catch(p){s=A.X(p)
r=A.aC(p)
o.am(o,s,r)}},
ba(a,b){return new A.di(this,this.b2(this,b.h("0()").a(a),b),b)},
c_(a){return new A.dh(this,this.b2(this,t.M.a(a),t.H))},
am(a,b,c){var s,r,q,p,o,n,m,l
t.l.a(c)
s=null
if(s==null){A.iP(b,c)
return}r=s.gaI()
q=r.gcv()
p=$.u
try{$.u=q
s.c9(r,r.gar(),a,b,c)
$.u=p}catch(m){o=A.X(m)
n=A.aC(m)
$.u=p
l=b===o?c:n
q.am(r,o,l)}},
av(a,b,c){var s,r,q
c.h("0()").a(b)
r=$.u
if(r===a)return b.$0()
s=r
$.u=a
try{r=b.$0()
return r}finally{$.u=s}q=null.gaI()
return null.cw(q,q.gar(),a,b)},
au(a,b,c,d,e){var s,r,q
d.h("@<0>").v(e).h("1(2)").a(b)
e.a(c)
r=$.u
if(r===a)return b.$1(c)
s=r
$.u=a
try{r=b.$1(c)
return r}finally{$.u=s}q=null.gaI()
return null.c9(q,q.gar(),a,b,c)},
bT(a,b,c,d,e,f,g){var s,r,q
e.h("@<0>").v(f).v(g).h("1(2,3)").a(b)
f.a(c)
g.a(d)
r=$.u
if(r===a)return b.$2(c,d)
s=r
$.u=a
try{r=b.$2(c,d)
return r}finally{$.u=s}q=null.gaI()
return null.cz(q,q.gar(),a,b,c,d)},
b2(a,b,c){c.h("0()").a(b)
return b},
b3(a,b,c,d){c.h("@<0>").v(d).h("1(2)").a(b)
return b},
b1(a,b,c,d,e){c.h("@<0>").v(d).v(e).h("1(2,3)").a(b)
return b},
Z(a,b){A.iQ(a,t.M.a(b))
return},
aU(a,b,c){t.M.a(c)
return A.fe(b,B.o!==a?a.ba(c,t.H):c)}}
A.di.prototype={
$0(){var s=this.a
return s.av(s,this.b,this.c)},
$S(){return this.c.h("0()")}}
A.dh.prototype={
$0(){return this.a.cm(this.b)},
$S:0}
A.dQ.prototype={
$0(){A.hp(this.a,this.b)},
$S:0}
A.bu.prototype={
gu(a){var s=this,r=new A.aw(s,s.r,s.$ti.h("aw<1>"))
r.c=s.e
return r},
gk(a){return this.a},
gC(a){return this.a===0},
gS(a){return this.a!==0},
c1(a,b){var s,r
if(b!=="__proto__"){s=this.b
if(s==null)return!1
return t.g.a(s[b])!=null}else{r=this.bL(b)
return r}},
bL(a){var s=this.d
if(s==null)return!1
return this.ak(s[B.d.gA(a)&1073741823],a)>=0},
m(a,b){var s,r,q=this
q.$ti.c.a(b)
if(typeof b=="string"&&b!=="__proto__"){s=q.b
return q.aS(s==null?q.b=A.ep():s,b)}else if(typeof b=="number"&&(b&1073741823)===b){r=q.c
return q.aS(r==null?q.c=A.ep():r,b)}else return q.bx(b)},
bx(a){var s,r,q,p=this
p.$ti.c.a(a)
s=p.d
if(s==null)s=p.d=A.ep()
r=J.a1(a)&1073741823
q=s[r]
if(q==null)s[r]=[p.af(a)]
else{if(p.ak(q,a)>=0)return!1
q.push(p.af(a))}return!0},
cl(a,b){var s=this
if(typeof b=="string"&&b!=="__proto__")return s.b4(s.b,b)
else if(typeof b=="number"&&(b&1073741823)===b)return s.b4(s.c,b)
else return s.bR(b)},
bR(a){var s,r,q,p,o=this.d
if(o==null)return!1
s=J.a1(a)&1073741823
r=o[s]
q=this.ak(r,a)
if(q<0)return!1
p=r.splice(q,1)[0]
if(0===r.length)delete o[s]
this.b8(p)
return!0},
aS(a,b){this.$ti.c.a(b)
if(t.g.a(a[b])!=null)return!1
a[b]=this.af(b)
return!0},
b4(a,b){var s
if(a==null)return!1
s=t.g.a(a[b])
if(s==null)return!1
this.b8(s)
delete a[b]
return!0},
ao(){this.r=this.r+1&1073741823},
af(a){var s,r=this,q=new A.ct(r.$ti.c.a(a))
if(r.e==null)r.e=r.f=q
else{s=r.f
s.toString
q.c=s
r.f=s.b=q}++r.a
r.ao()
return q},
b8(a){var s=this,r=a.c,q=a.b
if(r==null)s.e=q
else r.b=q
if(q==null)s.f=r
else q.c=r;--s.a
s.ao()},
ak(a,b){var s,r
if(a==null)return-1
s=a.length
for(r=0;r<s;++r)if(J.Y(a[r].a,b))return r
return-1}}
A.ct.prototype={}
A.aw.prototype={
gt(){var s=this.d
return s==null?this.$ti.c.a(s):s},
n(){var s=this,r=s.c,q=s.a
if(s.b!==q.r)throw A.e(A.a4(q))
else if(r==null){s.d=null
return!1}else{s.d=s.$ti.h("1?").a(r.a)
s.c=r.b
return!0}},
$iF:1}
A.j.prototype={
gu(a){return new A.a6(a,this.gk(a),A.aD(a).h("a6<j.E>"))},
K(a,b){return this.p(a,b)},
gC(a){return this.gk(a)===0},
gS(a){return!this.gC(a)},
a6(a,b){return new A.a3(a,A.aD(a).h("@<j.E>").v(b).h("a3<1,2>"))},
bb(a,b,c,d){var s,r,q=A.aD(a)
q.h("j.E?").a(d)
s=d==null?q.h("j.E").a(d):d
A.f9(b,c,this.gk(a))
for(r=b;r<c;++r)this.j(a,r,s)},
i(a){return A.ee(a,"[","]")}}
A.G.prototype={
L(a,b){var s,r,q,p=A.N(this)
p.h("~(G.K,G.V)").a(b)
for(s=this.gW(),s=s.gu(s),p=p.h("G.V");s.n();){r=s.gt()
q=this.p(0,r)
b.$2(r,q==null?p.a(q):q)}},
gk(a){var s=this.gW()
return s.gk(s)},
gC(a){var s=this.gW()
return s.gC(s)},
i(a){return A.ej(this)},
$ia_:1}
A.d5.prototype={
$2(a,b){var s,r=this.a
if(!r.a)this.b.a+=", "
r.a=!1
r=this.b
s=A.p(a)
r.a=(r.a+=s)+": "
s=A.p(b)
r.a+=s},
$S:7}
A.aQ.prototype={
gC(a){return this.a===0},
gS(a){return this.a!==0},
a_(a,b){var s,r
this.$ti.h("d<1>").a(b)
for(s=b.length,r=0;r<b.length;b.length===s||(0,A.a0)(b),++r)this.m(0,b[r])},
i(a){return A.ee(this,"{","}")},
K(a,b){var s,r,q,p=this
A.f8(b,"index")
s=A.hW(p,p.r,p.$ti.c)
for(r=b;s.n();){if(r===0){q=s.d
return q==null?s.$ti.c.a(q):q}--r}throw A.e(A.eb(b,b-r,p,"index"))},
$ih:1,
$id:1,
$ieo:1}
A.bz.prototype={}
A.cr.prototype={
p(a,b){var s,r=this.b
if(r==null)return this.c.p(0,b)
else if(typeof b!="string")return null
else{s=r[b]
return typeof s=="undefined"?this.bQ(b):s}},
gk(a){return this.b==null?this.c.a:this.a3().length},
gC(a){return this.gk(0)===0},
gW(){if(this.b==null){var s=this.c
return new A.ar(s,A.N(s).h("ar<1>"))}return new A.cs(this)},
L(a,b){var s,r,q,p,o=this
t.cQ.a(b)
if(o.b==null)return o.c.L(0,b)
s=o.a3()
for(r=0;r<s.length;++r){q=s[r]
p=o.b[q]
if(typeof p=="undefined"){p=A.dP(o.a[q])
o.b[q]=p}b.$2(q,p)
if(s!==o.c)throw A.e(A.a4(o))}},
a3(){var s=t.O.a(this.c)
if(s==null)s=this.c=A.i(Object.keys(this.a),t.s)
return s},
bQ(a){var s
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
s=A.dP(this.a[a])
return this.b[a]=s}}
A.cs.prototype={
gk(a){return this.a.gk(0)},
K(a,b){var s=this.a
if(s.b==null)s=s.gW().K(0,b)
else{s=s.a3()
if(!(b<s.length))return A.a(s,b)
s=s[b]}return s},
gu(a){var s=this.a
if(s.b==null){s=s.gW()
s=s.gu(s)}else{s=s.a3()
s=new J.a2(s,s.length,A.K(s).h("a2<1>"))}return s}}
A.bR.prototype={}
A.bT.prototype={}
A.b9.prototype={
i(a){var s=A.bU(this.a)
return(this.b!=null?"Converting object to an encodable object failed:":"Converting object did not return an encodable object:")+" "+s}}
A.c_.prototype={
i(a){return"Cyclic error in JSON stringify"}}
A.d0.prototype={
c2(a,b){var s=A.iM(a,this.gc3().a)
return s},
aA(a,b){var s=A.hV(a,this.gc4().b,null)
return s},
gc4(){return B.ab},
gc3(){return B.aa}}
A.d2.prototype={}
A.d1.prototype={}
A.dC.prototype={
bl(a){var s,r,q,p,o,n,m=a.length
for(s=this.c,r=0,q=0;q<m;++q){p=a.charCodeAt(q)
if(p>92){if(p>=55296){o=p&64512
if(o===55296){n=q+1
n=!(n<m&&(a.charCodeAt(n)&64512)===56320)}else n=!1
if(!n)if(o===56320){o=q-1
o=!(o>=0&&(a.charCodeAt(o)&64512)===55296)}else o=!1
else o=!0
if(o){if(q>r)s.a+=B.d.O(a,r,q)
r=q+1
o=A.C(92)
s.a+=o
o=A.C(117)
s.a+=o
o=A.C(100)
s.a+=o
o=p>>>8&15
o=A.C(o<10?48+o:87+o)
s.a+=o
o=p>>>4&15
o=A.C(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.C(o<10?48+o:87+o)
s.a+=o}}continue}if(p<32){if(q>r)s.a+=B.d.O(a,r,q)
r=q+1
o=A.C(92)
s.a+=o
switch(p){case 8:o=A.C(98)
s.a+=o
break
case 9:o=A.C(116)
s.a+=o
break
case 10:o=A.C(110)
s.a+=o
break
case 12:o=A.C(102)
s.a+=o
break
case 13:o=A.C(114)
s.a+=o
break
default:o=A.C(117)
s.a+=o
o=A.C(48)
s.a=(s.a+=o)+o
o=p>>>4&15
o=A.C(o<10?48+o:87+o)
s.a+=o
o=p&15
o=A.C(o<10?48+o:87+o)
s.a+=o
break}}else if(p===34||p===92){if(q>r)s.a+=B.d.O(a,r,q)
r=q+1
o=A.C(92)
s.a+=o
o=A.C(p)
s.a+=o}}if(r===0)s.a+=a
else if(r<m)s.a+=B.d.O(a,r,m)},
ae(a){var s,r,q,p
for(s=this.a,r=s.length,q=0;q<r;++q){p=s[q]
if(a==null?p==null:a===p)throw A.e(new A.c_(a,null))}B.b.m(s,a)},
ab(a){var s,r,q,p,o=this
if(o.bk(a))return
o.ae(a)
try{s=o.b.$1(a)
if(!o.bk(s)){q=A.f3(a,null,o.gaX())
throw A.e(q)}q=o.a
if(0>=q.length)return A.a(q,-1)
q.pop()}catch(p){r=A.X(p)
q=A.f3(a,r,o.gaX())
throw A.e(q)}},
bk(a){var s,r,q=this
if(typeof a=="number"){if(!isFinite(a))return!1
q.c.a+=B.p.i(a)
return!0}else if(a===!0){q.c.a+="true"
return!0}else if(a===!1){q.c.a+="false"
return!0}else if(a==null){q.c.a+="null"
return!0}else if(typeof a=="string"){s=q.c
s.a+='"'
q.bl(a)
s.a+='"'
return!0}else if(t.j.b(a)){q.ae(a)
q.cq(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return!0}else if(t.h.b(a)){q.ae(a)
r=q.cr(a)
s=q.a
if(0>=s.length)return A.a(s,-1)
s.pop()
return r}else return!1},
cq(a){var s,r,q=this.c
q.a+="["
s=J.aB(a)
if(s.gS(a)){this.ab(s.p(a,0))
for(r=1;r<s.gk(a);++r){q.a+=","
this.ab(s.p(a,r))}}q.a+="]"},
cr(a){var s,r,q,p,o,n,m=this,l={}
if(a.gC(a)){m.c.a+="{}"
return!0}s=a.gk(a)*2
r=A.d4(s,null,t.X)
q=l.a=0
l.b=!0
a.L(0,new A.dD(l,r))
if(!l.b)return!1
p=m.c
p.a+="{"
for(o='"';q<s;q+=2,o=',"'){p.a+=o
m.bl(A.V(r[q]))
p.a+='":'
n=q+1
if(!(n<s))return A.a(r,n)
m.ab(r[n])}p.a+="}"
return!0}}
A.dD.prototype={
$2(a,b){var s,r
if(typeof a!="string")this.a.b=!1
s=this.b
r=this.a
B.b.j(s,r.a++,a)
B.b.j(s,r.a++,b)},
$S:7}
A.dB.prototype={
gaX(){var s=this.c.a
return s.charCodeAt(0)==0?s:s}}
A.ao.prototype={
E(a,b){if(b==null)return!1
return b instanceof A.ao},
gA(a){return B.a.gA(0)},
U(a,b){t.d.a(b)
return 0},
i(a){return"0:00:00."+B.d.ck(B.a.i(0),6,"0")},
$iT:1}
A.cn.prototype={
i(a){return this.ah()},
$icX:1}
A.o.prototype={
ga0(){return A.hD(this)}}
A.bN.prototype={
i(a){var s=this.a
if(s!=null)return"Assertion failed: "+A.bU(s)
return"Assertion failed"}}
A.a7.prototype={}
A.Z.prototype={
gaj(){return"Invalid argument"+(!this.a?"(s)":"")},
gai(){return""},
i(a){var s=this,r=s.c,q=r==null?"":" ("+r+")",p=s.d,o=p==null?"":": "+p,n=s.gaj()+q+o
if(!s.a)return n
return n+s.gai()+": "+A.bU(s.gaE())},
gaE(){return this.b}}
A.aP.prototype={
gaE(){return A.fu(this.b)},
gaj(){return"RangeError"},
gai(){var s,r=this.e,q=this.f
if(r==null)s=q!=null?": Not less than or equal to "+A.p(q):""
else if(q==null)s=": Not greater than or equal to "+A.p(r)
else if(q>r)s=": Not in inclusive range "+A.p(r)+".."+A.p(q)
else s=q<r?": Valid value range is empty":": Only valid value is "+A.p(r)
return s}}
A.bV.prototype={
gaE(){return A.A(this.b)},
gaj(){return"RangeError"},
gai(){if(A.A(this.b)<0)return": index must not be negative"
var s=this.f
if(s===0)return": no indices are valid"
return": index should be less than "+s},
gk(a){return this.f}}
A.bq.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.ch.prototype={
i(a){return"UnimplementedError: "+this.a}}
A.cb.prototype={
i(a){return"Bad state: "+this.a}}
A.bS.prototype={
i(a){var s=this.a
if(s==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.bU(s)+"."}}
A.c7.prototype={
i(a){return"Out of Memory"},
ga0(){return null},
$io:1}
A.bp.prototype={
i(a){return"Stack Overflow"},
ga0(){return null},
$io:1}
A.dn.prototype={
i(a){return"Exception: "+this.a}}
A.cY.prototype={
i(a){var s=this.a,r=""!==s?"FormatException: "+s:"FormatException",q=this.b
if(typeof q=="string"){if(q.length>78)q=B.d.O(q,0,75)+"..."
return r+"\n"+q}else return r}}
A.d.prototype={
a6(a,b){return A.he(this,A.N(this).h("d.E"),b)},
gk(a){var s,r=this.gu(this)
for(s=0;r.n();)++s
return s},
gC(a){return!this.gu(this).n()},
gS(a){return!this.gC(this)},
K(a,b){var s,r
A.f8(b,"index")
s=this.gu(this)
for(r=b;s.n();){if(r===0)return s.gt();--r}throw A.e(A.eb(b,b-r,this,"index"))},
i(a){return A.hu(this,"(",")")}}
A.ag.prototype={
i(a){return"MapEntry("+A.p(this.a)+": "+A.p(this.b)+")"}}
A.y.prototype={
gA(a){return A.l.prototype.gA.call(this,0)},
i(a){return"null"}}
A.l.prototype={$il:1,
E(a,b){return this===b},
gA(a){return A.bm(this)},
i(a){return"Instance of '"+A.c9(this)+"'"},
gB(a){return A.j8(this)},
toString(){return this.i(this)}}
A.cz.prototype={
i(a){return""},
$iah:1}
A.cd.prototype={
gR(){var s,r=this.b
if(r==null)r=$.el.$0()
s=r-this.a
if($.e7()===1000)return s
return B.a.q(s,1000)},
aM(){var s=this,r=s.b
if(r!=null){s.a=s.a+($.el.$0()-r)
s.b=null}}}
A.at.prototype={
gk(a){return this.a.length},
i(a){var s=this.a
return s.charCodeAt(0)==0?s:s},
$ihK:1}
A.cq.prototype={
M(a){if(a<=0||a>4294967296)throw A.e(A.f7(u.g+a))
return Math.random()*a>>>0},
aG(){return Math.random()},
$iem:1}
A.cv.prototype={
bu(a){var s,r,q,p,o,n,m,l=this,k=4294967296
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
l.H()
l.H()
l.H()
l.H()},
H(){var s=this,r=s.a,q=4294901760*r,p=q>>>0,o=55905*r,n=o>>>0,m=n+p+s.b
r=m>>>0
s.a=r
s.b=B.a.q(o-n+(q-p)+(m-r),4294967296)>>>0},
M(a){var s,r,q,p=this
if(a<=0||a>4294967296)throw A.e(A.f7(u.g+a))
s=a-1
if((a&s)>>>0===0){p.H()
return(p.a&s)>>>0}do{p.H()
r=p.a
q=r%a}while(r-q+a>=4294967296)
return q},
aG(){var s,r=this
r.H()
s=r.a
r.H()
return((s&67108863)*134217728+(r.a&134217727))/9007199254740992},
$iem:1}
A.J.prototype={
ah(){return"PieceType."+this.b}}
A.bl.prototype={
ah(){return"PieceColor."+this.b}}
A.v.prototype={
gc5(){var s=B.P.p(0,this.a)
s.toString
if(this.b===B.c)s=s.toUpperCase()
return s},
E(a,b){if(b==null)return!1
return b instanceof A.v&&b.a===this.a&&b.b===this.b},
gA(a){return A.f4(this.a,this.b,B.G)}}
A.Q.prototype={
gbi(){var s,r,q,p=this.a,o="abcdefgh"[B.a.F(p,8)]
p=B.a.q(p,8)
s=this.b
r="abcdefgh"[B.a.F(s,8)]
s=B.a.q(s,8)
q=this.d
q=q==null?"":new A.v(q,B.e).gc5()
return o+(p+1)+(r+(s+1))+q},
E(a,b){if(b==null)return!1
return b instanceof A.Q&&b.a===this.a&&b.b===this.b&&b.d==this.d},
gA(a){return A.f4(this.a,this.b,this.d)},
i(a){return this.gbi()}}
A.aZ.prototype={
a7(){var s=this,r=A.bd(s.a,t.w),q=s.b,p=A.bd(s.c,t.y),o=A.bd(s.d,t.S),n=s.r,m=s.w
return A.eX(r,s.f,p,s.e,n,s.x,m,o,q)},
gG(){var s,r,q,p,o,n=this,m=n.y
if(m==null){if(n.f)m=n.bB()
else{m=A.i([],t.r)
for(s=n.b_(),r=s.length,q=0;q<s.length;s.length===r||(0,A.a0)(s),++q){p=s[q]
o=n.a7()
o.a1(p)
if(!o.cf(n.b))m.push(p)}}m=n.y=m}return m},
bB(){var s,r,q,p=this.b_(),o=A.i([],t.r)
for(s=p.length,r=0;r<p.length;p.length===s||(0,A.a0)(p),++r){q=p[r]
if(q.c!=null)o.push(q)}return o.length!==0?o:p},
gcj(){return this.f&&this.gG().length!==0&&B.b.gV(this.gG()).c!=null},
be(a){var s=this.a,r=A.K(s)
return new A.a9(s,r.h("q(1)").a(new A.cV(a)),r.h("a9<1>")).gk(0)},
cf(a){var s,r,q
if(this.f)return!1
s=B.b.cc(this.a,new A.v(B.j,a))
r=s<0?null:s
if(r!=null)q=this.bc(r,a===B.c?B.e:B.c)
else q=!1
return q},
bc(a,b){var s,r,q,p,o,n,m,l,k,j,i=B.a.F(a,8),h=B.a.q(a,8),g=new A.cT(this),f=new A.cU(b),e=h+(b===B.c?-1:1)
if(f.$2(g.$2(i-1,e),B.n)||f.$2(g.$2(i+1,e),B.n))return!0
for(s=0;s<8;++s){r=B.C[s]
if(f.$2(g.$2(i+r[0],h+r[1]),B.m))return!0}for(s=0;s<8;++s){r=B.q[s]
if(f.$2(g.$2(i+r[0],h+r[1]),B.j))return!0}for(e=this.a,q=e.length,s=0;s<8;++s){r=B.q[s]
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
if(p!==B.k)p=p===(o?B.l:B.h)
else p=!0}else p=!1
if(p)return!0
break}n+=p
l+=m}}return!1},
a1(a){var s,r,q,p,o,n,m,l,k,j,i=this,h=null,g=i.a,f=a.a,e=g.length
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
if(e!=null)e=new A.v(e,s.b)
else e=s
B.b.j(g,a.b,e)
B.b.j(g,f,h)}if(a.e){e=B.a.F(a.b,8)
B.b.j(g,B.a.q(f,8)*8+e,h)}g=s.a
if(g===B.j){k=s.b===B.c?0:2
e=i.c
B.b.j(e,k+1,!1)
B.b.j(e,k,!1)}for(e=i.d,s=a.b,q=i.c,k=0;k<4;++k){if(!(k<e.length))return A.a(e,k)
p=e[k]
j=(k<2?0:7)*8+p
if(f===j||s===j)B.b.j(q,k,!1)}g=g===B.n
i.r=g&&Math.abs(B.a.q(s,8)-B.a.q(f,8))===2?B.a.q(f+s,2):h
i.w=g||a.c!=null?0:i.w+1
g=i.b
if(g===B.e)++i.x
i.b=g===B.c?B.e:B.c
i.y=null},
b_(){var s,r,q,p,o,n,m,l,k,j,i,h=this,g=A.i([],t.r),f=h.b,e=new A.cR()
for(s=h.a,r=!h.f,q=0;q<64;++q){if(!(q<s.length))return A.a(s,q)
p=s[q]
if(p==null||p.b!==f)continue
o=B.a.F(q,8)
n=B.a.q(q,8)
m=new A.cQ(h,f,g,q)
l=new A.cS(h,o,n,e,m)
switch(p.a.a){case 0:for(k=0;k<8;++k){j=B.q[k]
if(e.$2(o+j[0],n+j[1])){i=j[0]
m.$1((n+j[1])*8+(o+i))}}if(r)h.bz(q,g)
break
case 4:for(k=0;k<8;++k){j=B.C[k]
if(e.$2(o+j[0],n+j[1])){i=j[0]
m.$1((n+j[1])*8+(o+i))}}break
case 2:l.$1(B.aq)
break
case 3:l.$1(B.aw)
break
case 1:l.$1(B.q)
break
case 5:h.bA(q,p,g)
break}}return g},
bA(a,b,c){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e
t.G.a(c)
s=B.a.F(a,8)
r=B.a.q(a,8)
q=b.b
p=q===B.c
o=p?1:-1
n=p?1:6
m=new A.cO(this,p?7:0,c,a)
l=(r+o)*8
k=l+s
j=this.a
if(!(k>=0&&k<j.length))return A.a(j,k)
if(j[k]==null){m.$1(k)
if(r===n){i=(r+2*o)*8+s
if(!(i>=0&&i<j.length))return A.a(j,i)
i=j[i]==null}else i=!1
if(i)m.$1((r+2*o)*8+s)}for(h=0;h<2;++h){g=s+B.r[h]
if(g<0||g>7)continue
f=l+g
if(!(f>=0&&f<j.length))return A.a(j,f)
e=j[f]
if(e!=null&&e.b!==q)m.$2$captured(f,e)
else if(f===this.r)m.$3$captured$ep(f,new A.v(B.n,p?B.e:B.c),!0)}},
bz(a9,b0){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8=this
t.G.a(b0)
s=a8.b
r=s===B.c
q=r?0:7
if(B.a.q(a9,8)!==q)return
p=r?B.e:B.c
o=new A.v(B.h,s)
for(s=a8.e,n=t.t,m=a8.a,l=q*8,k=a8.d,j=a8.c,i=0;i<2;++i){h=B.ax[i]
g=r?0:2
f=g+(h?0:1)
if(!(f<j.length))return A.a(j,f)
if(!j[f])continue
if(!(f<k.length))return A.a(k,f)
e=l+k[f]
if(!(e>=0&&e<m.length))return A.a(m,e)
if(!J.Y(m[e],o))continue
d=l+(h?6:2)
c=l+(h?5:3)
for(b=Math.min(a9,d),g=Math.max(a9,d),a=[A.i([b,g],n),A.i([Math.min(e,c),Math.max(e,c)],n)],a0=a.length,a1=m.length,a2=!0,a3=0;a3<a0;++a3){a4=a[a3]
a5=a4.length
if(0>=a5)return A.a(a4,0)
a6=a4[0]
if(1>=a5)return A.a(a4,1)
for(;a6<=a4[1];++a6){a5=!1
if(a6!==a9)if(a6!==e){if(!(a6>=0&&a6<a1))return A.a(m,a6)
a5=m[a6]!=null}if(a5)a2=!1}}if(!a2)continue
for(;;){if(!(b<=g)){a7=!0
break}if(a8.bc(b,p)){a7=!1
break}++b}if(!a7)continue
B.b.m(b0,new A.Q(a9,s?e:d,null,null,!1,!0,h))}},
gbg(){var s,r=this,q=r.r!=null&&B.b.bZ(r.gG(),new A.cW()),p=r.bE(),o=r.b===B.c?"w":"b",n=r.bG()
if(q){s=r.r
s.toString
s="abcdefgh"[B.a.F(s,8)]+(B.a.q(s,8)+1)}else s="-"
return p+" "+o+" "+n+" "+s},
bE(){var s,r,q,p,o,n,m,l=new A.at("")
for(s=this.a,r=7;r>=0;--r){for(q=r*8,p=0,o=0;o<8;++o){n=q+o
if(!(n>=0&&n<s.length))return A.a(s,n)
m=s[n]
if(m==null)++p
else{if(p>0)l.a+=""+p
n=B.P.p(0,m.a)
n.toString
if(m.b===B.c)n=n.toUpperCase()
l.a+=n
p=0}}if(p>0)l.a+=""+p
if(r>0)l.a+="/"}s=l.a
return s.charCodeAt(0)==0?s:s},
bG(){var s=new A.cP(this),r=A.p(s.$2(0,"K"))+A.p(s.$2(1,"Q"))+A.p(s.$2(2,"k"))+A.p(s.$2(3,"q"))
return r.length===0?"-":r}}
A.cV.prototype={
$1(a){t.w.a(a)
return a!=null&&a.b===this.a},
$S:16}
A.cT.prototype={
$2(a,b){var s,r
if(a<0||a>7||b<0||b>7)s=null
else{s=this.a.a
r=b*8+a
if(!(r>=0&&r<s.length))return A.a(s,r)
r=s[r]
s=r}return s},
$S:17}
A.cU.prototype={
$2(a,b){return a!=null&&a.b===this.a&&a.a===b},
$S:18}
A.cR.prototype={
$2(a,b){return a>=0&&a<8&&b>=0&&b<8},
$S:19}
A.cQ.prototype={
$1(a){var s,r=this,q=r.a.a
if(!(a>=0&&a<q.length))return A.a(q,a)
s=q[a]
if(s==null||s.b!==r.b)B.b.m(r.c,new A.Q(r.d,a,s,null,!1,!1,!1))},
$S:20}
A.cS.prototype={
$1(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
t.I.a(a)
for(s=a.length,r=h.d,q=h.a.a,p=h.e,o=h.b,n=h.c,m=0;m<s;++m){l=a[m]
k=o+l[0]
j=n+l[1]
while(r.$2(k,j)){i=j*8+k
p.$1(i)
if(!(i>=0&&i<q.length))return A.a(q,i)
if(q[i]!=null)break
k+=l[0]
j+=l[1]}}},
$S:21}
A.cO.prototype={
$3$captured$ep(a,b,c){var s,r,q,p,o,n=this
if(B.a.q(a,8)===n.b){s=n.a.f?B.ao:B.am
r=s.length
q=n.c
p=n.d
o=0
for(;o<r;++o)B.b.m(q,new A.Q(p,a,b,s[o],!1,!1,!1))}else B.b.m(n.c,new A.Q(n.d,a,b,null,c,!1,!1))},
$1(a){return this.$3$captured$ep(a,null,!1)},
$2$captured(a,b){return this.$3$captured$ep(a,b,!1)},
$S:22}
A.cW.prototype={
$1(a){return t.C.a(a).e},
$S:1}
A.cP.prototype={
$2(a,b){var s,r=this.a,q=r.c
if(!(a<q.length))return A.a(q,a)
if(!q[a])return""
if(!r.e)return b
r=r.d
if(!(a<r.length))return A.a(r,a)
r=r[a]
if(!(r>=0&&r<8))return A.a("ABCDEFGH",r)
s="ABCDEFGH"[r]
return a<2?s:s.toLowerCase()},
$S:23}
A.cD.prototype={
a9(a,b,c,d,e,f){return this.c6(a,b,t.f.a(c),d,e,f)},
c6(b7,b8,b9,c0,c1,c2){var s=0,r=A.eB(t.J),q,p=this,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6
var $async$a9=A.eC(function(c4,c5){if(c4===1)return A.ev(c5,r)
for(;;)switch(s){case 0:b6=b7.gG()
if(b6.length===0){q=null
s=1
break}p.e=A.fF()
p.d=0
i=new A.cd()
$.e7()
i.aM()
p.b=i
i=A.A(Math.min(B.p.bh(b8.x*c2.e),4000))
p.c=i
if(c1!=null&&c1<i)p.c=A.A(Math.max(50,c1))
i=p.f
if(i.a>0){i.b=i.c=i.d=i.e=i.f=null
i.a=0
i.ao()}h=A.i([],t.s)
for(g=b9.length,f=0;f<b9.length;b9.length===g||(0,A.a0)(b9),++f){e=b9[f]
if(e!==b7&&e.f)h.push(e.gbg())}i.a_(0,h)
if(b6.length===1){q=new A.aI(B.b.gV(b6),A.eS(b7),0,1)
s=1
break}i=b8.z
d=i>0&&p.a.aG()<i
i=t.C
h=t.S
g=A.bc(i,h)
for(c=b6.length,b=p.a,a=b8.y,a0=2*a+1,a1=a===0,f=0;f<b6.length;b6.length===c||(0,A.a0)(b6),++f){a2=b6[f]
g.j(0,a2,a1?0:b.M(a0)-a)}o=g
a3=A.bd(b6,i)
B.b.bp(a3,b)
a4=A.bc(i,h)
a5=B.a.c0(b8.w,1,12)
n=1
g=t.r
c=t.H
a6=null
a7=0
a8=0
case 3:a=n
if(typeof a!=="number"){q=a.bm()
s=1
break}if(!(a<=a5)){s=4
break}a9={}
a9.a=null
m=-32e3
b0=A.bc(i,h)
l=!1
b1=0
case 5:if(!(b1<a3.length)){s=7
break}k=a3[b1]
j=null
try{a=i.a(k)
a0=b7.a7()
a0.a1(a)
a=n
if(typeof a!=="number"){q=a.T()
s=1
break}a=p.aP(a0,a-1,-32e3,J.bK(m),1)
a0=J.D(o,k)
a0.toString
j=-a+a0}catch(c3){if(A.X(c3) instanceof A.cA){l=!0
s=7
break}else throw c3}b0.j(0,k,j)
a=j
a0=m
if(typeof a!=="number"){q=a.N()
s=1
break}if(typeof a0!=="number"){q=A.bJ(a0)
s=1
break}if(a>a0){m=j
a9.a=k}s=8
return A.eu(A.f_(B.x,c),$async$a9)
case 8:if(p.e.$0()){q=null
s=1
break}a=n
if(typeof a!=="number"){q=a.N()
s=1
break}if(a>1&&p.b.gR()>p.c){l=!0
s=7
break}case 6:++b1
s=5
break
case 7:if(p.e.$0()){q=null
s=1
break}if(l){if(a9.a!=null)i=a6==null||b0.az(a6)
else i=!1
if(i){a6=a9.a
a7=m
a8=n}s=4
break}a6=a9.a
if(a6==null){b3=B.b.gV(a3)
a9.a=b3
a6=b3}a7=m
a8=n
a=A.i([a6],g)
a0=A.K(a3)
B.b.a_(a,new A.a9(a3,a0.h("q(1)").a(new A.cE(a9)),a0.h("a9<1>")))
if(J.eP(m)>29e3){a4=b0
a3=a
s=4
break}if(p.b.gR()>p.c*0.55){a4=b0
a3=a
s=4
break}a0=n
if(typeof a0!=="number"){q=a0.ac()
s=1
break}n=a0+1
a4=b0
a3=a
s=3
break
case 4:b4=a6==null?B.b.gV(a3):a6
if(d&&a4.a!==0){i=A.i([],g)
for(h=new A.aq(a4,a4.$ti.h("aq<1,2>")).gu(0),g=a7-250;h.n();){b5=h.d
c=b5.a
if(!c.E(0,b4)&&b5.b>=g)i.push(c)}h=i.length
if(h!==0){h=b.M(h)
if(!(h>=0&&h<i.length)){q=A.a(i,h)
s=1
break}b4=i[h]}}q=new A.aI(b4,a7,a8,p.d)
s=1
break
case 1:return A.ew(q,r)}})
return A.ex($async$a9,r)},
aP(a,b,c,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this
c=A.A(c)
if((++d.d&1023)===0){n=d.b
n===$&&A.B()
n=n.gR()
m=d.c
m===$&&A.B()
m=n>m*1.25
n=m}else n=!1
if(n)throw A.e(new A.cA())
s=a.gG()
if(J.bM(s)===0)return 3e4-a1
if(a.w>=100)return 0
if(b<=0)if(!a.gcj()||b<-8)return A.eS(a)
r=a.gbg()
n=d.f
if(n.c1(0,r))return 0
n.m(0,r)
q=-32e3
try{for(m=A.hb(a,s),l=m.length,k=t.C,j=b-1,i=-a0,h=a1+1,g=0;g<m.length;m.length===l||(0,A.a0)(m),++g){p=m[g]
f=k.a(p)
e=a.a7()
e.a1(f)
o=-d.aP(e,j,i,J.bK(c),h)
f=o
e=q
if(typeof f!=="number")return f.N()
if(typeof e!=="number")return A.bJ(e)
if(f>e)q=o
f=o
e=c
if(typeof f!=="number")return f.N()
if(typeof e!=="number")return A.bJ(e)
if(f>e)c=o
f=c
if(typeof f!=="number")return f.ct()
if(f>=a0)break}}finally{n.cl(0,r)}return q}}
A.cE.prototype={
$1(a){return!t.C.a(a).E(0,this.a.a)},
$S:1}
A.cA.prototype={}
A.E.prototype={}
A.ai.prototype={
ah(){return"ThinkTime."+this.b}}
A.aI.prototype={}
A.aR.prototype={}
A.cH.prototype={
a8(a,b,c,d,e){return this.c7(a,b,t.f.a(c),d,e)},
c7(c6,c7,c8,c9,d0){var s=0,r=A.eB(t.J),q,p=2,o=[],n=this,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5
var $async$a8=A.eC(function(d1,d2){if(d1===1){o.push(d2)
s=p}for(;;)A:switch(s){case 0:c4={}
if(c6.f){a0=n.b
if(a0==null)a0=n.b=new A.cD(n.a,A.fF(),A.hA(t.N))
q=a0.a9(c6,c7,c8,null,c9,d0)
s=1
break}a1=c6.gG()
if(a1.length===0){q=null
s=1
break}n.CW=A.fI()
a0=c7.z
a2=a0>0&&n.a.aG()<a0
n.as=A.fb(c6)
for(a0=c8.length,a3=0;a3<c8.length;c8.length===a0||(0,A.a0)(c8),++a3){a4=c8[a3]
if(a4===c6||n.as.cy>900)continue
a5=A.fb(a4)
a6=n.as
a7=a6.CW
a8=a6.cy
a9=a5.x
a7.$flags&2&&A.c(a7)
if(!(a8>=0&&a8<2048)){q=A.a(a7,a8)
s=1
break A}a7[a8]=a9
a9=a6.cx
a7=a5.y
a9.$flags&2&&A.c(a9)
a9[a8]=a7
a6.cy=a8+1}a0=new A.cd()
$.e7()
a0.aM()
n.at=a0
a0=B.p.bh(c7.x*d0.e)
n.ax=a0
if(c9!=null&&c9<a0)n.ax=A.A(Math.max(50,c9))
n.ay=c7.Q
n.ch=0
B.i.bb(n.w,0,272,0)
for(a0=n.x,a6=a0.$flags|0,b0=0;b0<8192;++b0){a7=B.a.l(a0[b0],3)
a6&2&&A.c(a0)
a0[b0]=a7}b1=n.as.aJ(0)
a0=t.t
m=A.i([],a0)
for(b0=0;b0<b1;++b0){a6=n.as
a7=a6.db
if(!(b0<34816)){q=A.a(a7,b0)
s=1
break A}b2=a7[b0]
if(a6.bd(b2)){n.as.X(b2)
J.eQ(m,b2)}}a6=t.S
a7=A.bc(a6,a6)
for(a8=m,a9=a8.length,b3=n.a,b4=c7.y,b5=2*b4,b6=b5+1,b7=b4===0,a3=0;a3<a8.length;a8.length===a9||(0,A.a0)(a8),++a3){b2=a8[a3]
a7.j(0,b2,b7?0:b3.M(b6)-b4)}l=a7
m=n.bW(m)
k=null
j=0
i=0
b8=A.bc(a6,a6)
h=1
a7=c7.w
a8=t.H
b4=b4<=0
case 3:a9=h
if(typeof a9!=="number"){q=a9.bm()
s=1
break}if(!(a9<=a7)){s=4
break}b9={}
b9.a=null
g=-32e3
f=A.bc(a6,a6)
e=!1
p=6
d=0
case 9:a9=d
b6=J.bM(m)
if(typeof a9!=="number"){q=a9.cu()
s=1
break}if(!(a9<b6)){s=10
break}c=J.D(m,d)
n.an(c)
b=null
if(!b4||J.Y(d,0)){a9=h
if(typeof a9!=="number"){q=a9.T()
s=1
break}b6=g
if(typeof b6!=="number"){q=b6.T()
s=1
break}b=-n.I(a9-1,-32e3,-(b6-b5),1,!0)}else{a9=h
if(typeof a9!=="number"){q=a9.T()
s=1
break}b=-n.I(a9-1,J.bK(g)-1,J.bK(g),1,!0)
a9=b
b6=g
if(typeof a9!=="number"){q=a9.N()
s=1
break}if(typeof b6!=="number"){q=A.bJ(b6)
s=1
break}if(a9>b6){a9=h
if(typeof a9!=="number"){q=a9.T()
s=1
break}b=-n.I(a9-1,-32e3,J.bK(g),1,!0)}}n.as.X(c)
a9=b
b6=J.D(l,c)
b6.toString
if(typeof a9!=="number"){q=a9.ac()
s=1
break}b=a9+b6
J.eO(f,c,b)
a9=b
b6=g
if(typeof a9!=="number"){q=a9.N()
s=1
break}if(typeof b6!=="number"){q=A.bJ(b6)
s=1
break}if(a9>b6){g=b
b9.a=c}if(J.Y(d,0))e=!0
s=11
return A.eu(A.f_(B.x,a8),$async$a8)
case 11:if(n.CW.$0()){q=null
s=1
break}a9=h
if(typeof a9!=="number"){q=a9.N()
s=1
break}if(a9>1&&n.at.gR()>n.ax)throw A.e(new A.aR())
a9=d
if(typeof a9!=="number"){q=a9.ac()
s=1
break}d=a9+1
s=9
break
case 10:p=2
s=8
break
case 6:p=5
c5=o.pop()
if(A.X(c5) instanceof A.aR){for(a6=n.z,a7=n.Q;a8=n.as.z,a8>0;){a=a8-1
a8=B.b.p(a7,a)
a9=n.as
if(a8)a9.bj()
else a9.X(B.b.p(a6,a))}a6=b9.a
if(a6!=null)a7=k==null||e
else a7=!1
if(a7){k=a6
j=g
i=h}if(k==null)k=J.eR(m)
s=4
break}else throw c5
s=8
break
case 5:s=2
break
case 8:if(n.CW.$0()){q=null
s=1
break}c1=b9.a
if(c1==null)c1=b9.a=J.eR(m)
k=c1
j=g
i=h
b8=f
a9=A.i([c1],a0)
b6=m
b7=A.K(b6)
B.b.a_(a9,new A.a9(b6,b7.h("q(1)").a(new A.cL(b9)),b7.h("a9<1>")))
m=a9
if(J.eP(g)>29e3){s=4
break}if(n.at.gR()>n.ax*0.55){s=4
break}a9=h
if(typeof a9!=="number"){q=a9.ac()
s=1
break}h=a9+1
s=3
break
case 4:a6=k
a6.toString
c4.a=a6
if(a2&&b8.a!==0){a0=A.i([],a0)
for(a6=new A.aq(b8,A.N(b8).h("aq<1,2>")).gu(0);a6.n();){c2=a6.d
a7=c2.a
if(a7!==c4.a){a8=c2.b
a9=j
if(typeof a9!=="number"){q=a9.T()
s=1
break A}a9=a8>=a9-250
a8=a9}else a8=!1
if(a8)a0.push(a7)}a6=a0.length
if(a6!==0){a6=b3.M(a6)
if(!(a6>=0&&a6<a0.length)){q=A.a(a0,a6)
s=1
break}c4.a=a0[a6]}}c3=(B.a.l(c4.a,15)&2)!==0?B.b.aC(a1,new A.cM(c4)):B.b.aC(a1,new A.cN(c4))
q=new A.aI(c3,j,i,n.ch)
s=1
break
case 1:return A.ew(q,r)
case 2:return A.ev(o.at(-1),r)}})
return A.ex($async$a8,r)},
bW(a){var s,r,q,p=this
t.c.a(a)
s=p.as
s===$&&A.B()
r=s.x&524287
q=p.c[r]===s.y?p.d[r]:0
s=A.bd(a,t.S)
B.b.bq(s,new A.cJ(new A.cK(p,q)))
return s},
an(a){var s,r=this.as
r===$&&A.B()
s=r.z
if(!r.bd(a))return!1
B.b.j(this.z,s,a)
B.b.j(this.Q,s,!1)
return!0},
I(b4,b5,b6,b7,b8){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=this
if((++b3.ch&2047)===0){s=b3.at
s===$&&A.B()
s=s.gR()
r=b3.ax
r===$&&A.B()
s=s>r||b3.CW.$0()}else s=!1
if(s)throw A.e(new A.aR())
s=b3.as
s===$&&A.B()
q=b6-b5>1
if(s.w>=100||s.cg())return 0
if(b7>=128)return A.cI(s)
p=-3e4+b7
if(b5<p)b5=p
o=3e4-b7-1
if(b6>o)b6=o
if(b5>=b6)return b5
r=s.d
n=s.e
if(!(n<2))return A.a(r,n)
m=s.aw(r[n],n^1)
if(m)++b4
if(b4<=0){r=b3.ay
r===$&&A.B()
return r?b3.b0(b5,b6,b7,0):A.cI(s)}l=s.x&524287
r=b3.c
if(r[l]===s.y&&b3.r[l]!==0){k=b3.d[l]
if(!q&&b3.f[l]>=b4){j=b3.e[l]
if(j>29e3)j-=b7
if(j<-29e3)j+=b7
i=b3.r[l]
n=!0
if(i!==1)if(!(i===2&&j>=b6))n=i===3&&j<=b5
if(n)return j}}else k=0
if(!q&&!m){h=A.cI(s)
if(b4<=3&&h-120*b4>=b6)return h
if(b8&&b4>=3&&h>=b6&&s.cb(s.e)){g=b4>=6?3:2
B.b.j(b3.Q,s.z,!0)
f=s.z
s.bf()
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
if(e>=0){n=$.H()
e&=7
c=s.x=(c^n.x[e])>>>0
e=s.y=(b^n.y[e])>>>0
n=c}else{e=b
n=c}s.r=-1
s.w=d+1
s.e^=1
d=$.H()
c=d.z
c===$&&A.B()
s.x=(n^c)>>>0
d=d.Q
d===$&&A.B()
s.y=(e^d)>>>0;++s.z
d=-b6
d=b3.I(b4-1-g,d,d+1,b7+1,!1)
s.bj()
if(-d>=b6)return b6}}a=b7*256
a0=s.aJ(a)
b3.b5(a,a0,k,b7)
for(n=b4-1,e=b7+1,d=b4>=3,c=!m,b=-b6,f=a,a1=b5,a2=0,a3=-32e3,a4=0;f<a0;++f){a5=b3.aY(f,a0)
a6=s.a5(a5)===0&&(B.a.l(a5,12)&7)===0
if(!b3.an(a5))continue;++a4
if(a4===1)a7=-b3.I(n,b,-a1,e,!0)
else{if(d&&a4>3&&a6&&c){a8=a4>10?2:1
if(q)--a8}else a8=0
a9=-a1
b0=a9-1
a7=-b3.I(n-a8,b0,a9,e,!0)
if(a7>a1&&a8>0)a7=-b3.I(n,b0,a9,e,!0)
if(a7>a1&&a7<b6)a7=-b3.I(n,b,a9,e,!0)}s.X(a5)
if(a7>a3){a3=a7
a2=a5}if(a7>a1){if(a7>=b6){if(a6){b1=b7*2
n=b3.w
if(!(b1<272))return A.a(n,b1)
e=n[b1]
if(e!==a5){d=b1+1
n.$flags&2&&A.c(n)
if(!(d<272))return A.a(n,d)
n[d]=e
n[b1]=a5}n=b3.x
e=(s.e*64+(a5&63))*64+(B.a.l(a5,6)&63)
if(!(e<8192))return A.a(n,e)
d=n[e]
n.$flags&2&&A.c(n)
n[e]=d+b4*b4}break}a1=a7}}if(a4===0)return m?p:0
b2=a3>29e3?a3+b7:a3
if(b2<-29e3)b2-=b7
s=s.y
r.$flags&2&&A.c(r)
r[l]=s
s=b3.d
s.$flags&2&&A.c(s)
s[l]=a2
s=b3.e
s.$flags&2&&A.c(s)
s[l]=b2
s=b3.f
s.$flags&2&&A.c(s)
s[l]=b4
s=b3.r
if(a3>=b6)r=2
else r=a3>b5?1:3
s.$flags&2&&A.c(s)
s[l]=r
return a3},
b0(a,b,c,d){var s,r,q,p,o,n,m,l,k,j,i,h=this
if((++h.ch&2047)===0){s=h.at
s===$&&A.B()
s=s.gR()
r=h.ax
r===$&&A.B()
r=s>r
s=r}else s=!1
if(s)throw A.e(new A.aR())
s=h.as
s===$&&A.B()
q=A.cI(s)
if(q>=b)return q
if(q>a)a=q
if(d>10||c>=128)return a
p=c*256
o=s.aK(p,!0)
h.b5(p,o,0,c)
for(r=-b,n=c+1,m=d+1,l=p;l<o;++l){k=h.aY(l,o)
if((B.a.l(k,12)&7)===0){j=s.a5(k)&7
if(!(j<7))return A.a(B.f,j)
j=q+B.f[j]+200<a}else j=!1
if(j)continue
if(!h.an(k))continue
i=-h.b0(r,-a,n,m)
s.X(k)
if(i>=b)return i
if(i>a)a=i}return a},
b5(a,b,a0,a1){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=d.as
c===$&&A.B()
s=a1*2
for(r=d.y,q=r.$flags|0,p=d.x,o=d.w,n=s+1,m=c.db,l=c.a,k=a;k<b;++k){if(!(k<34816))return A.a(m,k)
j=m[k]
if(j===a0)i=1073741824
else{h=c.a5(j)
if(h!==0||(B.a.l(j,12)&7)!==0){g=h&7
if(!(g<7))return A.a(B.f,g)
g=B.f[g]
f=l[j&63]&7
if(!(f<7))return A.a(B.f,f)
f=B.f[f]
e=(B.a.l(j,12)&7)===5?9000:0
i=268435456+g*10-(f/10|0)+e}else{if(!(s<272))return A.a(o,s)
if(j===o[s])i=134217730
else{if(!(n<272))return A.a(o,n)
if(j===o[n])i=134217729
else{g=(c.e*64+(j&63))*64+(B.a.l(j,6)&63)
if(!(g<8192))return A.a(p,g)
i=Math.min(p[g],67108864)}}}}q&2&&A.c(r)
r[k]=i}},
aY(a,b){var s,r,q,p,o,n,m=this.as
m===$&&A.B()
s=m.db
for(r=a+1,m=this.y,q=a;r<b;++r){if(!(r<34816))return A.a(m,r)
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
A.cL.prototype={
$1(a){return A.A(a)!==this.a.a},
$S:24}
A.cM.prototype={
$1(a){t.C.a(a)
return a.f&&a.r===((B.a.l(this.a.a,6)&7)===6)},
$S:1}
A.cN.prototype={
$1(a){var s
t.C.a(a)
s=this.a.a
return a.a===(s&63)&&a.b===(B.a.l(s,6)&63)&&A.hh(a.d)===(B.a.l(s,12)&7)},
$S:1}
A.cK.prototype={
$1(a){var s,r
if(a===this.b)return 16777216
s=this.a.as
s===$&&A.B()
r=s.a5(a)
if(r===0)s=0
else{s=r&7
if(!(s<7))return A.a(B.f,s)
s=1000+B.f[s]}return s},
$S:25}
A.cJ.prototype={
$2(a,b){var s,r
A.A(a)
s=this.a
r=s.$1(A.A(b))
s=s.$1(a)
if(typeof r!=="number")return r.T()
if(typeof s!=="number")return A.bJ(s)
return r-s},
$S:26}
A.dX.prototype={
$1(a){return t.Y.a(a).a===this.a.p(0,"level")},
$S:27}
A.dE.prototype={
bv(){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this
for(s=e.a,r=e.b,q=e.c,p=0;p<64;++p){o=new A.dG(B.a.F(p,8),B.a.q(p,8))
B.b.m(s,o.$1(B.C))
B.b.m(r,o.$1(B.q))
B.b.m(q[0],o.$1(B.ag))
B.b.m(q[1],o.$1(B.ak))}for(s=e.d,r=t.t,q=t.p,n=0;n<8;++n){m=B.ai[n]
l=A.i([],q)
for(p=0;p<64;++p){k=A.i([],r)
j=B.a.F(p,8)+m[0]
i=B.a.q(p,8)+m[1]
for(;;){if(!(j>=0&&j<8&&i>=0&&i<8))break
B.b.m(k,i*8+j)
j+=m[0]
i+=m[1]}B.b.m(l,k)}B.b.m(s,l)}h=new A.cv()
h.bu(20261211)
g=new A.dF(h)
for(s=e.e,r=e.f,f=0;f<1024;++f){B.i.j(s,f,g.$0())
B.i.j(r,f,g.$0())}for(s=e.r,r=e.w,f=0;f<16;++f){B.i.j(s,f,g.$0())
B.i.j(r,f,g.$0())}for(s=e.x,r=e.y,f=0;f<8;++f){B.i.j(s,f,g.$0())
B.i.j(r,f,g.$0())}s=A.A(g.$0())
e.z!==$&&A.fP()
e.z=s
s=A.A(g.$0())
e.Q!==$&&A.fP()
e.Q=s}}
A.dG.prototype={
$1(a){var s,r,q,p,o,n,m,l,k
t.I.a(a)
s=A.i([],t.t)
for(r=a.length,q=this.a,p=this.b,o=0;o<r;++o){n=a[o]
m=n[0]
l=q+m
k=!1
if(l>=0)if(l<8){l=p+n[1]
l=l>=0&&l<8}else l=k
else l=k
if(l)s.push((p+n[1])*8+q+m)}return s},
$S:28}
A.dF.prototype={
$0(){var s=this.a
return(s.M(65536)<<16|s.M(65536))>>>0},
$S:2}
A.db.prototype={
bt(a){var s,r,q,p,o,n,m,l,k,j,i,h=this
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
s=a.r
h.r=s==null?-1:s
h.w=a.w
for(s=h.b,r=a.d,q=r.length,p=s.$flags|0,i=0;i<4;++i){if(!(i<q))return A.a(r,i)
n=r[i]
p&2&&A.c(s)
s[i]=n}r=h.c
B.az.bb(r,0,64,15)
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
r[m]=(r[m]&~B.a.b6(1,i))>>>0}h.bK()},
bK(){var s,r,q,p,o,n,m,l,k=this
for(s=k.a,r=0,q=0,p=0;p<64;++p){o=s[p]
if(o!==0){n=$.H()
m=n.e
l=o*64+p
if(!(l>=0&&l<1024))return A.a(m,l)
r^=m[l]
q^=n.f[l]}}s=$.H()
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
bf(){var s=this,r=s.CW,q=s.cy,p=s.x
r.$flags&2&&A.c(r)
if(!(q>=0&&q<2048))return A.a(r,q)
r[q]=p
p=s.cx
r=s.y
p.$flags&2&&A.c(p)
p[q]=r
s.cy=q+1},
cg(){var s,r,q,p,o=this,n=o.cy,m=Math.max(0,n-o.w)
for(s=n-2,n=o.CW,r=o.x,q=o.cx,p=o.y;s>=m;s-=2){if(!(s>=0&&s<2048))return A.a(n,s)
if(n[s]===r&&q[s]===p)return!0}return!1},
aw(a,b){var s,r,q,p,o,n,m,l,k,j,i=this.a,h=b<<3,g=(h|1)>>>0,f=$.H().c,e=b^1
if(!(e<2))return A.a(f,e)
e=f[e]
if(!(a>=0&&a<e.length))return A.a(e,a)
e=e[a]
f=e.length
s=0
for(;s<f;++s){r=e[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===g)return!0}q=(h|2)>>>0
f=$.H().a
if(!(a<f.length))return A.a(f,a)
f=f[a]
e=f.length
s=0
for(;s<e;++s){r=f[s]
if(!(r>=0&&r<64))return A.a(i,r)
if(i[r]===q)return!0}p=(h|6)>>>0
f=$.H().b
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
h=$.H().d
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
aK(b1,b2){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=a6.a,a8=a6.db,a9=a6.e,b0=a9^1
for(s=!b2,r=a9===0,q=b1,p=0;p<64;++p){o=a7[p]
if(o===0||B.a.l(o,3)!==a9)continue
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
a8[e]=(p|i+m<<6|131072)>>>0}else q=e}h=$.H().c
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
if(a1!==0&&B.a.l(a1,3)===b0)if(b)for(a2=p|a0<<6,f=5;f>=2;--f,q=e){e=q+1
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
case 2:h=$.H().a
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a8.$flags|0
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1===0?s:B.a.l(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}}break
case 6:h=$.H().b
if(!(p<h.length))return A.a(h,p)
h=h[p]
g=h.length
d=a8.$flags|0
a=0
for(;a<g;++a){a0=h[a]
if(!(a0>=0&&a0<64))return A.a(a7,a0)
a1=a7[a0]
if(a1===0?s:B.a.l(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}}if(s)q=a6.bF(p,q)
break
default:a3=n===3?4:0
a4=n===4?4:8
for(a5=a3;a5<a4;++a5){h=$.H().d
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
q=e}}else{if(B.a.l(a1,3)===b0){e=q+1
d&2&&A.c(a8)
if(!(q>=0&&q<34816))return A.a(a8,q)
a8[q]=(p|a0<<6|0)>>>0
q=e}break}}}}}return q},
aJ(a){return this.aK(a,!1)},
bF(a4,a5){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=this,a=b.a,a0=b.e,a1=a0^1,a2=a0===0,a3=a2?0:56
if(a4<a3||a4>a3+7)return a5
s=(a0<<3|4)>>>0
for(r=b.b,q=b.db,p=q.$flags|0,o=0;o<2;++o){n=(a2?0:2)+o
if((b.f&B.a.b6(1,n))>>>0===0)continue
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
if(b.aw(g,a1))f=!1;++g}if(f){c=a5+1
p&2&&A.c(q)
if(!(a5<34816))return A.a(q,a5)
q[a5]=(a4|k<<6|65536)>>>0
a5=c}}return a5},
J(a,b){var s=this,r=s.x,q=$.H(),p=q.e,o=a*64+b
if(!(o>=0&&o<1024))return A.a(p,o)
s.x=(r^p[o])>>>0
s.y=(s.y^q.f[o])>>>0},
a5(a){var s=B.a.l(a,15)
if((s&2)!==0)return 0
return(s&1)!==0?((this.e^1)<<3|1)>>>0:this.a[B.a.l(a,6)&63]},
bd(a0){var s,r,q,p,o,n,m,l,k,j,i=this,h=a0&63,g=B.a.l(a0,6)&63,f=B.a.l(a0,12)&7,e=B.a.l(a0,15),d=i.a,c=d[h],b=i.e,a=i.z
i.bf()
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
i.J(c,h)
i.J(m,o)
d[g]=c
d[n]=m
i.J(c,g)
i.J(m,n)
s=i.d
s.$flags&2&&A.c(s)
if(!(b<2))return A.a(s,b)
s[b]=g
return i.aV(a0,h,g,c,0,e,b)}l=d[g]
if((e&1)!==0){k=g+(b===0?-8:8)
if(!(k>=0&&k<64))return A.a(d,k)
l=d[k]
d.$flags&2&&A.c(d)
d[k]=0
i.J(l,k)}else if(l!==0)i.J(l,g)
s=i.Q
s.$flags&2&&A.c(s)
s[a]=l
i.J(c,h)
d.$flags&2&&A.c(d)
d[h]=0
j=f!==0?(f|b<<3)>>>0:c
d[g]=j
i.J(j,g)
if((c&7)===6){s=i.d
s.$flags&2&&A.c(s)
if(!(b<2))return A.a(s,b)
s[b]=g}return i.aV(a0,h,g,c,l,e,b)},
aV(a,b,c,d,e,f,g){var s,r,q,p,o,n=this,m=n.x,l=$.H(),k=l.r,j=n.f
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
if(n.aw(m[g],j)){n.X(a)
return!1}return!0},
X(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,c=--d.z;--d.cy
s=a&63
r=B.a.l(a,6)&63
q=B.a.l(a,12)
p=B.a.l(a,15)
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
bj(){var s,r=this,q=--r.z;--r.cy
r.e^=1
s=r.at
if(!(q>=0&&q<1024))return A.a(s,q)
r.r=s[q]
r.w=r.ax[q]
r.x=r.ay[q]
r.y=r.ch[q]},
cb(a){var s,r,q,p
for(s=this.a,r=0;r<64;++r){q=s[r]
if(q!==0&&B.a.l(q,3)===a){p=q&7
if(p!==1&&p!==6)return!0}}return!1}}
A.e2.prototype={
$1(a){A.dW(this.a,A.V(A.dM(a).data)).cn(new A.e1(),t.H)},
$S:29}
A.e1.prototype={
$1(a){A.V(a)
return A.dM(v.G.self).postMessage(a)},
$S:30};(function aliases(){var s=J.af.prototype
s.bs=s.i})();(function installTearOffs(){var s=hunkHelpers._static_2,r=hunkHelpers._static_0,q=hunkHelpers._static_1
s(J,"ix","hv",31)
r(A,"iK","hC",2)
q(A,"j_","hR",3)
q(A,"j0","hS",3)
q(A,"j1","hT",3)
r(A,"fH","iU",0)
q(A,"j4","io",4)
r(A,"fF","ha",8)
r(A,"fI","hg",8)})();(function inheritance(){var s=hunkHelpers.mixin,r=hunkHelpers.inherit,q=hunkHelpers.inheritMany
r(A.l,null)
q(A.l,[A.ef,J.bW,A.bo,J.a2,A.d,A.aY,A.o,A.dc,A.a6,A.br,A.I,A.aH,A.ab,A.dd,A.d6,A.b0,A.bA,A.G,A.d3,A.bb,A.ba,A.b4,A.cu,A.ck,A.ce,A.cy,A.U,A.cp,A.cB,A.dH,A.cl,A.S,A.au,A.z,A.cm,A.cw,A.dg,A.aQ,A.ct,A.aw,A.j,A.bR,A.bT,A.dC,A.ao,A.cn,A.c7,A.bp,A.dn,A.cY,A.ag,A.y,A.cz,A.cd,A.at,A.cq,A.cv,A.v,A.Q,A.aZ,A.cD,A.cA,A.E,A.aI,A.aR,A.cH,A.dE,A.db])
q(J.bW,[J.bY,J.b2,J.b6,J.b5,J.b7,J.aK,J.ad])
q(J.b6,[J.af,J.r,A.aN,A.bi])
q(J.af,[J.c8,J.aj,J.ae])
r(J.bX,A.bo)
r(J.d_,J.r)
q(J.aK,[J.aJ,J.b3])
q(A.d,[A.ak,A.h,A.a9,A.cj,A.cx])
q(A.ak,[A.an,A.bF])
r(A.bt,A.an)
r(A.bs,A.bF)
r(A.a3,A.bs)
q(A.o,[A.aL,A.a7,A.bZ,A.ci,A.ca,A.co,A.b9,A.bN,A.Z,A.bq,A.ch,A.cb,A.bS])
q(A.h,[A.as,A.ar,A.aq])
q(A.aH,[A.b_,A.b1])
q(A.ab,[A.bP,A.bQ,A.cg,A.dY,A.e_,A.dk,A.dj,A.dN,A.dy,A.cV,A.cQ,A.cS,A.cO,A.cW,A.cE,A.cL,A.cM,A.cN,A.cK,A.dX,A.dG,A.e2,A.e1])
q(A.bP,[A.d8,A.dl,A.dm,A.dI,A.cZ,A.dp,A.du,A.dt,A.dr,A.dq,A.dx,A.dw,A.dv,A.di,A.dh,A.dQ,A.dF])
r(A.bk,A.a7)
q(A.cg,[A.cc,A.aG])
q(A.G,[A.a5,A.cr])
r(A.b8,A.a5)
q(A.bQ,[A.dZ,A.dO,A.dR,A.dz,A.d5,A.dD,A.cT,A.cU,A.cR,A.cP,A.cJ])
q(A.bi,[A.c0,A.aO])
q(A.aO,[A.bv,A.bx])
r(A.bw,A.bv)
r(A.bg,A.bw)
r(A.by,A.bx)
r(A.bh,A.by)
q(A.bg,[A.c1,A.c2])
q(A.bh,[A.c3,A.be,A.bf,A.c4,A.c5,A.bj,A.c6])
r(A.bB,A.co)
r(A.bz,A.aQ)
r(A.bu,A.bz)
r(A.cs,A.as)
r(A.c_,A.b9)
r(A.d0,A.bR)
q(A.bT,[A.d2,A.d1])
r(A.dB,A.dC)
q(A.Z,[A.aP,A.bV])
q(A.cn,[A.J,A.bl,A.ai])
s(A.bF,A.j)
s(A.bv,A.j)
s(A.bw,A.I)
s(A.bx,A.j)
s(A.by,A.I)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{b:"int",k:"double",L:"num",n:"String",q:"bool",y:"Null",f:"List",l:"Object",a_:"Map",t:"JSObject"},mangledNames:{},types:["~()","q(Q)","b()","~(~())","@(@)","y(@)","y()","~(l?,l?)","q()","@(@,n)","@(n)","y(~())","~(@)","y(@,ah)","~(b,@)","y(l,ah)","q(v?)","v?(b,b)","q(v?,J)","q(b,b)","~(b)","~(f<f<b>>)","~(b{captured:v?,ep:q})","n(b,n)","q(b)","b(b)","b(b,b)","q(E)","f<b>(f<f<b>>)","y(t)","~(n)","b(@,@)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti")}
A.ic(v.typeUniverse,JSON.parse('{"ae":"af","c8":"af","aj":"af","jv":"aN","bY":{"q":[],"m":[]},"b2":{"y":[],"m":[]},"b6":{"t":[]},"af":{"t":[]},"r":{"f":["1"],"h":["1"],"t":[],"d":["1"]},"bX":{"bo":[]},"d_":{"r":["1"],"f":["1"],"h":["1"],"t":[],"d":["1"]},"a2":{"F":["1"]},"aK":{"k":[],"L":[],"T":["L"]},"aJ":{"k":[],"b":[],"L":[],"T":["L"],"m":[]},"b3":{"k":[],"L":[],"T":["L"],"m":[]},"ad":{"n":[],"T":["n"],"d7":[],"m":[]},"ak":{"d":["2"]},"aY":{"F":["2"]},"an":{"ak":["1","2"],"d":["2"],"d.E":"2"},"bt":{"an":["1","2"],"ak":["1","2"],"h":["2"],"d":["2"],"d.E":"2"},"bs":{"j":["2"],"f":["2"],"ak":["1","2"],"h":["2"],"d":["2"]},"a3":{"bs":["1","2"],"j":["2"],"f":["2"],"ak":["1","2"],"h":["2"],"d":["2"],"j.E":"2","d.E":"2"},"aL":{"o":[]},"h":{"d":["1"]},"as":{"h":["1"],"d":["1"]},"a6":{"F":["1"]},"a9":{"d":["1"],"d.E":"1"},"br":{"F":["1"]},"aH":{"a_":["1","2"]},"b_":{"aH":["1","2"],"a_":["1","2"]},"b1":{"aH":["1","2"],"a_":["1","2"]},"bk":{"a7":[],"o":[]},"bZ":{"o":[]},"ci":{"o":[]},"bA":{"ah":[]},"ab":{"ap":[]},"bP":{"ap":[]},"bQ":{"ap":[]},"cg":{"ap":[]},"cc":{"ap":[]},"aG":{"ap":[]},"ca":{"o":[]},"a5":{"G":["1","2"],"eh":["1","2"],"a_":["1","2"],"G.K":"1","G.V":"2"},"ar":{"h":["1"],"d":["1"],"d.E":"1"},"bb":{"F":["1"]},"aq":{"h":["ag<1,2>"],"d":["ag<1,2>"],"d.E":"ag<1,2>"},"ba":{"F":["ag<1,2>"]},"b8":{"a5":["1","2"],"G":["1","2"],"eh":["1","2"],"a_":["1","2"],"G.K":"1","G.V":"2"},"b4":{"hG":[],"d7":[]},"cu":{"bn":[],"aM":[]},"cj":{"d":["bn"],"d.E":"bn"},"ck":{"F":["bn"]},"ce":{"aM":[]},"cx":{"d":["aM"],"d.E":"aM"},"cy":{"F":["aM"]},"aN":{"t":[],"m":[]},"bi":{"t":[]},"c0":{"t":[],"m":[]},"aO":{"M":["1"],"t":[]},"bg":{"j":["k"],"f":["k"],"M":["k"],"h":["k"],"t":[],"d":["k"],"I":["k"]},"bh":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"]},"c1":{"j":["k"],"f":["k"],"M":["k"],"h":["k"],"t":[],"d":["k"],"I":["k"],"m":[],"j.E":"k"},"c2":{"j":["k"],"f":["k"],"M":["k"],"h":["k"],"t":[],"d":["k"],"I":["k"],"m":[],"j.E":"k"},"c3":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"be":{"ec":[],"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"bf":{"ed":[],"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"c4":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"c5":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"bj":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"c6":{"j":["b"],"f":["b"],"M":["b"],"h":["b"],"t":[],"d":["b"],"I":["b"],"m":[],"j.E":"b"},"co":{"o":[]},"bB":{"a7":[],"o":[]},"S":{"o":[]},"z":{"ac":["1"]},"bu":{"aQ":["1"],"eo":["1"],"h":["1"],"d":["1"]},"aw":{"F":["1"]},"G":{"a_":["1","2"]},"aQ":{"eo":["1"],"h":["1"],"d":["1"]},"bz":{"aQ":["1"],"eo":["1"],"h":["1"],"d":["1"]},"cr":{"G":["n","@"],"a_":["n","@"],"G.K":"n","G.V":"@"},"cs":{"as":["n"],"h":["n"],"d":["n"],"d.E":"n","as.E":"n"},"b9":{"o":[]},"c_":{"o":[]},"k":{"L":[],"T":["L"]},"ao":{"T":["ao"]},"b":{"L":[],"T":["L"]},"f":{"h":["1"],"d":["1"]},"L":{"T":["L"]},"bn":{"aM":[]},"n":{"T":["n"],"d7":[]},"cn":{"cX":[]},"bN":{"o":[]},"a7":{"o":[]},"Z":{"o":[]},"aP":{"o":[]},"bV":{"o":[]},"bq":{"o":[]},"ch":{"o":[]},"cb":{"o":[]},"bS":{"o":[]},"c7":{"o":[]},"bp":{"o":[]},"cz":{"ah":[]},"at":{"hK":[]},"cq":{"em":[]},"cv":{"em":[]},"J":{"cX":[]},"bl":{"cX":[]},"ai":{"cX":[]},"ed":{"f":["b"],"h":["b"],"d":["b"]},"hP":{"f":["b"],"h":["b"],"d":["b"]},"hO":{"f":["b"],"h":["b"],"d":["b"]},"hs":{"f":["b"],"h":["b"],"d":["b"]},"hM":{"f":["b"],"h":["b"],"d":["b"]},"ec":{"f":["b"],"h":["b"],"d":["b"]},"hN":{"f":["b"],"h":["b"],"d":["b"]},"hq":{"f":["k"],"h":["k"],"d":["k"]},"hr":{"f":["k"],"h":["k"],"d":["k"]}}'))
A.ib(v.typeUniverse,JSON.parse('{"bF":2,"aO":1,"bz":1,"bR":2,"bT":2}'))
var u={c:"Error handler must accept one Object or one Object and a StackTrace as arguments, and return a value of the returned future's type",g:"max must be in range 0 < max \u2264 2^32, was "}
var t=(function rtii(){var s=A.aV
return{n:s("S"),C:s("Q"),U:s("T<@>"),d:s("ao"),W:s("h<@>"),Y:s("E"),R:s("o"),Z:s("ap"),a:s("d<@>"),r:s("r<Q>"),V:s("r<aZ>"),B:s("r<f<f<b>>>"),p:s("r<f<b>>"),D:s("r<J>"),s:s("r<n>"),u:s("r<q>"),b:s("r<@>"),t:s("r<b>"),T:s("b2"),m:s("t"),L:s("ae"),E:s("M<@>"),G:s("f<Q>"),f:s("f<aZ>"),I:s("f<f<b>>"),j:s("f<@>"),c:s("f<b>"),e:s("a_<n,@>"),h:s("a_<@,@>"),P:s("y"),K:s("l"),k:s("jw"),q:s("bn"),l:s("ah"),N:s("n"),x:s("ai"),bW:s("m"),b7:s("a7"),cr:s("aj"),_:s("z<@>"),y:s("q"),bG:s("q(l)"),i:s("k"),z:s("@"),bd:s("@()"),v:s("@(l)"),Q:s("@(l,ah)"),S:s("b"),J:s("aI?"),bc:s("ac<y>?"),aQ:s("t?"),O:s("f<@>?"),X:s("l?"),w:s("v?"),aD:s("n?"),F:s("au<@,@>?"),g:s("ct?"),cG:s("q?"),dd:s("k?"),a3:s("b?"),ae:s("L?"),o:s("L"),H:s("~"),M:s("~()"),cQ:s("~(n,@)"),A:s("~(b,@)")}})();(function constants(){var s=hunkHelpers.makeConstList
B.a7=J.bW.prototype
B.b=J.r.prototype
B.a=J.aJ.prototype
B.p=J.aK.prototype
B.d=J.ad.prototype
B.a8=J.ae.prototype
B.a9=J.b6.prototype
B.i=A.be.prototype
B.az=A.bf.prototype
B.Q=J.c8.prototype
B.D=J.aj.prototype
B.x=new A.ao()
B.E=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.R=function() {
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
B.W=function(getTagFallback) {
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
B.S=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.V=function(hooks) {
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
B.U=function(hooks) {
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
B.T=function(hooks) {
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

B.t=new A.d0()
B.X=new A.c7()
B.G=new A.dc()
B.o=new A.dg()
B.H=new A.cq()
B.Y=new A.cz()
B.aa=new A.d1(null)
B.ab=new A.d2(null)
B.r=s([-1,1],t.t)
B.u=s([1,1],t.t)
B.ag=s([B.r,B.u],t.p)
B.aD=new A.ai(0.5,0,"short")
B.aB=new A.ai(1,1,"normal")
B.aC=new A.ai(2.5,2,"long")
B.ah=s([B.aD,B.aB,B.aC],A.aV("r<ai>"))
B.y=s([0,1],t.t)
B.z=s([0,-1],t.t)
B.A=s([1,0],t.t)
B.B=s([-1,0],t.t)
B.v=s([1,-1],t.t)
B.w=s([-1,-1],t.t)
B.ai=s([B.y,B.z,B.A,B.B,B.u,B.r,B.v,B.w],t.p)
B.aj=s([-50,-40,-30,-20,-20,-30,-40,-50,-30,-20,-10,0,0,-10,-20,-30,-30,-10,20,30,30,20,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,30,40,40,30,-10,-30,-30,-10,20,30,30,20,-10,-30,-30,-30,0,0,0,0,-30,-30,-50,-30,-30,-30,-30,-30,-30,-50],t.t)
B.q=s([B.A,B.B,B.y,B.z,B.u,B.v,B.r,B.w],t.p)
B.I=s([-50,-40,-30,-30,-30,-30,-40,-50,-40,-20,0,0,0,0,-20,-40,-30,0,10,15,15,10,0,-30,-30,5,15,20,20,15,5,-30,-30,0,15,20,20,15,0,-30,-30,5,10,15,15,10,5,-30,-40,-20,0,5,5,0,-20,-40,-50,-40,-30,-30,-30,-30,-40,-50],t.t)
B.ak=s([B.w,B.v],t.p)
B.J=s([-20,-10,-10,-5,-5,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,5,5,5,0,-10,-5,0,5,5,5,5,0,-5,0,0,5,5,5,5,0,-5,-10,5,5,5,5,5,0,-10,-10,0,5,0,0,0,0,-10,-20,-10,-10,-5,-5,-10,-10,-20],t.t)
B.a_=new A.E(1,1,200,300,0.45,!1)
B.a5=new A.E(2,2,300,120,0.2,!0)
B.a6=new A.E(3,3,500,70,0.1,!0)
B.Z=new A.E(4,3,1000,25,0,!0)
B.a3=new A.E(5,5,1800,8,0,!0)
B.a0=new A.E(6,6,3000,0,0,!0)
B.a2=new A.E(7,8,4000,0,0,!0)
B.a1=new A.E(8,64,6000,0,0,!0)
B.a4=new A.E(9,64,12e3,0,0,!0)
B.al=s([B.a_,B.a5,B.a6,B.Z,B.a3,B.a0,B.a2,B.a1,B.a4],A.aV("r<E>"))
B.K=s([0,0,0,0,0,0,0,0,50,50,50,50,50,50,50,50,10,10,20,30,30,20,10,10,5,5,10,25,25,10,5,5,0,0,0,20,20,0,0,0,5,-5,-10,0,0,-10,-5,5,5,10,10,-20,-20,10,10,5,0,0,0,0,0,0,0,0],t.t)
B.L=s([0,0,0,0,0,0,0,0,5,10,10,10,10,10,10,5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,-5,0,0,0,0,0,0,-5,0,0,0,5,5,0,0,0],t.t)
B.k=new A.J(1,"queen")
B.h=new A.J(2,"rook")
B.l=new A.J(3,"bishop")
B.m=new A.J(4,"knight")
B.am=s([B.k,B.h,B.l,B.m],t.D)
B.an=s([0,0,0,0,0,0,0,0,80,80,80,80,80,80,80,80,50,50,50,50,50,50,50,50,30,30,30,30,30,30,30,30,15,15,15,15,15,15,15,15,5,5,5,5,5,5,5,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],t.t)
B.j=new A.J(0,"king")
B.ao=s([B.k,B.h,B.l,B.m,B.j],t.D)
B.aQ=s([],t.V)
B.ap=s([],t.s)
B.aq=s([B.A,B.B,B.y,B.z],t.p)
B.ar=s([0,10,20,35,60,100,150,0],t.t)
B.M=s([0,5,10,15,25,40,60,0],t.t)
B.aw=s([B.u,B.v,B.r,B.w],t.p)
B.N=s([-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-30,-40,-40,-50,-50,-40,-40,-30,-20,-30,-30,-40,-40,-30,-30,-20,-10,-20,-20,-20,-20,-20,-20,-10,20,20,0,0,0,0,20,20,20,30,10,0,0,10,30,20],t.t)
B.f=s([0,100,320,330,500,900,0],t.t)
B.ax=s([!0,!1],t.u)
B.ac=s([1,2],t.t)
B.ae=s([2,1],t.t)
B.af=s([2,-1],t.t)
B.ad=s([1,-2],t.t)
B.at=s([-1,-2],t.t)
B.av=s([-2,-1],t.t)
B.au=s([-2,1],t.t)
B.as=s([-1,2],t.t)
B.C=s([B.ac,B.ae,B.af,B.ad,B.at,B.av,B.au,B.as],t.p)
B.O=s([-20,-10,-10,-10,-10,-10,-10,-20,-10,0,0,0,0,0,0,-10,-10,0,5,10,10,5,0,-10,-10,5,5,10,10,5,5,-10,-10,0,10,10,10,10,0,-10,-10,10,10,10,10,10,10,-10,-10,5,0,0,0,0,5,-10,-20,-10,-10,-10,-10,-10,-10,-20],t.t)
B.aA={k:0,q:1,r:2,b:3,n:4,p:5}
B.n=new A.J(5,"pawn")
B.ay=new A.b_(B.aA,[B.j,B.k,B.h,B.l,B.m,B.n],A.aV("b_<n,J>"))
B.P=new A.b1([B.j,"k",B.k,"q",B.h,"r",B.l,"b",B.m,"n",B.n,"p"],A.aV("b1<J,n>"))
B.c=new A.bl(0,"white")
B.e=new A.bl(1,"black")
B.aE=A.W("jo")
B.aF=A.W("jp")
B.aG=A.W("hq")
B.aH=A.W("hr")
B.aI=A.W("hs")
B.aJ=A.W("ec")
B.aK=A.W("ed")
B.aL=A.W("l")
B.aM=A.W("hM")
B.aN=A.W("hN")
B.aO=A.W("hO")
B.aP=A.W("hP")})();(function staticFields(){$.dA=null
$.P=A.i([],A.aV("r<l>"))
$.f5=null
$.d9=0
$.el=A.iK()
$.eV=null
$.eU=null
$.fM=null
$.fE=null
$.fO=null
$.dT=null
$.e0=null
$.eG=null
$.aS=null
$.bH=null
$.bI=null
$.eA=!1
$.u=B.o})();(function lazyInitializers(){var s=hunkHelpers.lazyFinal
s($,"ju","fS",()=>A.dV("_$dart_dartClosure"))
s($,"jt","eL",()=>A.dV("_$dart_dartClosure_dartJSInterop"))
s($,"jL","h2",()=>A.i([new J.bX()],A.aV("r<bo>")))
s($,"jz","fT",()=>A.a8(A.de({
toString:function(){return"$receiver$"}})))
s($,"jA","fU",()=>A.a8(A.de({$method$:null,
toString:function(){return"$receiver$"}})))
s($,"jB","fV",()=>A.a8(A.de(null)))
s($,"jC","fW",()=>A.a8(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"jF","fZ",()=>A.a8(A.de(void 0)))
s($,"jG","h_",()=>A.a8(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(r){return r.message}}()))
s($,"jE","fY",()=>A.a8(A.ff(null)))
s($,"jD","fX",()=>A.a8(function(){try{null.$method$}catch(r){return r.message}}()))
s($,"jI","h1",()=>A.a8(A.ff(void 0)))
s($,"jH","h0",()=>A.a8(function(){try{(void 0).$method$}catch(r){return r.message}}()))
s($,"jJ","eM",()=>A.hQ())
s($,"jK","eN",()=>A.eK(B.aL))
s($,"jx","e7",()=>{A.hE()
return $.d9})
s($,"jq","aX",()=>A.ek(16))
s($,"js","e6",()=>A.ek(16))
s($,"jr","e5",()=>A.ek(16))
s($,"jM","H",()=>A.i4())})();(function nativeSupport(){!function(){var s=function(a){var m={}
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
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.aN,SharedArrayBuffer:A.aN,ArrayBufferView:A.bi,DataView:A.c0,Float32Array:A.c1,Float64Array:A.c2,Int16Array:A.c3,Int32Array:A.be,Int8Array:A.bf,Uint16Array:A.c4,Uint32Array:A.c5,Uint8ClampedArray:A.bj,CanvasPixelArray:A.bj,Uint8Array:A.c6})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.aO.$nativeSuperclassTag="ArrayBufferView"
A.bv.$nativeSuperclassTag="ArrayBufferView"
A.bw.$nativeSuperclassTag="ArrayBufferView"
A.bg.$nativeSuperclassTag="ArrayBufferView"
A.bx.$nativeSuperclassTag="ArrayBufferView"
A.by.$nativeSuperclassTag="ArrayBufferView"
A.bh.$nativeSuperclassTag="ArrayBufferView"})()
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
var s=A.ji
if(typeof dartMainRunner==="function"){dartMainRunner(s,[])}else{s([])}})})()
//# sourceMappingURL=engine_worker.js.map
