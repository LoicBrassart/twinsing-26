import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router";
import type { Log } from "../types/Log";
import { toast } from "react-toastify";

export default function LogPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [article, setArticle] = useState<Log | null>(null);

  useEffect(() => {
    async function fetchData() {
      const rawData = await fetch(`http://localhost:5193/articles/${id}`);
      const cleanData = (await rawData.json()) as Log;
      setArticle(cleanData);
    }
    fetchData();
  }, []);

  const hDeleteLog = async () => {
    if (confirm("Etes vous sur de vouloir supprimer cet article ?")) {
      await fetch(`http://localhost:5193/articles/${id}`, {
        method: "DELETE",
      });
      navigate("/");
      toast("Article supprimé avec succès !");
    }
    // sinon
    //   🤷
  };

  if (article === null) {
    return <p>Waiting for Log n°{id}...</p>;
  }

  return (
    <article>
      <h2>
        {article.title} (n°{id})<button onClick={hDeleteLog}>X</button>
        <Link to={`/edit-log/${id}`}>📝</Link>
      </h2>
      <h3>{article.date}</h3>
      <p>{article.content}</p>
    </article>
  );
}
