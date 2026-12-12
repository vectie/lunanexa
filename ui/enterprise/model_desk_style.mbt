///|
let model_desk_css : String =
  #|.enterprise-root .models-title{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%);white-space:nowrap}
  #|.desk-qr.account-dialog{width:min(27rem,calc(100vw - 2rem));max-height:calc(100dvh - 2rem);overflow:auto}
  #|.desk-qr select{display:block;width:100%;margin-top:.5rem}
  #|.desk-qr [role=img]{text-align:center}
  #|.desk-qr .desk-qr-legacy .connection-value{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:center;gap:.2rem .5rem}
  #|.desk-qr .desk-qr-legacy .connection-value>span{grid-column:1/-1}
  #|.model-desk{min-width:0;--desk-tint:color-mix(in srgb,var(--mint) 9%,var(--panel));font-variant-numeric:tabular-nums}
  #|.desk-tabs,.desk-heading,.desk-client-options,.desk-notice,.desk-more{display:flex;flex-wrap:wrap;gap:.6rem 1rem;align-items:center}
  #|.desk-tabs{border-bottom:1px solid var(--line);gap:.25rem;padding-bottom:.5rem}
  #|.desk-tabs button:last-child{margin-inline-start:auto}
  #|.model-desk .desk-tab,.model-desk .desk-row{appearance:none;background:none;color:var(--muted);border:1px solid transparent;text-align:left;cursor:pointer;min-height:44px;font:inherit}
  #|.model-desk .desk-tab{font-weight:650;padding:.55rem 1rem;border-radius:.55rem}
  #|.model-desk .desk-tab:hover,.model-desk .desk-row:hover{background:var(--panel);color:var(--ink)}
  #|.model-desk .selected{background:var(--desk-tint);color:var(--mint)}
  #|.desk-main{display:grid;grid-template-columns:minmax(14rem,28%) minmax(0,1fr);align-items:start;gap:clamp(1rem,3vw,2.5rem)}
  #|.desk-main.single{grid-template-columns:minmax(0,1fr)}
  #|.desk-list,.connection-sheet,.desk-fields,.desk-keys{display:grid;grid-template-columns:minmax(0,1fr);gap:.7rem;min-width:0}
  #|.desk-list{gap:.3rem;max-height:70vh;overflow:auto;padding:.25rem}
  #|.model-desk .desk-row{display:grid;gap:.4rem;padding:.9rem;border-radius:.65rem;overflow-wrap:anywhere}
  #|.model-desk .desk-row.selected{border-color:color-mix(in srgb,var(--mint) 50%,var(--line))}
  #|.desk-row strong{font-size:1rem;color:var(--ink)}
  #|.desk-row>span{display:flex;justify-content:space-between;flex-wrap:wrap;gap:.25rem .5rem;color:var(--muted);font-size:.83rem}
  #|.desk-ready{color:var(--mint)}
  #|.desk-unready{color:var(--amber)}
  #|.desk-detail{max-width:54rem;min-width:0;overflow-wrap:anywhere}
  #|.desk-heading{padding-block:.5rem 1.25rem;color:var(--muted);font-size:.9rem}
  #|.desk-heading h2,.desk-confirm h2{margin:0;font-size:1.33rem;color:var(--ink);font-weight:680;letter-spacing:-.015em}
  #|.desk-heading [role=status]{margin-inline-start:auto}
  #|.desk-detail :is(.desk-picker,.connection-value,.desk-secret,.desk-project){display:grid;align-items:center;gap:.75rem;grid-template-columns:8rem minmax(0,1fr);min-width:0;margin:0}
  #|.desk-detail .connection-value{grid-template-columns:8rem minmax(0,1fr) auto}
  #|.desk-detail :is(.desk-picker,.connection-value,.desk-secret,.desk-project)>span:first-child{font-size:.92rem;color:var(--muted);font-weight:500}
  #|.desk-detail .connection-value code{font-size:.92rem;overflow-wrap:anywhere;white-space:pre-wrap}
  #|.desk-detail .desk-secret>div>code{flex:1}
  #|.desk-detail select{width:100%;min-width:0;min-height:44px;padding:.5rem .75rem;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:.5rem;font:inherit}
  #|.desk-client-options{font-size:.87rem;color:var(--ink);padding:.65rem .8rem;background:var(--panel);border-radius:.5rem}
  #|.desk-detail .desk-back{display:none}
  #|.desk-detail :is(.desk-help,.desk-deployment){border-top:1px solid var(--line);margin-top:.5rem;padding-top:.65rem}
  #|.desk-detail .desk-help{display:flex;gap:.25rem 1.5rem;align-items:start;flex-wrap:wrap}
  #|.desk-detail .desk-help>details[open]{flex:1 0 100%;min-width:0}
  #|.desk-detail .desk-help>a{width:fit-content;color:var(--mint);padding:.65rem 0;line-height:1.5}
  #|.desk-detail .desk-help>.ln-advanced{margin-block:0;padding-block:0}
  #|.desk-detail .desk-help summary{padding-block:.65rem}
  #|.desk-detail summary{cursor:pointer;min-height:44px;line-height:1.5;padding:.65rem 0;font-weight:600}
  #|.model-desk :is(button,summary,select,a):focus-visible{outline:2px solid var(--mint);outline-offset:2px}
  #|.desk-detail pre{white-space:pre-wrap;overflow-wrap:anywhere}
  #|.desk-detail .desk-probe{display:flex;align-items:center;gap:.75rem;flex-wrap:wrap;margin-top:.65rem}
  #|.desk-detail .desk-probe>span{color:var(--muted);font-size:.88rem}
  #|.desk-last-call{color:var(--muted);font-size:.9rem;margin:.75rem 0 0}
  #|.desk-verification .desk-probe,.desk-verification [role=status]{display:flex;align-items:center;flex-wrap:wrap;gap:.5rem 1rem}
  #|.desk-verification [role=status] p{margin:.75rem 0}
  #|.desk-detail .desk-heading [role=status]:has(.deployment-track){min-width:8rem}
  #|.desk-qr [role=img] svg{width:min(100%,20rem);height:auto}
  #|.desk-notice{padding:.75rem 0;color:var(--amber)}
  #|@media(max-width:820px){.desk-main{display:block}.desk-main.detail .desk-list,.desk-main:not(.detail):not(.single) .desk-detail{display:none}.desk-detail .desk-back{display:inline-flex}.desk-list{max-height:none;padding:.25rem}.desk-heading{padding:.8rem 0}.desk-heading h2{flex-basis:100%}}
  #|@media(max-width:560px){.desk-detail :is(.desk-picker,.desk-secret,.desk-project){grid-template-columns:5.75rem minmax(0,1fr);gap:.4rem}.desk-detail .connection-value{grid-template-columns:5.75rem minmax(0,1fr) auto;gap:.4rem}.desk-project{font-size:.88rem}.desk-tabs .desk-tab{padding:.4rem .65rem}.desk-fields{gap:.45rem}.desk-detail .connection-value code{font-size:.85rem}.desk-detail .desk-secret button{flex-shrink:0}.desk-detail .desk-back{margin-bottom:.5rem}.desk-detail .desk-help{gap:.25rem 1rem}.desk-detail .desk-heading{padding:.5rem 0}}
  #|@media(max-width:360px){.desk-detail .desk-secret{grid-template-columns:minmax(0,1fr);gap:.2rem}}
