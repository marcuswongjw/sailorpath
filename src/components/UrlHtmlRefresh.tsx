/** Replace a server-rendered public view when the URL has filters, without shipping that view as client JS. */
export function UrlHtmlRefresh({
  targetId,
  endpoint,
  keys,
}: {
  targetId: string;
  endpoint: string;
  keys: readonly string[];
}) {
  const config = JSON.stringify({ targetId, endpoint, keys });
  return (
    <script
      dangerouslySetInnerHTML={{
        __html: `(function(){var c=${config};function run(){var p=new URLSearchParams(location.search);if(!c.keys.some(function(k){return p.get(k);}))return;var t=document.getElementById(c.targetId);if(!t)return;fetch(c.endpoint+(c.endpoint.indexOf("?")>=0?"&":"?")+p.toString()).then(function(r){return r.text();}).then(function(html){if(!html)return;var n=new DOMParser().parseFromString(html,"text/html").getElementById(c.targetId);t=document.getElementById(c.targetId);if(n&&t)t.innerHTML=n.innerHTML;}).catch(function(){});}if(document.readyState==="complete")run();else window.addEventListener("load",run);})();`,
      }}
    />
  );
}
