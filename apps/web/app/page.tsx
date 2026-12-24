const pillars = [
  { n: "01", title: "Discover", body: "Explore community tokens and follow on-chain activity." },
  { n: "02", title: "Launch", body: "Prepare launches through a transparent, audited flow." },
  { n: "03", title: "Track", body: "Monitor trades, token activity, and account rewards." }
];

export default function HomePage() {
  return (
    <main className="page-shell">
      <header className="topbar">
        <a className="brand" href="/" aria-label="MintOS home"><span className="brand-icon">M</span> MINTOS</a>
        <span className="network-label">SOLANA · DEVNET FOUNDATION</span>
      </header>
      <section className="hero">
        <p className="eyebrow">THE COMMUNITY TOKEN LAUNCHPAD</p>
        <h1>Ideas become<br /><span>on-chain.</span></h1>
        <p className="lead">Discover communities, prepare token launches, and follow the activity powering the next wave of Solana projects.</p>
        <a className="cta" href="#pillars">Explore MintOS <span aria-hidden="true">↗</span></a>
        <p className="phase-note"><span /> Foundation build · Phase 1</p>
      </section>
      <section className="pillars" id="pillars">
        <p className="eyebrow">A CLEARER WAY TO PARTICIPATE</p>
        <h2>Built around the community.</h2>
        <div className="pillar-grid">
          {pillars.map((item) => <article className="pillar" key={item.n}>
            <span className="number">{item.n}</span><h3>{item.title}</h3><p>{item.body}</p>
          </article>)}
        </div>
      </section>
      <footer><span>© {new Date().getFullYear()} MintOS</span><span>Built in Pumpy · Solana ecosystem</span></footer>
    </main>
  );
}
