// P007 Отозванный Proxy
// После revoke чтение должно завершиться ошибкой.
if(!(typeof Proxy==="function" && typeof Proxy.revocable==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var r=Proxy.revocable({x:1},{});r.revoke();return r.proxy.x;
