import { useEffect, useState } from "react";

type Page = "pantry" | "recipes" | "scan" | "shopping" | "profile" | "chef" | "detail";
type Ingredient = {
  name: string;
  qty: string;
  type: string;
  days: number;
};
type ShoppingItem = { n: string; c: string };

const notify = (message: string) =>
  window.dispatchEvent(new CustomEvent("app:toast", { detail: message }));
const goTo = (page: Page) =>
  window.dispatchEvent(new CustomEvent("app:navigate", { detail: page }));

const Icon = ({
  name,
  size = 22,
  strokeWidth = 1.8,
}: {
  name: string;
  size?: number;
  strokeWidth?: number;
}) => {
  const paths: Record<string, React.ReactNode> = {
    pantry: (
      <>
        <path d="M5 4h14v16H5z" />
        <path d="M5 10h14M8 7h2m-2 6h2" />
      </>
    ),
    recipes: (
      <>
        <path d="M6 3h11a2 2 0 0 1 2 2v16H7a2 2 0 0 1-2-2V5a2 2 0 0 1 1-2Z" />
        <path d="M8 3v18m3-14h5m-5 4h5" />
      </>
    ),
    scan: (
      <>
        <path d="M5 7h3l1.5-2h5L16 7h3a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2Z" />
        <circle cx="12" cy="13" r="3.5" />
      </>
    ),
    shopping: (
      <>
        <path d="M4 7h16l-1.5 12h-13z" />
        <path d="M8 7a4 4 0 0 1 8 0" />
      </>
    ),
    profile: (
      <>
        <circle cx="12" cy="8" r="4" />
        <path d="M4 21a8 8 0 0 1 16 0" />
      </>
    ),
    search: (
      <>
        <circle cx="11" cy="11" r="7" />
        <path d="m20 20-4-4" />
      </>
    ),
    bell: (
      <>
        <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4" />
      </>
    ),
    plus: <path d="M12 5v14m-7-7h14" />,
    arrow: <path d="m9 18 6-6-6-6" />,
    heart: (
      <path d="M20.8 4.7a5.5 5.5 0 0 0-7.8 0L12 5.8l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.7-7.4a5.5 5.5 0 0 0 1.1-8.9Z" />
    ),
    clock: (
      <>
        <circle cx="12" cy="12" r="9" />
        <path d="M12 7v5l3 2" />
      </>
    ),
    sparkles: (
      <>
        <path d="m12 3 1.2 3.8L17 8l-3.8 1.2L12 13l-1.2-3.8L7 8l3.8-1.2zM5 15l.7 2.3L8 18l-2.3.7L5 21l-.7-2.3L2 18l2.3-.7zM19 14l.6 1.7 1.7.6-1.7.6L19 19l-.6-2.1-1.7-.6 1.7-.6z" />
      </>
    ),
    trash: (
      <>
        <path d="M4 7h16M9 7V4h6v3m3 0-1 14H7L6 7m4 4v6m4-6v6" />
      </>
    ),
    flash: <path d="M13 2 5 14h7l-1 8 8-12h-7z" />,
    image: (
      <>
        <rect x="3" y="4" width="18" height="16" rx="2" />
        <circle cx="9" cy="10" r="2" />
        <path d="m21 15-5-5L5 20" />
      </>
    ),
    back: <path d="m15 18-6-6 6-6" />,
    share: (
      <>
        <circle cx="18" cy="5" r="2.5" />
        <circle cx="6" cy="12" r="2.5" />
        <circle cx="18" cy="19" r="2.5" />
        <path d="m8.2 10.8 7.6-4.5m-7.6 6.9 7.6 4.5" />
      </>
    ),
    check: <path d="m5 12 4 4L19 6" />,
    close: <path d="m6 6 12 12M18 6 6 18" />,
    eye: (
      <>
        <path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6S2 12 2 12Z" />
        <circle cx="12" cy="12" r="2.5" />
      </>
    ),
    tune: <path d="M4 7h10m4 0h2M4 17h2m4 0h10M14 5v4M6 15v4" />,
  };
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {paths[name]}
    </svg>
  );
};

const initialIngredients: Ingredient[] = [
  { name: "Cherry tomatoes", qty: "250 g", type: "Produce", days: 2 },
  { name: "Baby spinach", qty: "1 bag", type: "Produce", days: 3 },
  { name: "Free-range eggs", qty: "6 pcs", type: "Protein", days: 8 },
  { name: "Cheddar cheese", qty: "180 g", type: "Dairy", days: 5 },
  { name: "Greek yogurt", qty: "400 g", type: "Dairy", days: 4 },
  { name: "Red onion", qty: "2 pcs", type: "Produce", days: 11 },
];

const initialShoppingItems: ShoppingItem[] = [
  { n: "Avocados", c: "Produce" },
  { n: "Limes", c: "Produce" },
  { n: "Oat milk", c: "Dairy & alternatives" },
  { n: "Chicken breast", c: "Protein" },
  { n: "Whole grain wraps", c: "Dry goods" },
];

function AuthScreen({ onEnter }: { onEnter: () => void }) {
  const [create, setCreate] = useState(false);
  const [show, setShow] = useState(false);
  const [resetMode, setResetMode] = useState(false);
  return (
    <main className="auth-screen">
      <div className="auth-hero">
        <img src="/images/hero-pasta.png" alt="Fresh tomato herb pasta" />
        <div className="brand-mark">
          <span>F</span> Fridge to Table
        </div>
        <div className="auth-copy">
          <span>COOK SMARTER, WASTE LESS</span>
          <h1>
            Good food starts
            <br />
            with what you have.
          </h1>
        </div>
      </div>
      <section className="auth-card">
        <div className="segment auth-segment">
          <button
            className={!create ? "active" : ""}
            onClick={() => {
              setCreate(false);
              setResetMode(false);
            }}
          >
            Sign in
          </button>
          <button
            className={create ? "active" : ""}
            onClick={() => {
              setCreate(true);
              setResetMode(false);
            }}
          >
            Create account
          </button>
        </div>
        <div className="welcome">
          <h2>
            {resetMode ? "Reset your password" : create ? "Start saving food" : "Welcome back"}
          </h2>
          <p>
            {resetMode
              ? "We’ll send a secure reset link to this address."
              : create
                ? "Your fridge is full of possibilities."
                : "Let’s turn your groceries into something delicious."}
          </p>
        </div>
        <label className="field-label">Email address</label>
        <div className="input">
          <input defaultValue="alex@fridgetotable.app" aria-label="Email address" />
        </div>
        {!resetMode && (
          <>
            <div className="password-row">
              <label className="field-label">Password</label>
              <button onClick={() => setResetMode(true)}>Forgot password?</button>
            </div>
            <div className="input">
              <input
                type={show ? "text" : "password"}
                defaultValue="freshfood"
                aria-label="Password"
              />
              <button className="icon-only" onClick={() => setShow(!show)}>
                <Icon name="eye" size={19} />
              </button>
            </div>
          </>
        )}
        <button
          className="primary wide"
          onClick={() => {
            if (resetMode) {
              setResetMode(false);
              notify("Password reset link sent");
            } else {
              onEnter();
            }
          }}
        >
          {resetMode ? "Send reset link" : create ? "Create my account" : "Sign in to my kitchen"}{" "}
          <Icon name="arrow" size={18} />
        </button>
        <div className="or">
          <span /> or continue with <span />
        </div>
        <div className="social">
          <button onClick={onEnter}>
            <b>G</b> Google
          </button>
          <button onClick={onEnter}>
            <b>●</b> Apple
          </button>
        </div>
      </section>
    </main>
  );
}

function TopBar({ title, subtitle }: { title: string; subtitle?: string }) {
  return (
    <header className="topbar">
      <div>
        <p className="eyebrow">{subtitle}</p>
        <h1>{title}</h1>
      </div>
      {title === "Hi, Alex" ? (
        <div className="avatar avatar-static">
          A<span />
        </div>
      ) : (
        <button className="avatar" onClick={() => goTo("profile")} aria-label="Open profile">
          A<span />
        </button>
      )}
    </header>
  );
}

function Pantry({
  goChef,
  items,
  setItems,
}: {
  goChef: () => void;
  items: Ingredient[];
  setItems: React.Dispatch<React.SetStateAction<Ingredient[]>>;
}) {
  const [filter, setFilter] = useState("All");
  const [query, setQuery] = useState("");
  const [adding, setAdding] = useState(false);
  const [newName, setNewName] = useState("");
  const [newAmount, setNewAmount] = useState("1");
  const [newUnit, setNewUnit] = useState("pcs");
  const [newCategory, setNewCategory] = useState("Produce");
  const visible = items.filter(
    (i) =>
      (filter === "All" || i.type === filter) && i.name.toLowerCase().includes(query.toLowerCase()),
  );
  return (
    <div className="page">
      <TopBar subtitle="Good afternoon, Alex" title="What’s in your kitchen?" />
      <div className="stat-card">
        <div>
          <span className="mini-label">YOUR PANTRY</span>
          <strong>24 items</strong>
          <p>4 ingredients need using soon</p>
        </div>
        <div className="stat-ring">
          <b>83%</b>
          <span>fresh</span>
        </div>
      </div>
      <div className="search">
        <Icon name="search" size={20} />
        <input
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search ingredients"
        />
      </div>
      <div className="chips">
        {["All", "Produce", "Dairy", "Protein"].map((x) => (
          <button key={x} className={filter === x ? "active" : ""} onClick={() => setFilter(x)}>
            {x}
          </button>
        ))}
      </div>
      <div className="section-head">
        <div>
          <h2>Fridge & pantry</h2>
          <span>{visible.length} shown</span>
        </div>
        <button onClick={() => setAdding(true)}>
          <Icon name="plus" size={18} /> Add
        </button>
      </div>
      <div className="ingredient-grid">
        {visible.map((item) => (
          <article className="ingredient-card" key={item.name}>
            <span className="category-tag">{item.type}</span>
            <h3>{item.name}</h3>
            <span className="quantity">{item.qty}</span>
            <div className="freshness">
              <i className={item.days < 4 ? "soon" : ""} />
              {item.days < 4 ? `Use in ${item.days} days` : `${item.days} days left`}
            </div>
          </article>
        ))}
      </div>
      <button className="chef-banner" onClick={goChef}>
        <span className="spark">
          <Icon name="sparkles" />
        </span>
        <span>
          <small>AI CHEF</small>
          <b>Make something with these</b>
          <em>Get recipes matched to your pantry</em>
        </span>
        <Icon name="arrow" />
      </button>
      {adding && (
        <div className="modal-shade" onClick={() => setAdding(false)}>
          <div className="sheet" onClick={(e) => e.stopPropagation()}>
            <div className="handle" />
            <div className="sheet-title">
              <div>
                <h2>Add an ingredient</h2>
                <p>Keep your pantry up to date.</p>
              </div>
              <button onClick={() => setAdding(false)}>
                <Icon name="close" />
              </button>
            </div>
            <label className="field-label">Ingredient name</label>
            <div className="input">
              <input
                placeholder="e.g. Avocado"
                autoFocus
                value={newName}
                onChange={(event) => setNewName(event.target.value)}
              />
            </div>
            <label className="field-label">Category</label>
            <div className="chips">
              {["Produce", "Dairy", "Protein"].map((category) => (
                <button
                  key={category}
                  className={newCategory === category ? "active" : ""}
                  onClick={() => setNewCategory(category)}
                >
                  {category}
                </button>
              ))}
            </div>
            <div className="form-row">
              <div>
                <label className="field-label">Amount</label>
                <div className="input">
                  <input value={newAmount} onChange={(event) => setNewAmount(event.target.value)} />
                </div>
              </div>
              <div>
                <label className="field-label">Unit</label>
                <div className="input">
                  <input value={newUnit} onChange={(event) => setNewUnit(event.target.value)} />
                </div>
              </div>
            </div>
            <button
              className="primary wide"
              onClick={() => {
                if (!newName.trim()) {
                  notify("Enter an ingredient name");
                  return;
                }
                setItems((current) => [
                  ...current,
                  {
                    name: newName.trim(),
                    qty: `${newAmount || "1"} ${newUnit || "pcs"}`,
                    type: newCategory,
                    days: 7,
                  },
                ]);
                setNewName("");
                setAdding(false);
                notify("Ingredient added to your pantry");
              }}
            >
              Add to pantry
            </button>
          </div>
        </div>
      )}
    </div>
  );
}

function Scanner({ onGenerate }: { onGenerate: () => void }) {
  const [detected, setDetected] = useState(["Tomatoes", "Cheddar", "Eggs", "Spinach"]);
  const [flash, setFlash] = useState(false);
  const [scanLabel, setScanLabel] = useState("Tomatoes");
  const toggleFlash = () => {
    setFlash(!flash);
    notify(`Flash turned ${flash ? "off" : "on"}`);
  };
  return (
    <div className="scanner">
      <img src="/images/hero-pasta.png" className="camera-bg" alt="" />
      <div className="camera-tint" />
      <div className="scan-header">
        <button className="glass" onClick={() => goTo("pantry")} aria-label="Close scanner">
          <Icon name="close" />
        </button>
        <div>
          <b>Scan your fridge</b>
          <span>Hold steady for a moment</span>
        </div>
        <button className={`glass ${flash ? "control-active" : ""}`} onClick={toggleFlash}>
          <Icon name="flash" />
        </button>
      </div>
      <div className="reticle">
        <i />
        <i />
        <i />
        <i />
        <span className="detection-tag">
          {scanLabel} <b>{scanLabel === "Tomatoes" ? "92%" : "Ready"}</b>
        </span>
      </div>
      <div className="camera-controls">
        <button
          className="glass"
          onClick={() => {
            setDetected(["Bell pepper", "Mushrooms", "Rice"]);
            setScanLabel("Gallery photo");
            notify("Ingredients imported from gallery");
          }}
        >
          <Icon name="image" />
        </button>
        <button
          className="shutter"
          onClick={() => {
            setDetected(["Tomatoes", "Cheddar", "Eggs", "Spinach"]);
            setScanLabel("Scan complete");
            notify("Scan captured — 4 ingredients found");
          }}
        >
          <span />
        </button>
        <button className={`glass ${flash ? "control-active" : ""}`} onClick={toggleFlash}>
          <Icon name="flash" />
        </button>
      </div>
      <div className="detection-sheet">
        <div className="handle" />
        <div className="detected-head">
          <div>
            <small>DETECTED ITEMS</small>
            <h2>Looks like a great start</h2>
          </div>
          <span>{detected.length}</span>
        </div>
        <div className="detected-chips">
          {detected.map((x) => (
            <button key={x} onClick={() => setDetected(detected.filter((d) => d !== x))}>
              {x}
              <Icon name="close" size={14} />
            </button>
          ))}
          <button
            className="manual"
            onClick={() =>
              setDetected(
                detected.includes("Bell pepper") ? detected : [...detected, "Bell pepper"],
              )
            }
          >
            <Icon name="plus" size={15} /> Add item
          </button>
        </div>
        <button className="primary wide" onClick={onGenerate}>
          <Icon name="sparkles" size={19} /> Generate recipes with {detected.length} items
        </button>
      </div>
    </div>
  );
}

function Chef({ onRecipe }: { onRecipe: () => void }) {
  const [loading, setLoading] = useState(false);
  const [selected, setSelected] = useState(["Tomatoes", "Eggs", "Spinach", "Cheddar"]);
  const [time, setTime] = useState("Under 15 min");
  const [preference, setPreference] = useState("High protein");
  const generate = () => {
    setLoading(true);
    window.setTimeout(() => setLoading(false), 1400);
  };
  return (
    <div className="page chef-page">
      <TopBar subtitle="PERSONAL RECIPE GENERATOR" title="AI Chef Studio" />
      <div className="chef-intro">
        <span>
          <Icon name="sparkles" size={27} />
        </span>
        <div>
          <h3>Let’s cook with what you have</h3>
          <p>I’ll prioritize ingredients that need using soon.</p>
        </div>
      </div>
      <div className="section-head">
        <div>
          <h2>Selected ingredients</h2>
          <span>{selected.length} from your pantry</span>
        </div>
        <button onClick={() => goTo("pantry")}>Edit</button>
      </div>
      <div className="selected-list">
        {selected.map((x, i) => (
          <button key={x} onClick={() => setSelected(selected.filter((y) => y !== x))}>
            {x}
            <Icon name="close" size={14} />
          </button>
        ))}
      </div>
      <h2 className="small-title">Make it your way</h2>
      <div className="preference-block">
        <label>COOKING TIME</label>
        <div className="chips">
          {["Under 15 min", "30 min", "Any time"].map((option) => (
            <button
              key={option}
              className={time === option ? "active" : ""}
              onClick={() => setTime(option)}
            >
              {option}
            </button>
          ))}
        </div>
        <label>DIET & MEAL</label>
        <div className="chips">
          {["Vegetarian", "High protein", "Dinner"].map((option) => (
            <button
              key={option}
              className={preference === option ? "active" : ""}
              onClick={() => setPreference(option)}
            >
              {option}
            </button>
          ))}
        </div>
      </div>
      <label className="field-label">Any craving or preference?</label>
      <div className="textarea">
        <textarea placeholder="e.g. Something spicy and comforting..." />
      </div>
      {loading ? (
        <div className="recipe-skeleton">
          <div />
          <span />
          <span />
          <p>Pairing flavors and checking cook times...</p>
        </div>
      ) : (
        <button className="primary wide generate" onClick={generate}>
          <Icon name="sparkles" /> Generate my recipes
        </button>
      )}
      {!loading && (
        <article className="mini-result" onClick={onRecipe}>
          <img src="/images/frittata.png" alt="Garden skillet frittata" />
          <div>
            <small>98% PANTRY MATCH</small>
            <h3>Garden skillet frittata</h3>
            <p>Golden eggs, wilted greens and sharp cheddar.</p>
            <span>
              <Icon name="clock" size={15} /> 20 min · Easy
            </span>
          </div>
          <Icon name="arrow" />
        </article>
      )}
    </div>
  );
}

function Recipes({ onRecipe }: { onRecipe: () => void }) {
  const [tab, setTab] = useState("All saved");
  const [liked, setLiked] = useState(true);
  const [query, setQuery] = useState("");
  const recipeVisible =
    (tab === "All saved" || liked) &&
    ("Garden skillet frittata".toLowerCase().includes(query.toLowerCase()) ||
      "spinach cheddar tomato".includes(query.toLowerCase()));
  return (
    <div className="page">
      <TopBar subtitle="YOUR PERSONAL COLLECTION" title="Cookbook" />
      <div className="segment">
        <button className={tab === "All saved" ? "active" : ""} onClick={() => setTab("All saved")}>
          All saved <span>12</span>
        </button>
        <button className={tab === "Favorites" ? "active" : ""} onClick={() => setTab("Favorites")}>
          Favorites <span>5</span>
        </button>
      </div>
      <div className="search">
        <Icon name="search" size={20} />
        <input
          placeholder="Search dishes or ingredients"
          value={query}
          onChange={(event) => setQuery(event.target.value)}
        />
      </div>
      <div className="section-head">
        <div>
          <h2>Made for your pantry</h2>
          <span>Best ingredient matches first</span>
        </div>
      </div>
      {recipeVisible ? (
        <article className="recipe-card" onClick={onRecipe}>
          <div className="recipe-image">
            <img src="/images/frittata.png" alt="Garden skillet frittata" />
            <div className="badges">
              <span>
                <Icon name="clock" size={13} /> 20 min
              </span>
              <span className="match">
                <Icon name="check" size={13} /> 8/10 in pantry
              </span>
            </div>
            <button
              className={`heart ${liked ? "liked" : ""}`}
              onClick={(e) => {
                e.stopPropagation();
                setLiked(!liked);
              }}
            >
              <Icon name="heart" />
            </button>
          </div>
          <div className="recipe-body">
            <div>
              <small>QUICK & NOURISHING</small>
              <h2>Garden skillet frittata</h2>
              <p>Golden eggs, wilted spinach and sharp cheddar with blistered tomatoes.</p>
            </div>
            <div className="recipe-foot">
              <span>Easy</span>
              <b>420 kcal</b>
              <button
                onClick={(e) => {
                  e.stopPropagation();
                  onRecipe();
                }}
              >
                View recipe <Icon name="arrow" size={16} />
              </button>
            </div>
          </div>
        </article>
      ) : (
        <div className="recipe-empty">
          <h3>{query ? "No matching recipes" : "No favorites yet"}</h3>
          <p>
            {query
              ? "Try another dish or ingredient."
              : "Tap the heart on a recipe to save it here."}
          </p>
          <button
            onClick={() => {
              setQuery("");
              setTab("All saved");
            }}
          >
            Show all recipes
          </button>
        </div>
      )}
    </div>
  );
}

function RecipeDetail({
  onBack,
  addMissing,
  onCook,
}: {
  onBack: () => void;
  addMissing: () => void;
  onCook: () => void;
}) {
  const [tab, setTab] = useState("Ingredients");
  const [checked, setChecked] = useState([0, 1, 3]);
  const [liked, setLiked] = useState(false);
  const toggle = (i: number) =>
    setChecked(checked.includes(i) ? checked.filter((x) => x !== i) : [...checked, i]);
  const list = [
    "6 free-range eggs",
    "150g cherry tomatoes",
    "100g cheddar cheese",
    "2 handfuls baby spinach",
    "½ red onion",
    "Salt, pepper & olive oil",
  ];
  return (
    <div className="detail-page">
      <div className="detail-hero">
        <img src="/images/frittata.png" alt="Garden skillet frittata" />
        <div className="detail-actions">
          <button onClick={onBack}>
            <Icon name="back" />
          </button>
          <div>
            <button
              className={liked ? "liked" : ""}
              onClick={() => {
                setLiked(!liked);
                notify(liked ? "Removed from favorites" : "Recipe saved to favorites");
              }}
            >
              <Icon name="heart" />
            </button>
            <button
              onClick={() => {
                navigator.clipboard?.writeText(window.location.href);
                notify("Share link copied");
              }}
            >
              <Icon name="share" />
            </button>
          </div>
        </div>
        <div className="hero-title">
          <span>98% PANTRY MATCH</span>
          <h1>
            Garden skillet
            <br />
            frittata
          </h1>
          <p>Golden, hearty, and ready in just 20 minutes.</p>
        </div>
      </div>
      <div className="meta-bar">
        <div>
          <Icon name="clock" />
          <b>20 min</b>
          <span>Total time</span>
        </div>
        <div>
          <span className="meta-symbol">420</span>
          <b>kcal</b>
          <span>Per serve</span>
        </div>
        <div>
          <span className="meta-symbol">$</span>
          <b>Budget</b>
          <span>Low cost</span>
        </div>
        <div>
          <span className="meta-symbol">2</span>
          <b>Serves</b>
          <span>Portions</span>
        </div>
      </div>
      <section className="detail-content">
        <div className="segment detail-tabs">
          <button
            className={tab === "Ingredients" ? "active" : ""}
            onClick={() => setTab("Ingredients")}
          >
            Ingredients
          </button>
          <button
            className={tab === "Instructions" ? "active" : ""}
            onClick={() => setTab("Instructions")}
          >
            Step-by-step
          </button>
        </div>
        {tab === "Ingredients" ? (
          <>
            <div className="list-heading">
              <div>
                <h2>What you’ll need</h2>
                <p>
                  {checked.length} of {list.length} ready
                </p>
              </div>
              <span className="serving-label">2 servings</span>
            </div>
            <div className="ingredient-list">
              {list.map((x, i) => (
                <button
                  key={x}
                  onClick={() => toggle(i)}
                  className={checked.includes(i) ? "checked" : ""}
                >
                  <span className="checkbox">
                    {checked.includes(i) && <Icon name="check" size={15} />}
                  </span>
                  <div>
                    <b>{x}</b>
                    <small>
                      {i === 5
                        ? "Pantry staples"
                        : checked.includes(i)
                          ? "In your pantry"
                          : "Missing"}
                    </small>
                  </div>
                </button>
              ))}
            </div>
            <button className="outline wide" onClick={addMissing}>
              <Icon name="shopping" /> Add 2 missing items to shopping list
            </button>
          </>
        ) : (
          <>
            <div className="list-heading">
              <div>
                <h2>Let’s get cooking</h2>
                <p>3 simple steps</p>
              </div>
            </div>
            <div className="steps">
              <article>
                <span>1</span>
                <div>
                  <h3>Prep the vegetables</h3>
                  <p>Halve the tomatoes, finely dice the onion, and roughly chop the spinach.</p>
                </div>
              </article>
              <article>
                <span>2</span>
                <div>
                  <h3>Build the base</h3>
                  <p>
                    Sauté onion and tomatoes in an oven-safe skillet until softened. Fold in
                    spinach.
                  </p>
                </div>
              </article>
              <article>
                <span>3</span>
                <div>
                  <h3>Cook until golden</h3>
                  <p>
                    Pour over beaten eggs, scatter with cheddar, and cook until the center is just
                    set.
                  </p>
                </div>
              </article>
            </div>
          </>
        )}
      </section>
      <div className="cook-bar">
        <button onClick={onCook}>
          <Icon name="check" /> I cooked this meal
        </button>
        <span>Deduct ingredients from pantry</span>
      </div>
    </div>
  );
}

function Shopping({
  items,
  setItems,
}: {
  items: ShoppingItem[];
  setItems: React.Dispatch<React.SetStateAction<ShoppingItem[]>>;
}) {
  const [done, setDone] = useState(["Limes", "Chicken breast"]);
  const [value, setValue] = useState("");
  const grouped = [...new Set(items.map((x) => x.c))];
  const addItem = () => {
    const item = value.trim();
    if (!item) {
      notify("Type an item first");
      return;
    }
    setItems([...items, { n: item, c: "Other" }]);
    setValue("");
    notify(`${item} added to your list`);
  };
  return (
    <div className="page">
      <TopBar subtitle="WEEKLY ESSENTIALS" title="Shopping list" />
      <div className="progress-card">
        <div>
          <span>
            <b>{done.length}</b> of {items.length} items
          </span>
          <button
            onClick={() => {
              setItems(items.filter((item) => !done.includes(item.n)));
              setDone([]);
              notify("Completed items cleared");
            }}
          >
            Clear completed
          </button>
        </div>
        <div className="progress">
          <i style={{ width: `${items.length ? (done.length / items.length) * 100 : 0}%` }} />
        </div>
        <p>{items.length - done.length} items left — almost there.</p>
      </div>
      {grouped.map((group) => (
        <section className="shopping-group" key={group}>
          <h3>
            {group}
            <span>{items.filter((x) => x.c === group).length}</span>
          </h3>
          {items.map(
            (x, i) =>
              x.c === group && (
                <div key={x.n} className={`shopping-row ${done.includes(x.n) ? "done" : ""}`}>
                  <button
                    className="check-item"
                    onClick={() =>
                      setDone(done.includes(x.n) ? done.filter((d) => d !== x.n) : [...done, x.n])
                    }
                    aria-label={`${done.includes(x.n) ? "Uncheck" : "Check"} ${x.n}`}
                  >
                    <span className="checkbox">
                      {done.includes(x.n) && <Icon name="check" size={15} />}
                    </span>
                  </button>
                  <b>{x.n}</b>
                  <small>{i % 2 ? "1 pack" : "2 pcs"}</small>
                  <button
                    className="delete-item"
                    onClick={(event) => {
                      event.stopPropagation();
                      setItems(items.filter((item) => item.n !== x.n));
                      setDone(done.filter((name) => name !== x.n));
                      notify(`${x.n} removed`);
                    }}
                    aria-label={`Delete ${x.n}`}
                  >
                    <Icon name="trash" size={18} />
                  </button>
                </div>
              ),
          )}
        </section>
      ))}
      <div className="quick-add">
        <button
          onClick={() => document.querySelector<HTMLInputElement>(".quick-add input")?.focus()}
        >
          <Icon name="plus" />
        </button>
        <input
          value={value}
          onChange={(e) => setValue(e.target.value)}
          onKeyDown={(e) => e.key === "Enter" && addItem()}
          placeholder="Quick add an item..."
        />
        <button className="add-text" onClick={addItem}>
          Add
        </button>
      </div>
    </div>
  );
}

function Profile({ logout }: { logout: () => void }) {
  const [diet, setDiet] = useState("High protein");
  const [household, setHousehold] = useState(2);
  const [notifications, setNotifications] = useState(true);
  return (
    <div className="page">
      <TopBar subtitle="YOUR KITCHEN PROFILE" title="Hi, Alex" />
      <div className="profile-card">
        <div className="big-avatar">A</div>
        <h2>Alex Morgan</h2>
        <p>Home cook · 12 recipes saved</p>
        <div>
          <span>
            <b>8</b> meals cooked
          </span>
          <span>
            <b>2.4kg</b> food saved
          </span>
        </div>
      </div>
      <h2 className="small-title">Cooking preferences</h2>
      <div className="settings">
        <button onClick={() => setDiet(diet === "High protein" ? "Vegetarian" : "High protein")}>
          <span>Dietary preferences</span>
          <b>{diet}</b>
          <Icon name="arrow" />
        </button>
        <button onClick={() => setHousehold(household === 2 ? 4 : 2)}>
          <span>Household</span>
          <b>{household} people</b>
          <Icon name="arrow" />
        </button>
        <button onClick={() => setNotifications(!notifications)}>
          <span>Notifications</span>
          <b>{notifications ? "On" : "Off"}</b>
          <Icon name="arrow" />
        </button>
      </div>
      <button className="outline wide" onClick={logout}>
        Sign out
      </button>
    </div>
  );
}

function BottomNav({ page, navigate }: { page: Page; navigate: (p: Page) => void }) {
  const nav = [
    { p: "pantry", label: "Pantry" },
    { p: "recipes", label: "Recipes" },
    { p: "scan", label: "Scan" },
    { p: "shopping", label: "Shopping" },
    { p: "profile", label: "Profile" },
  ] as const;
  return (
    <nav className="bottom-nav">
      {nav.map(({ p, label }) => (
        <button
          key={p}
          className={`${page === p ? "active" : ""} ${p === "scan" ? "scan-nav" : ""}`}
          onClick={() => navigate(p)}
        >
          <span>
            <Icon name={p} size={p === "scan" ? 25 : 21} />
          </span>
          <small>{label}</small>
        </button>
      ))}
    </nav>
  );
}

export default function App() {
  const [authenticated, setAuthenticated] = useState(false);
  const [page, setPage] = useState<Page>("pantry");
  const [toast, setToast] = useState("");
  const [pantryItems, setPantryItems] = useState(initialIngredients);
  const [shoppingItems, setShoppingItems] = useState(initialShoppingItems);
  useEffect(() => {
    const showToast = (event: Event) => {
      setToast((event as CustomEvent<string>).detail);
      window.setTimeout(() => setToast(""), 2400);
    };
    const navigateFromControl = (event: Event) => setPage((event as CustomEvent<Page>).detail);
    window.addEventListener("app:toast", showToast);
    window.addEventListener("app:navigate", navigateFromControl);
    return () => {
      window.removeEventListener("app:toast", showToast);
      window.removeEventListener("app:navigate", navigateFromControl);
    };
  }, []);
  if (!authenticated)
    return (
      <div className="app-shell">
        <AuthScreen onEnter={() => setAuthenticated(true)} />
        {toast && <div className="toast">{toast}</div>}
      </div>
    );
  const navigate = (p: Page) => setPage(p);
  return (
    <div className="app-shell">
      {page === "pantry" && (
        <Pantry goChef={() => navigate("chef")} items={pantryItems} setItems={setPantryItems} />
      )}
      {page === "scan" && <Scanner onGenerate={() => navigate("chef")} />}
      {page === "chef" && <Chef onRecipe={() => navigate("detail")} />}
      {page === "recipes" && <Recipes onRecipe={() => navigate("detail")} />}
      {page === "detail" && (
        <RecipeDetail
          onBack={() => navigate("recipes")}
          addMissing={() => {
            setShoppingItems((current) => {
              const additions = [
                { n: "Cheddar cheese", c: "Dairy & alternatives" },
                { n: "Red onion", c: "Produce" },
              ].filter((addition) => !current.some((item) => item.n === addition.n));
              return [...current, ...additions];
            });
            notify("2 missing ingredients added");
            navigate("shopping");
          }}
          onCook={() => {
            setPantryItems((current) =>
              current.filter((item) => !["Free-range eggs", "Baby spinach"].includes(item.name)),
            );
            notify("Meal logged and used ingredients deducted");
            navigate("pantry");
          }}
        />
      )}
      {page === "shopping" && <Shopping items={shoppingItems} setItems={setShoppingItems} />}
      {page === "profile" && <Profile logout={() => setAuthenticated(false)} />}
      {page !== "detail" && <BottomNav page={page} navigate={navigate} />}
      {toast && <div className="toast">{toast}</div>}
    </div>
  );
}
