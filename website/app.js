function projectCard(project) {
  const article = document.createElement("article");
  article.className = `project-card accent-${project.accent}${project.featured ? " project-featured" : ""}`;

  const imageLink = document.createElement("a");
  const mediaStyle = ["phones", "browsers"].includes(project.mediaStyle) ? project.mediaStyle : "cover";
  imageLink.className = `project-visual media-${mediaStyle}`;
  imageLink.href = project.url;
  imageLink.setAttribute("aria-label", `Open ${project.name}`);
  const images = [{ src: project.image, alt: project.imageAlt }];
  if (mediaStyle !== "cover") {
    if (project.image2) images.push({ src: project.image2, alt: project.image2Alt || "" });
    if (project.image3) images.push({ src: project.image3, alt: project.image3Alt || "" });
  }
  if (mediaStyle === "cover") {
    const image = document.createElement("img");
    image.src = project.image;
    image.alt = project.imageAlt;
    image.loading = project.featured ? "eager" : "lazy";
    image.decoding = "async";
    imageLink.appendChild(image);
  } else {
    const gallery = document.createElement("span");
    const shotClass = mediaStyle === "phones" ? "phone-shot" : "browser-shot";
    gallery.className = `${mediaStyle === "phones" ? "phone" : "browser"}-gallery count-${images.length}`;
    images.forEach(({ src, alt }) => {
      const image = document.createElement("img");
      image.src = src;
      image.alt = alt;
      image.loading = project.featured ? "eager" : "lazy";
      image.decoding = "async";
      if (mediaStyle === "phones") {
        image.className = shotClass;
        gallery.appendChild(image);
      } else {
        const frame = document.createElement("span");
        frame.className = shotClass;
        frame.appendChild(image);
        gallery.appendChild(frame);
      }
    });
    imageLink.appendChild(gallery);
  }

  const body = document.createElement("div");
  body.className = "project-body";
  const type = document.createElement("p");
  type.className = "project-type";
  type.textContent = project.type;
  const title = document.createElement("h3");
  const titleLink = document.createElement("a");
  titleLink.href = project.url;
  titleLink.textContent = project.name;
  title.appendChild(titleLink);
  const description = document.createElement("p");
  description.className = "project-description";
  description.textContent = project.description;
  const visit = document.createElement("a");
  visit.className = "project-link";
  visit.href = project.url;
  visit.innerHTML = "Open in browser <span aria-hidden=\"true\">↗</span>";
  body.append(type, title, description);
  const stores = document.createElement("div");
  stores.className = "store-links";
  const iosUrl = project.iosUrl ?? PROJECTS.find(entry => entry.id === project.id)?.iosUrl;
  if (project.url !== iosUrl && project.url !== project.androidUrl) stores.append(visit);
  for (const [url, host, asset, label] of [
    [iosUrl, "apps.apple.com", "app-store.svg", "Download on the App Store"],
    [project.androidUrl, "play.google.com", "google-play.png", "Get it on Google Play"]
  ]) {
    if (!url || !url.startsWith(`https://${host}/`)) continue;
    const link = document.createElement("a");
    link.href = url;
    const badge = document.createElement("img");
    badge.src = "/assets/" + asset;
    badge.alt = label + ": " + project.name;
    if (host === "play.google.com") badge.className = "play-badge";
    link.append(badge);
    stores.append(link);
  }
  body.append(stores);
  article.append(imageLink, body);
  return article;
}

const grid = document.querySelector("#project-grid");

function renderProjects(projects) {
  if (!grid) return;
  grid.replaceChildren();
  projects.filter((project) => project.published).forEach((project) => grid.appendChild(projectCard(project)));
}

renderProjects(PROJECTS);

fetch("api/projects.php", { headers: { Accept: "application/json" } })
  .then((response) => response.ok ? response.json() : Promise.reject(new Error("catalog unavailable")))
  .then((data) => { if (Array.isArray(data.projects)) renderProjects(data.projects); })
  .catch(() => { /* The bundled catalog remains visible if the API is unavailable. */ });
