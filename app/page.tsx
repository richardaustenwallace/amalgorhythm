
export default function Home() {
  return (
    <main>
      <div className="card">
        <h2>Welcome</h2>
        <p>Create a league & round at <a href="/setup"><b>/setup</b></a>, then share the round link.</p>
      </div>
      <div className="card">
        <h3>Open a Round</h3>
        <form action="/rounds" method="GET">
          <input name="id" placeholder="paste a round id..." />
          <button className="btn" style={{ marginTop: 8 }}>Open</button>
        </form>
      </div>
    </main>
  );
}
