import { useEffect, useState } from "react";
import { Link } from "react-router";
import type { Log } from "../types/Log";

export default function HomePage() {
  const [articles, setArticles] = useState<Log[]>([]);

  useEffect(() => {
    async function fetchData() {
      const rawData = await fetch("http://localhost:5193/articles");
      const cleanData = (await rawData.json()) as Log[];
      setArticles(cleanData);
    }
    fetchData();
  }, []);

  return (
    <>
      <h1>Welcome Home !</h1>
      {articles.map((article) => {
        return (
          <p key={article.id}>
            <Link to={`/${article.id}`}>{article.title}</Link>
          </p>
        );
      })}
    </>
  );
}
