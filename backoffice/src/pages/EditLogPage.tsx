import { useEffect, useState, type SubmitEvent } from "react";
import { useParams } from "react-router";
import type { Log } from "../types/Log";

export default function EditLogPage() {
  const { id } = useParams();
  const [article, setArticle] = useState<Log | null>(null);

  useEffect(() => {
    async function fetchData() {
      const rawData = await fetch(`http://localhost:5193/articles/${id}`);
      const cleanData = (await rawData.json()) as Log;
      setArticle(cleanData);
    }
    fetchData();
  }, []);

  const hSubmit = (evt: SubmitEvent) => {
    evt.preventDefault();
    const formData = new FormData(evt.target);
    const data = Object.fromEntries(formData);

    fetch(`http://localhost:5193/articles/${id}`, {
      method: "PUT",
      body: JSON.stringify(data),
      headers: { "Content-type": "application/json" },
    });
  };

  if (article === null) {
    return <p>Waiting for Log n°{id}...</p>;
  }

  return (
    <form onSubmit={hSubmit}>
      <label>
        Titre
        <input type="text" name="title" defaultValue={article.title} />
      </label>
      <label>
        Contenu
        <textarea name="content" defaultValue={article.content}></textarea>
      </label>
      <input type="submit" value="Enregistrer" />
    </form>
  );
}
