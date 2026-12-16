import { useEffect, useState } from "react";
import { Link } from "react-router";

type Article = {
  id: number;
  title: string;
  createdAt: string;
};

export default function HomePage() {
  const [articles, setArticles] = useState<Article[]>([]);

  useEffect(() => {
    async function fetchData() {
      const rawData = await fetch("http://localhost:5193/articles");
      const data = await rawData.json();
      setArticles(data);
    }
    fetchData();
  }, []);

  return (
    <>
      <h1>Blog</h1>
      <ul>
        {articles.map((article) => {
          return (
            <li>
              <Link to={`/blog/${article.id}`}>{article.title}</Link>
            </li>
          );
        })}
      </ul>
    </>
  );
}
