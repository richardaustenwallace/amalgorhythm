
"use client";
import { useEffect, useState } from "react";

export default function Results({ roundId }:{roundId:string}){
  const [rows,setRows]=useState<any[]|null>(null);
  useEffect(()=>{(async()=>{const r=await fetch(`/api/rounds/${roundId}/results`);
    if(r.ok){ const j=await r.json(); setRows(j.results); }})();},[roundId]);
  if(!rows) return <p>Loading…</p>;
  return <ol>{rows.map((r:any)=><li key={r.id}><b>{r.title}</b> — {r.points} point(s)</li>)}</ol>;
}
