import { Link, Route, Routes } from "react-router";
import BlogPage from "./pages/BlogPage";
import ArticlePage from "./pages/ArticlePage";
import HomePage from "./pages/HomePage";
import SearchPage from "./pages/SearchPage";

function App() {
  return (
    <>
      <header>
        <nav>
          <ul>
            <li>
              <Link to="/">Home</Link>
            </li>
            <li>
              <Link to="/blog">Blog</Link>
            </li>
            <li>
              <Link to="/search">Chanter</Link>
            </li>
          </ul>
        </nav>
      </header>
      <main>
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/search" element={<SearchPage />} />
          <Route path="/blog" element={<BlogPage />} />
          <Route path="/blog/:rawId" element={<ArticlePage />} />
        </Routes>
      </main>
    </>
  );
}

export default App;
