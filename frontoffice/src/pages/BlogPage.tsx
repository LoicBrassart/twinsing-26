import { useEffect, useState } from "react";
import { Link } from "react-router";

type Article = {
  id: number;
  title: string;
  createdAt: string;
};

export default function BlogPage() {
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
            <li key={article.id}>
              <Link to={`/blog/${article.id}`}>{article.title}</Link>
            </li>
          );
        })}
      </ul>
    </>
  );
}
