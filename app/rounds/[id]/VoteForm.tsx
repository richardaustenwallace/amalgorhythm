
"use client";
import { useState } from "react";

export default function VoteForm({ roundId, submissions }:{ roundId:string; submissions:any[] }){
  const [nickname,setNickname]=useState("");
  const [sel,setSel]=useState<string>("");
  const [msg,setMsg]=useState<string|null>(null);
  async function vote(e:React.FormEvent){ e.preventDefault(); setMsg(null);
    const r=await fetch(`/api/rounds/${roundId}/votes`,{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({nickname,submissionId:sel})});
    const j=await r.json(); if(!r.ok){ setMsg(j.error||"Failed"); return; } setMsg("Voted! (Max 3 per round)"); }
  return <form onSubmit={vote}>
    <input placeholder="nickname" value={nickname} onChange={e=>setNickname(e.target.value)} required/>
    <select value={sel} onChange={e=>setSel(e.target.value)} required><option value="">Choose…</option>{submissions.map((s:any)=><option key={s.id} value={s.id}>{s.title}</option>)}</select>
    <button className="btn">Vote</button>{msg && <p>{msg}</p>}</form>;
}
