import { Link, Route, Routes } from "react-router";
import HomePage from "./pages/HomePage";
import ArticlePage from "./pages/ArticlePage";

function App() {
  return (
    <>
      <header>
        <nav>
          <ul>
            <li>
              <Link to="/">Home</Link>
            </li>
          </ul>
        </nav>
      </header>
      <main>
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/blog/:rawId" element={<ArticlePage />} />
        </Routes>
      </main>
    </>
  );
}

export default App;
