import { useState, useEffect, useRef, useCallback } from "react";

const CHORD_DATA = {
  "C": { name: "C Major", type: "major", difficulty: "beginner", tip: "Keep your fingers arched — don't let them touch neighboring strings", frets: [0,3,2,0,1,0], fingers: ["","3","2","","1",""], barFret: 0, startFret: 0 },
  "D": { name: "D Major", type: "major", difficulty: "beginner", tip: "Tuck your thumb behind the neck for a clean stretch across three strings", frets: [-1,-1,0,2,3,2], fingers: ["","","","1","3","2"], barFret: 0, startFret: 0 },
  "E": { name: "E Major", type: "major", difficulty: "beginner", tip: "The easiest full chord — all six strings ring out. Great for building confidence", frets: [0,2,2,1,0,0], fingers: ["","2","3","1","",""], barFret: 0, startFret: 0 },
  "G": { name: "G Major", type: "major", difficulty: "beginner", tip: "Let your pinky curl naturally onto the high E — don't force it flat", frets: [3,2,0,0,0,3], fingers: ["2","1","","","","3"], barFret: 0, startFret: 0 },
  "A": { name: "A Major", type: "major", difficulty: "beginner", tip: "Pack three fingers tightly into one fret — angle them slightly for clearance", frets: [-1,0,2,2,2,0], fingers: ["","","1","2","3",""], barFret: 0, startFret: 0 },
  "Am": { name: "A Minor", type: "minor", difficulty: "beginner", tip: "Almost identical to E — train switching between Am and E for speed", frets: [-1,0,2,2,1,0], fingers: ["","","2","3","1",""], barFret: 0, startFret: 0 },
  "Em": { name: "E Minor", type: "minor", difficulty: "beginner", tip: "Only two fingers needed — perfect for fast chord changes as a beginner", frets: [0,2,2,0,0,0], fingers: ["","2","3","","",""], barFret: 0, startFret: 0 },
  "Dm": { name: "D Minor", type: "minor", difficulty: "beginner", tip: "Keep your 1st finger right behind the fret wire for a clean high note", frets: [-1,-1,0,2,3,1], fingers: ["","","","2","3","1"], barFret: 0, startFret: 0 },
  "F": { name: "F Major", type: "major", difficulty: "intermediate", tip: "The first barre chord most people learn. Roll your index slightly onto its side edge", frets: [1,1,2,3,3,1], fingers: ["1","1","2","4","3","1"], barFret: 1, startFret: 0 },
  "Bm": { name: "B Minor", type: "minor", difficulty: "intermediate", tip: "Anchor your index barre at fret 2, then shape an Am with remaining fingers", frets: [-1,2,4,4,3,2], fingers: ["","1","3","4","2","1"], barFret: 2, startFret: 1 },
  "C7": { name: "C7", type: "7th", difficulty: "intermediate", tip: "Adds tension that wants to resolve to F — listen for the pull", frets: [0,3,2,3,1,0], fingers: ["","3","2","4","1",""], barFret: 0, startFret: 0 },
  "G7": { name: "G7", type: "7th", difficulty: "beginner", tip: "One finger move from G major — just shift your pinky to the high E string", frets: [3,2,0,0,0,1], fingers: ["3","2","","","","1"], barFret: 0, startFret: 0 },
  "D7": { name: "D7", type: "7th", difficulty: "beginner", tip: "Open and relaxed shape — great for blues and folk strumming", frets: [-1,-1,0,2,1,2], fingers: ["","","","2","1","3"], barFret: 0, startFret: 0 },
  "A7": { name: "A7", type: "7th", difficulty: "beginner", tip: "Only two fingers — leaves your hand free for hammer-ons and pull-offs", frets: [-1,0,2,0,2,0], fingers: ["","","2","","3",""], barFret: 0, startFret: 0 },
  "E7": { name: "E7", type: "7th", difficulty: "beginner", tip: "Lift one finger from E major — instant bluesy character", frets: [0,2,0,1,0,0], fingers: ["","2","","1","",""], barFret: 0, startFret: 0 },
  "B7": { name: "B7", type: "7th", difficulty: "intermediate", tip: "A wide stretch — practice placing all four fingers simultaneously", frets: [-1,2,1,2,0,2], fingers: ["","2","1","3","","4"], barFret: 0, startFret: 1 },
  "Cadd9": { name: "Cadd9", type: "other", difficulty: "intermediate", tip: "Richer than plain C — the open B and high G strings create a shimmering effect", frets: [-1,3,2,0,3,0], fingers: ["","2","1","","3",""], barFret: 0, startFret: 0 },
  "Dsus2": { name: "Dsus2", type: "other", difficulty: "beginner", tip: "Lift your finger off the high E for an open, dreamy suspended sound", frets: [-1,-1,0,2,3,0], fingers: ["","","","1","2",""], barFret: 0, startFret: 0 },
  "Fsus2": { name: "Fsus2", type: "other", difficulty: "intermediate", tip: "A barred shape on the first two strings — keep your index flat and firm", frets: [-1,-1,3,0,1,1], fingers: ["","","3","","1","1"], barFret: 0, startFret: 0 },
  "Asus4": { name: "Asus4", type: "other", difficulty: "beginner", tip: "Add your pinky to A major — creates tension that resolves beautifully back to A", frets: [-1,0,2,2,3,0], fingers: ["","","1","2","3",""], barFret: 0, startFret: 0 },
};

const SONGS = [
  { title: "Wonderwall", artist: "Oasis", chords: ["Em", "G", "D", "A7"], genre: "rock", bpm: 87 },
  { title: "Let It Be", artist: "The Beatles", chords: ["C", "G", "Am", "F"], genre: "rock", bpm: 71 },
  { title: "Horse With No Name", artist: "America", chords: ["Em", "D"], genre: "folk", bpm: 100 },
  { title: "Knockin' on Heaven's Door", artist: "Bob Dylan", chords: ["G", "D", "Am", "C"], genre: "folk", bpm: 69 },
  { title: "Riptide", artist: "Vance Joy", chords: ["Am", "G", "C", "F"], genre: "pop", bpm: 102 },
  { title: "Stand By Me", artist: "Ben E. King", chords: ["A", "E", "D"], genre: "soul", bpm: 120 },
  { title: "Love Me Do", artist: "The Beatles", chords: ["G", "C", "D"], genre: "rock", bpm: 148 },
  { title: "Hallelujah", artist: "Leonard Cohen", chords: ["C", "Am", "F", "G", "E7"], genre: "folk", bpm: 80 },
  { title: "No Woman, No Cry", artist: "Bob Marley", chords: ["C", "G", "Am", "F"], genre: "reggae", bpm: 80 },
  { title: "Ring of Fire", artist: "Johnny Cash", chords: ["G", "C", "D7"], genre: "country", bpm: 108 },
  { title: "Wish You Were Here", artist: "Pink Floyd", chords: ["Em", "G", "A7", "C", "D"], genre: "rock", bpm: 60 },
  { title: "Hey Joe", artist: "Jimi Hendrix", chords: ["C", "G", "D", "A", "E"], genre: "rock", bpm: 82 },
  { title: "Brown Eyed Girl", artist: "Van Morrison", chords: ["G", "C", "D", "Em"], genre: "rock", bpm: 147 },
  { title: "I'm Yours", artist: "Jason Mraz", chords: ["C", "G", "Am", "F"], genre: "pop", bpm: 76 },
  { title: "Hotel California", artist: "Eagles", chords: ["Am", "E7", "G", "D", "F", "C", "Dm"], genre: "rock", bpm: 74 },
  { title: "Zombie", artist: "The Cranberries", chords: ["Em", "C", "G", "D"], genre: "rock", bpm: 83 },
  { title: "Creep", artist: "Radiohead", chords: ["G", "B7", "C", "Am"], genre: "rock", bpm: 92 },
  { title: "Perfect", artist: "Ed Sheeran", chords: ["G", "Em", "C", "D"], genre: "pop", bpm: 95,
    sections: { Intro: ["G", "Em", "C", "D"], Verse: ["G", "Em", "C", "D"], Chorus: ["Em", "C", "G", "D"] },
    songStructure: ["Intro", "Verse", "Chorus", "Verse", "Chorus"] },
  { title: "The Tourist", artist: "Radiohead", genre: "alternative", bpm: 60, capo: 2,
    sections: { Intro: ["G", "D", "Em", "C"], Verse: ["G", "D", "Em", "C", "G", "D", "Em", "C"], Chorus: ["Am", "C", "G", "D", "Am", "C", "Em", "D"], Bridge: ["C", "G", "Am", "Em", "C", "G", "D", "D"] },
    songStructure: ["Intro", "Verse", "Chorus", "Verse", "Chorus", "Bridge", "Chorus"] },
  { title: "Hotel California", artist: "Eagles", genre: "rock", bpm: 74,
    sections: { Intro: ["Am", "E7", "G", "D", "F", "C", "Dm", "E7"], Verse: ["Am", "E7", "G", "D", "F", "C", "Dm", "E7"], Chorus: ["F", "C", "Dm", "Am", "F", "C", "Dm", "E7"] },
    songStructure: ["Intro", "Verse", "Chorus", "Verse", "Chorus"] },
  { title: "Hallelujah", artist: "Leonard Cohen", genre: "folk", bpm: 80,
    sections: { Verse: ["C", "Am", "C", "Am", "F", "G", "C", "G"], Chorus: ["C", "F", "Am", "F", "G", "E7", "Am", "F", "Am", "G", "C", "G"] },
    songStructure: ["Verse", "Chorus", "Verse", "Chorus", "Verse", "Chorus"] },
];

const CATEGORIES = {
  "All": Object.keys(CHORD_DATA),
  "Major": Object.keys(CHORD_DATA).filter(k => CHORD_DATA[k].type === "major"),
  "Minor": Object.keys(CHORD_DATA).filter(k => CHORD_DATA[k].type === "minor"),
  "7th": Object.keys(CHORD_DATA).filter(k => CHORD_DATA[k].type === "7th"),
  "Other": Object.keys(CHORD_DATA).filter(k => CHORD_DATA[k].type === "other"),
};

const DIFFICULTY_COLORS = { beginner: "#4ee1c0", intermediate: "#fbbf24", advanced: "#ff5c5c" };

const TYPE_COLORS = {
  major: { accent: "#4ee1c0", glow: "#4ee1c020", glowMed: "#4ee1c050", bg: "#4ee1c010" },
  minor: { accent: "#a78bfa", glow: "#a78bfa20", glowMed: "#a78bfa50", bg: "#a78bfa10" },
  "7th": { accent: "#fbbf24", glow: "#fbbf2420", glowMed: "#fbbf2450", bg: "#fbbf2410" },
  other: { accent: "#f472b6", glow: "#f472b620", glowMed: "#f472b650", bg: "#f472b610" },
};

const TIMER_COLOR = "#ff5c5c";
const TIMER_DIM = "#ff5c5c20";

function ChordDiagram({ chord, leftHanded, accentColor, animKey }) {
  const w = 310, h = 380;
  const padL = 52, padR = 38, padT = 52, padB = 28;
  const fretCount = 5;
  const sS = (w - padL - padR) / 5;
  const fS = (h - padT - padB) / fretCount;
  const dotR = 16;
  const minFret = Math.max(0, chord.startFret);
  const stringWidths = [2.8, 2.3, 1.8, 1.4, 1.1, 0.9];

  return (
    <svg width={w} height={h} viewBox={`0 0 ${w} ${h}`} style={{
      overflow: "visible", transform: leftHanded ? "scaleX(-1)" : "none",
    }}>
      <defs>
        <linearGradient id="fretboard" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#1a1612" /><stop offset="100%" stopColor="#0f0d0a" />
        </linearGradient>
        <linearGradient id={`dg-${animKey}`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor={accentColor} /><stop offset="100%" stopColor={accentColor + "cc"} />
        </linearGradient>
        <filter id="ds"><feDropShadow dx="0" dy="1" stdDeviation="2" floodColor="#000" floodOpacity="0.5" /></filter>
        <filter id="dgl"><feGaussianBlur stdDeviation="4" result="b" /><feMerge><feMergeNode in="b" /><feMergeNode in="SourceGraphic" /></feMerge></filter>
        <filter id="sgl"><feGaussianBlur stdDeviation="1" result="b" /><feMerge><feMergeNode in="b" /><feMergeNode in="SourceGraphic" /></feMerge></filter>
      </defs>

      <rect x={padL - 8} y={padT - 2} width={sS * 5 + 16} height={fS * fretCount + 4} rx={4} fill="url(#fretboard)" />

      {Array.from({ length: fretCount + 1 }).map((_, i) => (
        <g key={`f${i}`}>
          <line x1={padL - 4} y1={padT + i * fS} x2={padL + sS * 5 + 4} y2={padT + i * fS} stroke="#2a2420" strokeWidth={1.5} />
          <line x1={padL - 4} y1={padT + i * fS + 0.5} x2={padL + sS * 5 + 4} y2={padT + i * fS + 0.5} stroke="#3d3530" strokeWidth={0.5} />
        </g>
      ))}

      {[2, 4].map(f => {
        if (f >= minFret && f < minFret + fretCount) {
          return <circle key={`fm${f}`} cx={padL + sS * 2.5} cy={padT + (f - minFret + 0.5) * fS} r={4} fill="#1a1714" opacity={0.6} />;
        }
        return null;
      })}

      {minFret === 0 ? (
        <g>
          <rect x={padL - 5} y={padT - 8} width={sS * 5 + 10} height={8} rx={2} fill="#e8e0d4" />
          <rect x={padL - 5} y={padT - 8} width={sS * 5 + 10} height={3} rx={1.5} fill="#f5efe6" />
        </g>
      ) : (
        <text x={padL - 24} y={padT + fS / 2 + 5} fill="#555" fontSize={13} textAnchor="middle" fontFamily="'Outfit', sans-serif" fontWeight="500">{minFret + 1}fr</text>
      )}

      {Array.from({ length: 6 }).map((_, i) => {
        const x = padL + i * sS;
        const isMuted = chord.frets[i] === -1;
        const isPlayed = chord.frets[i] >= 0;
        return (
          <g key={`s${i}`}>
            <line x1={x} y1={padT} x2={x} y2={padT + fretCount * fS} stroke={isMuted ? "#1a1714" : "#8a8078"} strokeWidth={stringWidths[i]} opacity={isMuted ? 0.3 : 0.7} />
            {isPlayed && (
              <line x1={x} y1={padT} x2={x} y2={padT + fretCount * fS} stroke={accentColor} strokeWidth={stringWidths[i] * 0.5} opacity={0.15} filter="url(#sgl)">
                <animate key={animKey} attributeName="opacity" values="0.25;0.08;0.15" dur="0.8s" fill="freeze" />
              </line>
            )}
          </g>
        );
      })}

      {chord.barFret > 0 && (() => {
        const bs = chord.frets.reduce((a, f, i) => { if (f === chord.barFret) a.push(i); return a; }, []);
        if (bs.length >= 2) {
          const cy = padT + (chord.barFret - minFret - 0.5) * fS;
          return (
            <g filter="url(#ds)">
              <rect x={padL + bs[0] * sS - dotR} y={cy - dotR} width={(bs[bs.length-1] - bs[0]) * sS + dotR * 2} height={dotR * 2} rx={dotR} fill={`url(#dg-${animKey})`}>
                <animate key={animKey} attributeName="opacity" values="0;1" dur="0.3s" fill="freeze" />
              </rect>
            </g>
          );
        }
        return null;
      })()}

      {chord.frets.map((fret, i) => {
        if (fret <= 0 || (chord.barFret > 0 && fret === chord.barFret)) return null;
        const cx = padL + i * sS, cy = padT + (fret - minFret - 0.5) * fS, delay = i * 0.04;
        return (
          <g key={`d${i}`} filter="url(#dgl)">
            <circle cx={cx} cy={cy} r={dotR} fill={`url(#dg-${animKey})`} filter="url(#ds)">
              <animate key={animKey} attributeName="r" values={`${dotR + 4};${dotR}`} dur="0.35s" begin={`${delay}s`} fill="freeze" calcMode="spline" keySplines="0.34 1.56 0.64 1" />
              <animate key={animKey + "o"} attributeName="opacity" values="0;1" dur="0.2s" begin={`${delay}s`} fill="freeze" />
            </circle>
            {chord.fingers[i] && (
              <text x={cx} y={cy + 5.5} textAnchor="middle" fill="#000" fontSize={12} fontFamily="'Outfit', sans-serif" fontWeight="700" opacity="0">
                {chord.fingers[i]}
                <animate key={animKey + "t"} attributeName="opacity" values="0;1" dur="0.15s" begin={`${delay + 0.15}s`} fill="freeze" />
              </text>
            )}
          </g>
        );
      })}

      {chord.frets.map((fret, i) => {
        const cx = padL + i * sS, my = padT - 22;
        if (fret === 0) return <circle key={`o${i}`} cx={cx} cy={my} r={7} fill="none" stroke={accentColor} strokeWidth={2} opacity={0.8}><animate key={animKey} attributeName="r" values="10;7" dur="0.3s" fill="freeze" /></circle>;
        if (fret === -1) return <text key={`x${i}`} x={cx} y={my + 5} textAnchor="middle" fill="#333" fontSize={14} fontFamily="'Outfit', sans-serif" fontWeight="600">×</text>;
        return null;
      })}
    </svg>
  );
}

function TimerRing({ seconds, total, isRunning }) {
  const r = 19, circ = 2 * Math.PI * r;
  return (
    <svg width={46} height={46} style={{ position: "absolute", top: -1, left: -1 }}>
      <circle cx={23} cy={23} r={r} fill="none" stroke="#1a1a1a" strokeWidth={2.5} />
      <circle cx={23} cy={23} r={r} fill="none" stroke={TIMER_COLOR} strokeWidth={2.5}
        strokeDasharray={circ} strokeDashoffset={circ * (1 - (total > 0 ? (total - seconds) / total : 0))}
        strokeLinecap="round" transform="rotate(-90 23 23)" style={{ transition: "stroke-dashoffset 0.3s ease" }} />
    </svg>
  );
}

function Toggle({ on, onToggle, color = "#4ee1c0" }) {
  return (
    <button onClick={onToggle} style={{ width: 50, height: 30, borderRadius: 15, border: "none", cursor: "pointer", background: on ? color : "#1a1a1a", position: "relative", transition: "background 0.2s" }}>
      <div style={{ width: 24, height: 24, borderRadius: 12, background: "#fff", position: "absolute", top: 3, left: on ? 23 : 3, transition: "left 0.2s cubic-bezier(0.4, 0, 0.2, 1)", boxShadow: "0 1px 4px rgba(0,0,0,0.5)" }} />
    </button>
  );
}

// Mini chord preview for song cards
function MiniChord({ chordKey }) {
  const tc = TYPE_COLORS[CHORD_DATA[chordKey]?.type || "major"];
  return (
    <span style={{
      display: "inline-block", padding: "3px 8px", borderRadius: 8, fontSize: 11, fontWeight: 600,
      background: tc.bg, color: tc.accent, border: `1px solid ${tc.glow}`,
      fontFamily: "'Outfit', sans-serif",
    }}>{chordKey}</span>
  );
}

export default function ChordApp() {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [playlist, setPlaylist] = useState(["C", "G", "Am", "F"]);
  const [showSettings, setShowSettings] = useState(false);
  const [showSearch, setShowSearch] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");
  const [searchMode, setSearchMode] = useState("Songs");
  const [chordFilter, setChordFilter] = useState("All");
  const [timerEnabled, setTimerEnabled] = useState(false);
  const [timerSeconds, setTimerSeconds] = useState(4);
  const [timerRemaining, setTimerRemaining] = useState(4);
  const [isTimerRunning, setIsTimerRunning] = useState(false);
  const [swipeX, setSwipeX] = useState(0);
  const [isSwiping, setIsSwiping] = useState(false);
  const [leftHanded, setLeftHanded] = useState(false);
  const [animKey, setAnimKey] = useState(0);
  const [isPlaying, setIsPlaying] = useState(false);
  const [playSpeed, setPlaySpeed] = useState(3);
  const [showSpeedDialog, setShowSpeedDialog] = useState(false);
  const [activeSong, setActiveSong] = useState(null);
  const [sectionMap, setSectionMap] = useState([]);
  const playRef = useRef(null);
  const longPressRef = useRef(null);

  const touchStart = useRef(null);
  const containerRef = useRef(null);
  const timerRef = useRef(null);
  const chipRef = useRef(null);

  const currentChord = CHORD_DATA[playlist[currentIndex]];
  const currentKey = playlist[currentIndex];
  const typeColor = TYPE_COLORS[currentChord.type];

  // Current section label from section map
  const currentSection = sectionMap.find(s => currentIndex >= s.start && currentIndex <= s.end)?.name || null;

  const goNext = useCallback(() => {
    if (currentIndex < playlist.length - 1) { setCurrentIndex(i => i + 1); setAnimKey(k => k + 1); if (timerEnabled) setTimerRemaining(timerSeconds); }
    else if (timerEnabled) setIsTimerRunning(false);
  }, [currentIndex, playlist.length, timerEnabled, timerSeconds]);

  const goPrev = useCallback(() => {
    if (currentIndex > 0) { setCurrentIndex(i => i - 1); setAnimKey(k => k + 1); if (timerEnabled) setTimerRemaining(timerSeconds); }
  }, [currentIndex, timerEnabled, timerSeconds]);

  useEffect(() => {
    if (isTimerRunning && timerEnabled) {
      timerRef.current = setInterval(() => { setTimerRemaining(prev => { if (prev <= 1) { goNext(); return timerSeconds; } return prev - 1; }); }, 1000);
    }
    return () => clearInterval(timerRef.current);
  }, [isTimerRunning, timerEnabled, timerSeconds, goNext]);

  const handleTouchStart = (e) => { if (showSettings || showSearch) return; touchStart.current = e.touches[0].clientX; setIsSwiping(true); };
  const handleTouchMove = (e) => { if (!touchStart.current || showSettings || showSearch) return; setSwipeX((e.touches[0].clientX - touchStart.current) * 0.4); };
  const handleTouchEnd = () => { if (!isSwiping) return; if (swipeX < -40) { setIsPlaying(false); goNext(); } else if (swipeX > 40) { setIsPlaying(false); goPrev(); } setSwipeX(0); setIsSwiping(false); touchStart.current = null; };

  useEffect(() => {
    const handler = (e) => { if (showSearch || showSettings) return; if (e.key === "ArrowRight" || e.key === " ") { e.preventDefault(); goNext(); } if (e.key === "ArrowLeft") { e.preventDefault(); goPrev(); } };
    window.addEventListener("keydown", handler);
    return () => window.removeEventListener("keydown", handler);
  }, [goNext, goPrev, showSearch, showSettings]);

  const addToPlaylist = (key) => { if (!playlist.includes(key)) { setPlaylist([...playlist, key]); setActiveSong(null); setSectionMap([]); } };
  const removeFromPlaylist = (key) => {
    const idx = playlist.indexOf(key); if (idx === -1) return;
    const nl = playlist.filter(k => k !== key); if (nl.length === 0) return;
    setPlaylist(nl);
    if (currentIndex >= nl.length) setCurrentIndex(nl.length - 1);
    else if (idx < currentIndex) setCurrentIndex(currentIndex - 1);
  };

  const loadSong = (song) => {
    let flatChords = [];
    let newSectionMap = [];

    if (song.sections && song.songStructure) {
      // Build flat progression from sections + structure, tracking section boundaries
      song.songStructure.forEach(sectionName => {
        const sectionChords = song.sections[sectionName];
        if (sectionChords) {
          const startIdx = flatChords.length;
          sectionChords.forEach(c => { if (CHORD_DATA[c]) flatChords.push(c); });
          newSectionMap.push({ name: sectionName, start: startIdx, end: flatChords.length - 1 });
        }
      });
    } else if (song.chords) {
      // Legacy flat format — no sections
      flatChords = song.chords.filter(c => CHORD_DATA[c]);
    }

    if (flatChords.length > 0) {
      setPlaylist(flatChords);
      setSectionMap(newSectionMap);
      setCurrentIndex(0);
      setAnimKey(k => k + 1);
      setShowSearch(false);
      setSearchQuery("");
      setActiveSong(song);
      setIsPlaying(false);
      if (song.bpm) {
        setPlaySpeed(Math.round(240 / song.bpm));
      }
      if (timerEnabled) setTimerRemaining(timerSeconds);
    }
  };

  const filteredChords = Object.keys(CHORD_DATA).filter(k =>
    k.toLowerCase().includes(searchQuery.toLowerCase()) || CHORD_DATA[k].name.toLowerCase().includes(searchQuery.toLowerCase())
  ).filter(k => chordFilter === "All" || CATEGORIES[chordFilter]?.includes(k));

  const filteredSongs = SONGS.filter(s =>
    s.title.toLowerCase().includes(searchQuery.toLowerCase()) || s.artist.toLowerCase().includes(searchQuery.toLowerCase()) || (s.genre && s.genre.toLowerCase().includes(searchQuery.toLowerCase()))
  );

  const toggleTimer = () => { if (isTimerRunning) setIsTimerRunning(false); else { setTimerRemaining(timerSeconds); setIsTimerRunning(true); } };

  // Song playback
  useEffect(() => {
    if (isPlaying) {
      playRef.current = setInterval(() => {
        setCurrentIndex(prev => {
          if (prev < playlist.length - 1) {
            setAnimKey(k => k + 1);
            return prev + 1;
          } else {
            setIsPlaying(false);
            return prev;
          }
        });
      }, playSpeed * 1000);
    }
    return () => clearInterval(playRef.current);
  }, [isPlaying, playSpeed, playlist.length]);

  const handlePlayPress = () => {
    if (isPlaying) {
      setIsPlaying(false);
    } else {
      if (currentIndex >= playlist.length - 1) setCurrentIndex(0);
      setIsPlaying(true);
    }
  };

  const handlePlayLongPressStart = () => {
    longPressRef.current = setTimeout(() => {
      setShowSpeedDialog(true);
    }, 500);
  };

  const handlePlayLongPressEnd = () => {
    clearTimeout(longPressRef.current);
  };

  useEffect(() => {
    if (chipRef.current) {
      const active = chipRef.current.children[currentIndex];
      if (active) active.scrollIntoView({ behavior: "smooth", inline: "center", block: "nearest" });
    }
  }, [currentIndex]);

  const modeColors = { Chords: "#4ee1c0", Songs: "#a78bfa" };

  return (
    <div style={{
      width: "100%", height: "100vh", maxWidth: 430, margin: "0 auto",
      background: "#000", display: "flex", flexDirection: "column",
      alignItems: "center", justifyContent: "center",
      fontFamily: "'Outfit', -apple-system, 'Helvetica Neue', sans-serif",
      color: "#fff", overflow: "hidden", position: "relative",
      userSelect: "none", touchAction: "pan-y",
    }}>
      <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@200;300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600;700&display=swap" rel="stylesheet" />
      <style>{`
        @keyframes fadeUp { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
        @keyframes pulseGlow { 0%, 100% { opacity: 0.4; } 50% { opacity: 0.7; } }
        * { -webkit-tap-highlight-color: transparent; box-sizing: border-box; }
        ::-webkit-scrollbar { display: none; }
      `}</style>

      <div style={{ position: "absolute", top: "25%", left: "50%", transform: "translate(-50%, -50%)", width: 320, height: 320, borderRadius: "50%", background: `radial-gradient(circle, ${typeColor.glow} 0%, transparent 70%)`, pointerEvents: "none", filter: "blur(60px)", transition: "background 0.6s ease" }} />
      <div style={{ position: "absolute", top: "50%", left: "50%", transform: "translate(-50%, -50%)", width: 200, height: 200, borderRadius: "50%", background: `radial-gradient(circle, ${typeColor.glow} 0%, transparent 70%)`, pointerEvents: "none", filter: "blur(80px)", opacity: 0.5, animation: "pulseGlow 4s ease-in-out infinite", transition: "background 0.6s ease" }} />

      {/* Top bar */}
      <div style={{ position: "absolute", top: 0, left: 0, right: 0, display: "flex", justifyContent: "flex-end", alignItems: "center", padding: "54px 16px 12px", zIndex: 10 }}>
        <div style={{ display: "flex", gap: 4, alignItems: "center" }}>
          {timerEnabled && (
            <button onClick={toggleTimer} style={{ position: "relative", width: 44, height: 44, background: "none", border: "none", cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center" }}>
              <TimerRing seconds={timerRemaining} total={timerSeconds} isRunning={isTimerRunning} />
              <span style={{ color: isTimerRunning ? TIMER_COLOR : "#444", fontSize: 13, fontFamily: "'JetBrains Mono', monospace", fontWeight: 700, zIndex: 1 }}>{isTimerRunning ? timerRemaining : timerSeconds}</span>
            </button>
          )}
          <button onClick={() => { setShowSearch(true); setSearchMode("Songs"); }} style={{ background: "none", border: "none", cursor: "pointer", padding: 10, color: "#444" }}>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          </button>
          <button onClick={() => setShowSettings(true)} style={{ background: "none", border: "none", cursor: "pointer", padding: 10, color: "#444" }}>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round">
              <circle cx="12" cy="12" r="1.5"/><circle cx="12" cy="5" r="1.5"/><circle cx="12" cy="19" r="1.5"/>
            </svg>
          </button>
        </div>
      </div>

      {/* Main chord */}
      <div ref={containerRef} onTouchStart={handleTouchStart} onTouchMove={handleTouchMove} onTouchEnd={handleTouchEnd}
        onClick={(e) => { if (showSettings || showSearch) return; const rect = containerRef.current.getBoundingClientRect(); const x = e.clientX - rect.left; if (x > rect.width * 0.6) goNext(); else if (x < rect.width * 0.4) goPrev(); }}
        style={{ display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", gap: 4, cursor: "pointer", width: "100%", flex: 1, transform: `translateX(${swipeX}px)`, transition: isSwiping ? "none" : "transform 0.3s cubic-bezier(0.4, 0, 0.2, 1)", marginTop: 20 }}>
        {activeSong && (
          <div style={{ display: "flex", alignItems: "center", gap: 8, marginBottom: 6 }}>
            <div style={{ fontSize: 13, fontWeight: 500, color: "#555", fontFamily: "'Outfit', sans-serif", letterSpacing: "0.5px" }}>
              {activeSong.title} <span style={{ color: "#333" }}>·</span> <span style={{ color: "#3a3a3a" }}>{activeSong.artist}</span>
            </div>
            {activeSong.capo > 0 && (
              <div style={{
                fontSize: 9, fontWeight: 700, letterSpacing: "1.5px",
                color: "#fbbf24", fontFamily: "'JetBrains Mono', monospace",
                padding: "3px 8px", borderRadius: 8,
                background: "#fbbf2410", border: "1px solid #fbbf2420",
              }}>CAPO {activeSong.capo}</div>
            )}
          </div>
        )}
        <div key={currentKey + animKey} style={{ display: "flex", flexDirection: "column", alignItems: "center", animation: "fadeUp 0.2s ease" }}>
          <div style={{ fontSize: 96, fontWeight: 200, letterSpacing: "-5px", color: "#fff", lineHeight: 1, fontFamily: "'Outfit', sans-serif" }}>{currentKey}</div>
          <div style={{ fontSize: 10, fontWeight: 700, color: typeColor.accent, letterSpacing: "4px", textTransform: "uppercase", fontFamily: "'JetBrains Mono', monospace", marginBottom: 20, marginTop: 6, padding: "4px 12px", borderRadius: 20, background: typeColor.bg, border: `1px solid ${typeColor.glow}` }}>{currentChord.name}</div>
          <ChordDiagram chord={currentChord} leftHanded={leftHanded} accentColor={typeColor.accent} animKey={animKey} />
        </div>
      </div>

      {/* Bottom — chord stream + transport */}
      <div style={{ position: "absolute", bottom: 24, left: 0, right: 0, display: "flex", flexDirection: "column", alignItems: "center", gap: 14 }}>

        {/* Section label */}
        {currentSection && (
          <div key={currentSection} style={{
            fontSize: 10, fontWeight: 700, letterSpacing: "3px", textTransform: "uppercase",
            color: "#555", fontFamily: "'JetBrains Mono', monospace",
            padding: "4px 14px", borderRadius: 12,
            background: "#0a0a0a", border: "1px solid #1a1a1a",
            animation: "fadeIn 0.3s ease",
          }}>
            {currentSection}
          </div>
        )}

        {/* Progress bar */}
        <div style={{ width: 260, height: 2, background: "#111", borderRadius: 1, overflow: "hidden" }}>
          <div style={{
            height: "100%", background: typeColor.accent, borderRadius: 1,
            width: `${((currentIndex + 1) / playlist.length) * 100}%`,
            transition: "width 0.4s ease",
            boxShadow: `0 0 8px ${typeColor.glowMed}`,
          }} />
        </div>

        {/* Chord stream — fixed 5-slot window, stream slides, highlight never moves */}
        <div style={{ width: 340, overflow: "hidden", position: "relative", height: 44, padding: "0 0" }}>
          {/* Fixed highlight background in slot 2 (second position) */}
          <div style={{
            position: "absolute", top: 0, left: 68, width: 64, height: 44,
            borderRadius: 22, background: typeColor.accent + "18",
            border: `1px solid ${typeColor.accent}33`,
            zIndex: 0, transition: "background 0.4s ease, border-color 0.4s ease",
          }} />

          <div style={{
            display: "flex", gap: 4,
            transform: `translateX(${-(currentIndex) * 68 + 68}px)`,
            transition: "transform 0.5s cubic-bezier(0.25, 1, 0.5, 1)",
            position: "relative", zIndex: 1,
          }}>
            {playlist.map((key, i) => {
              const tc = TYPE_COLORS[CHORD_DATA[key]?.type || "major"];
              const isActive = i === currentIndex;
              const distance = Math.abs(i - currentIndex);
              const isPast = i < currentIndex;
              return (
                <button key={key + "-" + i} onClick={() => { setCurrentIndex(i); setAnimKey(k => k + 1); setIsPlaying(false); }}
                  style={{
                    flexShrink: 0, width: 64, height: 44,
                    borderRadius: 22,
                    background: isActive ? tc.accent : "transparent",
                    color: isActive ? "#000" : isPast ? "#2a2a2a" : distance <= 2 ? "#555" : "#1a1a1a",
                    border: "none",
                    fontSize: isActive ? 16 : 14,
                    fontWeight: isActive ? 700 : 500,
                    fontFamily: "'Outfit', sans-serif", cursor: "pointer",
                    transition: "all 0.5s cubic-bezier(0.25, 1, 0.5, 1)",
                    boxShadow: isActive ? `0 0 24px ${tc.glowMed}` : "none",
                    opacity: distance > 3 ? 0 : distance > 2 ? 0.3 : 1,
                    display: "flex", alignItems: "center", justifyContent: "center",
                  }}>
                  {key}
                </button>
              );
            })}
          </div>
        </div>

        {/* Transport controls — centered */}
        <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
          {/* Speed button */}
          <button onClick={() => setShowSpeedDialog(true)} style={{
            padding: "6px 12px", borderRadius: 10,
            background: "#111", border: "1px solid #1a1a1a", cursor: "pointer",
            fontSize: 12, fontWeight: 700, color: "#444",
            fontFamily: "'JetBrains Mono', monospace",
            transition: "all 0.2s",
          }}>
            {playSpeed}s
          </button>

          {/* Play button */}
          <button
            onClick={handlePlayPress}
            onMouseDown={handlePlayLongPressStart}
            onMouseUp={handlePlayLongPressEnd}
            onMouseLeave={handlePlayLongPressEnd}
            onTouchStart={handlePlayLongPressStart}
            onTouchEnd={handlePlayLongPressEnd}
            style={{
              width: 52, height: 52, borderRadius: 26,
              background: isPlaying ? typeColor.accent : "#111",
              border: `2px solid ${isPlaying ? typeColor.accent : "#2a2a2a"}`,
              cursor: "pointer", display: "flex", alignItems: "center", justifyContent: "center",
              transition: "all 0.2s",
              boxShadow: isPlaying ? `0 0 24px ${typeColor.glowMed}` : "none",
            }}
          >
            {isPlaying ? (
              <svg width="18" height="18" viewBox="0 0 24 24" fill="#000">
                <rect x="6" y="4" width="4" height="16" rx="1" />
                <rect x="14" y="4" width="4" height="16" rx="1" />
              </svg>
            ) : (
              <svg width="18" height="18" viewBox="0 0 24 24" fill="#666" style={{ marginLeft: 2 }}>
                <polygon points="6,4 20,12 6,20" />
              </svg>
            )}
          </button>

          {/* Counter */}
          <div style={{
            padding: "6px 12px", borderRadius: 10,
            background: "#111", border: "1px solid #1a1a1a",
            fontSize: 12, fontWeight: 700, color: "#444",
            fontFamily: "'JetBrains Mono', monospace",
            minWidth: 52, textAlign: "center",
          }}>
            <span style={{ color: typeColor.accent }}>{currentIndex + 1}</span>
            <span style={{ color: "#222" }}>/{playlist.length}</span>
          </div>
        </div>
      </div>

      {/* Speed dialog */}
      {showSpeedDialog && (
        <div onClick={() => setShowSpeedDialog(false)} style={{
          position: "absolute", inset: 0, background: "#000000cc",
          zIndex: 60, display: "flex", alignItems: "center", justifyContent: "center",
          animation: "fadeIn 0.15s ease",
        }}>
          <div onClick={e => e.stopPropagation()} style={{
            background: "#111", borderRadius: 20, padding: "24px",
            border: "1px solid #2a2a2a", width: 300,
            boxShadow: "0 20px 60px rgba(0,0,0,0.8)",
          }}>
            <div style={{ fontSize: 16, fontWeight: 600, color: "#fff", marginBottom: 4, fontFamily: "'Outfit', sans-serif" }}>Playback Speed</div>
            <div style={{ fontSize: 12, color: "#444", marginBottom: 20, fontFamily: "'Outfit', sans-serif" }}>Seconds per chord change</div>

            <div style={{ display: "flex", gap: 6, marginBottom: 20 }}>
              {[1, 2, 3, 4, 5, 6, 8, 10].map(s => (
                <button key={s} onClick={() => setPlaySpeed(s)} style={{
                  flex: 1, height: 44, borderRadius: 12,
                  background: playSpeed === s ? typeColor.accent : "#0a0a0a",
                  color: playSpeed === s ? "#000" : "#555",
                  border: `1px solid ${playSpeed === s ? typeColor.accent : "#1a1a1a"}`,
                  cursor: "pointer", fontSize: 15, fontWeight: 700,
                  fontFamily: "'JetBrains Mono', monospace",
                  boxShadow: playSpeed === s ? `0 0 12px ${typeColor.glowMed}` : "none",
                  transition: "all 0.2s",
                }}>{s}</button>
              ))}
            </div>

            {activeSong?.bpm && (
              <div style={{
                fontSize: 11, color: "#333", fontFamily: "'JetBrains Mono', monospace",
                textAlign: "center", marginBottom: 16,
              }}>
                Original BPM: {activeSong.bpm}
              </div>
            )}

            <button onClick={() => setShowSpeedDialog(false)} style={{
              width: "100%", padding: "12px", borderRadius: 12, border: "none",
              background: typeColor.accent, color: "#000", fontSize: 15, fontWeight: 700,
              fontFamily: "'Outfit', sans-serif", cursor: "pointer",
            }}>Done</button>
          </div>
        </div>
      )}

      {/* ═══════════════ SEARCH HUB ═══════════════ */}
      {showSearch && (
        <div style={{ position: "absolute", inset: 0, background: "#000000f5", backdropFilter: "blur(40px)", WebkitBackdropFilter: "blur(40px)", zIndex: 50, display: "flex", flexDirection: "column", padding: "54px 16px 16px", animation: "fadeIn 0.15s ease" }}>

          {/* Search bar */}
          <div style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 12 }}>
            <div style={{ flex: 1, display: "flex", alignItems: "center", background: "#0a0a0a", border: "1px solid #1a1a1a", borderRadius: 14, padding: "0 14px", gap: 10 }}>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#444" strokeWidth="2.5" strokeLinecap="round"><circle cx="11" cy="11" r="7"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
              <input autoFocus value={searchQuery} onChange={e => setSearchQuery(e.target.value)}
                placeholder={searchMode === "Songs" ? "Search songs or artists..." : "Search chords..."}
                style={{ flex: 1, background: "transparent", border: "none", padding: "14px 0", color: "#fff", fontSize: 16, fontFamily: "'Outfit', sans-serif", outline: "none" }} />
              {searchQuery && <button onClick={() => setSearchQuery("")} style={{ background: "#1a1a1a", border: "none", borderRadius: 10, width: 20, height: 20, cursor: "pointer", color: "#555", fontSize: 12, display: "flex", alignItems: "center", justifyContent: "center" }}>×</button>}
            </div>
            <button onClick={() => { setShowSearch(false); setSearchQuery(""); }} style={{ background: "none", border: "none", color: modeColors[searchMode], cursor: "pointer", fontSize: 15, fontWeight: 600 }}>Done</button>
          </div>

          {/* Mode tabs: Chords | Songs */}
          <div style={{ display: "flex", gap: 4, marginBottom: 14, background: "#0a0a0a", borderRadius: 14, padding: 4, border: "1px solid #1a1a1a" }}>
            {["Songs", "Chords"].map(mode => (
              <button key={mode} onClick={() => { setSearchMode(mode); setSearchQuery(""); }} style={{
                flex: 1, padding: "10px 0", borderRadius: 11, border: "none", cursor: "pointer",
                background: searchMode === mode ? modeColors[mode] : "transparent",
                color: searchMode === mode ? "#000" : "#555",
                fontSize: 14, fontWeight: searchMode === mode ? 700 : 500,
                fontFamily: "'Outfit', sans-serif", transition: "all 0.2s",
              }}>{mode}</button>
            ))}
          </div>

          {/* ── CHORDS MODE ── */}
          {searchMode === "Chords" && (
            <>
              <div style={{ display: "flex", gap: 6, marginBottom: 12, overflowX: "auto", paddingBottom: 4 }}>
                {Object.keys(CATEGORIES).map(cat => {
                  const cc = { "All": "#4ee1c0", "Major": "#4ee1c0", "Minor": "#a78bfa", "7th": "#fbbf24", "Other": "#f472b6" }[cat];
                  return (
                    <button key={cat} onClick={() => setChordFilter(cat)} style={{
                      background: chordFilter === cat ? cc : "#0a0a0a", color: chordFilter === cat ? "#000" : "#555",
                      border: `1px solid ${chordFilter === cat ? cc : "#1a1a1a"}`, borderRadius: 20, padding: "6px 12px",
                      whiteSpace: "nowrap", fontSize: 12, fontWeight: 600, cursor: "pointer", transition: "all 0.2s",
                    }}>{cat}</button>
                  );
                })}
              </div>
              <div style={{ flex: 1, overflowY: "auto", display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 8, paddingBottom: 20, alignContent: "start" }}>
                {filteredChords.map(key => {
                  const inP = playlist.includes(key);
                  const tc = TYPE_COLORS[CHORD_DATA[key].type];
                  return (
                    <button key={key} onClick={() => inP ? removeFromPlaylist(key) : addToPlaylist(key)}
                      style={{ background: inP ? tc.bg : "#0a0a0a", border: `1px solid ${inP ? tc.glowMed : "#1a1a1a"}`, borderRadius: 14, padding: "16px 10px", display: "flex", flexDirection: "column", alignItems: "center", cursor: "pointer", transition: "all 0.2s", position: "relative" }}>
                      <div style={{ fontSize: 24, fontWeight: 300, marginBottom: 2, color: inP ? tc.accent : "#fff" }}>{key}</div>
                      <div style={{ fontSize: 9, color: "#444", letterSpacing: "0.5px", fontFamily: "'JetBrains Mono', monospace", fontWeight: 600 }}>{CHORD_DATA[key].type.toUpperCase()}</div>
                      {inP && <div style={{ position: "absolute", top: 7, right: 7, width: 6, height: 6, borderRadius: 3, background: tc.accent, boxShadow: `0 0 6px ${tc.glowMed}` }} />}
                      <div style={{ position: "absolute", top: 7, left: 7, width: 6, height: 6, borderRadius: 3, background: DIFFICULTY_COLORS[CHORD_DATA[key].difficulty], opacity: 0.7 }} />
                    </button>
                  );
                })}
              </div>
            </>
          )}

          {/* ── SONGS MODE ── */}
          {searchMode === "Songs" && (
            <div style={{ flex: 1, overflowY: "auto", display: "flex", flexDirection: "column", gap: 8, paddingBottom: 20 }}>
              {filteredSongs.length === 0 && (
                <div style={{ textAlign: "center", color: "#333", marginTop: 60, fontFamily: "'Outfit', sans-serif" }}>
                  <div style={{ fontSize: 18, fontWeight: 300, marginBottom: 8 }}>No songs found</div>
                  <div style={{ fontSize: 13, color: "#222" }}>Try a different search</div>
                </div>
              )}
              {filteredSongs.map((song, i) => (
                <button key={i} onClick={() => loadSong(song)} style={{
                  background: "#0a0a0a", border: "1px solid #1a1a1a", borderRadius: 16,
                  padding: "16px", textAlign: "left", cursor: "pointer",
                  transition: "all 0.2s", display: "flex", flexDirection: "column", gap: 10,
                }}>
                  <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
                    <div>
                      <div style={{ fontSize: 16, fontWeight: 600, color: "#fff", marginBottom: 2, fontFamily: "'Outfit', sans-serif" }}>{song.title}</div>
                      <div style={{ fontSize: 12, color: "#555", fontFamily: "'Outfit', sans-serif" }}>{song.artist}</div>
                    </div>
                    <div style={{
                      fontSize: 9, fontWeight: 700, color: "#555", letterSpacing: "1px",
                      fontFamily: "'JetBrains Mono', monospace", textTransform: "uppercase",
                      padding: "3px 8px", background: "#111", borderRadius: 8, border: "1px solid #1a1a1a",
                    }}>{song.genre}</div>
                  </div>
                  <div style={{ display: "flex", gap: 4, flexWrap: "wrap" }}>
                    {(() => {
                      const allChords = song.sections
                        ? Object.values(song.sections).flat()
                        : song.chords || [];
                      return [...new Set(allChords)].map((c, j) => <MiniChord key={j} chordKey={c} />);
                    })()}
                  </div>
                  <div style={{ display: "flex", gap: 8, fontSize: 10, color: "#333", fontFamily: "'JetBrains Mono', monospace", letterSpacing: "0.5px" }}>
                    <span>TAP TO LOAD</span>
                    {song.songStructure && <span>· {song.songStructure.length} SECTIONS</span>}
                    {song.bpm && <span>· {song.bpm} BPM</span>}
                  </div>
                </button>
              ))}
            </div>
          )}
        </div>
      )}

      {/* ═══════════════ SETTINGS ═══════════════ */}
      {showSettings && (
        <div style={{ position: "absolute", inset: 0, background: "#000000f5", backdropFilter: "blur(40px)", WebkitBackdropFilter: "blur(40px)", zIndex: 50, display: "flex", flexDirection: "column", padding: "54px 20px 20px", animation: "fadeIn 0.15s ease" }}>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 32 }}>
            <span style={{ fontSize: 32, fontWeight: 200, fontFamily: "'Outfit', sans-serif" }}>Settings</span>
            <button onClick={() => setShowSettings(false)} style={{ background: "none", border: "none", color: typeColor.accent, cursor: "pointer", fontSize: 15, fontWeight: 600 }}>Done</button>
          </div>

          <div style={{ background: "#0a0a0a", borderRadius: 16, padding: "18px 16px", border: "1px solid #1a1a1a", marginBottom: 10 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <div><div style={{ fontSize: 15, fontWeight: 500, marginBottom: 3 }}>Auto-advance</div><div style={{ fontSize: 12, color: "#444" }}>Timer between chords</div></div>
              <Toggle on={timerEnabled} onToggle={() => { setTimerEnabled(!timerEnabled); setIsTimerRunning(false); }} color={TIMER_COLOR} />
            </div>
            {timerEnabled && (
              <div style={{ display: "flex", alignItems: "center", gap: 12, marginTop: 16, paddingTop: 16, borderTop: "1px solid #1a1a1a" }}>
                <span style={{ fontSize: 10, color: "#444", fontFamily: "'JetBrains Mono', monospace", fontWeight: 700, letterSpacing: "1px" }}>SEC</span>
                <div style={{ display: "flex", gap: 6, flex: 1 }}>
                  {[2, 4, 6, 8, 10].map(s => (
                    <button key={s} onClick={() => { setTimerSeconds(s); setTimerRemaining(s); }} style={{
                      flex: 1, height: 40, borderRadius: 10, background: timerSeconds === s ? TIMER_COLOR : "#000",
                      color: timerSeconds === s ? "#fff" : "#444", border: `1px solid ${timerSeconds === s ? TIMER_COLOR : "#1a1a1a"}`,
                      cursor: "pointer", fontSize: 15, fontWeight: 600, fontFamily: "'JetBrains Mono', monospace",
                      boxShadow: timerSeconds === s ? `0 0 12px ${TIMER_DIM}` : "none", transition: "all 0.2s",
                    }}>{s}</button>
                  ))}
                </div>
              </div>
            )}
          </div>

          <div style={{ background: "#0a0a0a", borderRadius: 16, padding: "18px 16px", border: "1px solid #1a1a1a", marginBottom: 10 }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
              <div><div style={{ fontSize: 15, fontWeight: 500, marginBottom: 3 }}>Left-handed</div><div style={{ fontSize: 12, color: "#444" }}>Mirror diagrams</div></div>
              <Toggle on={leftHanded} onToggle={() => setLeftHanded(!leftHanded)} />
            </div>
          </div>

          <div style={{ background: "#0a0a0a", borderRadius: 16, padding: "18px 16px", border: "1px solid #1a1a1a" }}>
            <div style={{ fontSize: 10, fontWeight: 700, color: "#444", letterSpacing: "2px", marginBottom: 12, fontFamily: "'JetBrains Mono', monospace" }}>PLAYLIST</div>
            <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
              {playlist.map(key => {
                const tc = TYPE_COLORS[CHORD_DATA[key]?.type || "major"];
                return (
                  <div key={key} style={{ display: "flex", alignItems: "center", gap: 8, background: "#000", borderRadius: 10, padding: "8px 12px", border: "1px solid #1a1a1a" }}>
                    <span style={{ fontSize: 15, color: tc.accent, fontWeight: 600 }}>{key}</span>
                    {playlist.length > 1 && <button onClick={() => removeFromPlaylist(key)} style={{ background: "#1a1a1a", border: "none", color: "#555", cursor: "pointer", fontSize: 11, padding: "2px 6px", borderRadius: 6 }}>×</button>}
                  </div>
                );
              })}
            </div>
          </div>

          <div style={{ marginTop: "auto", paddingTop: 20, fontSize: 9, color: "#222", textAlign: "center", fontFamily: "'JetBrains Mono', monospace", letterSpacing: "2px" }}>SWIPE · TAP · PLAY</div>
        </div>
      )}
    </div>
  );
}
