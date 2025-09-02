
"use client";
import { useState } from "react";
import SongSearchInput from "../../components/SongSearchInput";

export default function SubmissionForm({ roundId }: { roundId: string }){
  const [nickname,setNickname]=useState("");
  const [url,setUrl]=useState("");
  const [msg,setMsg]=useState<string|null>(null);
  
  async function submit(e:React.FormEvent){
    e.preventDefault(); setMsg(null);
    const r=await fetch(`/api/rounds/${roundId}/submit`,{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({nickname,url})});
    const j=await r.json();
    if(!r.ok){ setMsg(j.error||"Failed"); return; }
    setMsg("Submitted! Reload to see it under Listen."); setUrl("");
  }
  
  return <form onSubmit={submit}>
    <input placeholder="nickname" value={nickname} onChange={e=>setNickname(e.target.value)} required/>
    <SongSearchInput 
      value={url} 
      onChange={setUrl} 
      placeholder="Search for a song or paste YouTube/Apple Music URL" 
    />
    <button className="btn">Submit</button>
    {msg && <p>{msg}</p>}
  </form>;
}
