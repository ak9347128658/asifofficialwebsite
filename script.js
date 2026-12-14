/* Asif Khan — portfolio interactions (no framework) */
(function () {
  "use strict";

  /* ---------- YouTube data (channel: DevDynamoAk · @asifkhan-rb8tl) ---------- */
  const VIDEOS = {
    course: [
      ["jTSW4YrS0rM", "AWS Lambda, Azure Functions & Your Own Servers: Python Course Intro", "EP 1"],
      ["FfOZPMyahQ4", "Terraform & Docker Setup for Python Serverless: venv + pskit Studio", "EP 2"],
      ["q8U2ungveJk", "AWS Access Key Setup: Create an IAM User & Configure the AWS CLI", "EP 3"],
      ["aX8ijJ1AZ0c", "AWS Lambda Python Tutorial: HTTP, SQS & S3 Triggers", "EP 4"],
      ["dkBBWfvcc8Y", "AWS S3 Trigger Tutorial: Run Python From an Existing Bucket", "EP 5"],
      ["Gce0VqT4024", "AWS Step Functions Tutorial: Build a Python Workflow Visually", "EP 6"],
      ["WcbSxGWC0Fc", "Deploy AWS Lambda With Terraform: Plan, Test, Logs & Cleanup", "EP 7"],
      ["G2Q5eszzW8I", "Move AWS Lambda to Azure Functions Without Changing Code", "EP 8"],
      ["9lJbXi1Dm44", "Self-Hosted Serverless on Your Own Server: Python, Redis & MinIO", "EP 9"],
      ["OcUfWK3oMF0", "Docker Swarm Cluster + Nginx Load Balancer for Python Functions", "EP 10"],
      ["qJ3oTp1VZMw", "Self-Hosted SQS, S3 & Secrets Manager: Run AWS Code On-Prem", "EP 11"],
      ["LalOOx8fy0c", "PostgreSQL Read Replicas in One Click: pgpool-II Setup", "EP 12"]
    ],
    dev: [
      ["QbBKgRarAN0", "Ultimate Serverless TypeScript Guide: Build & Deploy with AWS Lambda"],
      ["zn1IXePH75I", "Master AWS Lambda with Python & SAM Framework: Complete Guide"],
      ["BG9Bzibrau4", "Master AWS Lambda Step Functions with Python: Serverless Workflow Tutorial"],
      ["nXihIef-bQo", "Building High-Performance React Applications with TanStack Query"],
      ["--UnNdYQ-Z4", "Day 1: TypeORM Tutorial — Setup & Introduction with PostgreSQL & TypeScript"],
      ["-JLhoEa4axg", "Day 2: TypeORM Entities & Columns — PostgreSQL + TypeScript"],
      ["rkV5shAd_8w", "Day 3: TypeORM CRUD Operations & Repositories"],
      ["en-rgAwPHOA", "Master GitHub Actions: Automate Your Workflow"],
      ["xC17qnd508U", "Master Jenkins CI/CD: Beginner to Expert Tutorial"],
      ["ezBKOyw0Am0", "How to Map AWS Lambda to a GoDaddy Domain with API Gateway"],
      ["L6qoBaj7zCQ", "AWS ACM Integration: Secure Connections Step by Step"],
      ["d_YEWPS0BLA", "Push Code Like a Pro: GitHub Desktop Tutorial"]
    ],
    befocus: [
      ["w8BcAU58RZQ", "BeFocus App: Block Reels, Shorts & Adult Sites — Full Walkthrough (Android)"],
      ["wh33nQXB7uE", "Reels ki Lat Chodo! BeFocus App se Reels, Shorts & Apps Block Karo"],
      ["8q6r0m1JFRs", "How to Stop Your Child's Reels & Shorts Addiction — Free Parental Control Setup"],
      ["sVI6pS7tYGQ", "Dopamine Detox: Quit Porn & Stop Doomscrolling (Lock Your Phone)"],
      ["QtPZ5E79jTQ", "Kids Addicted to Screens? A Parent's Guide to Screen Time"],
      ["PulbbqrFfDA", "Why Is Social Media FREE? You Are the Product — Documentary"]
    ]
  };

  const grid = document.getElementById("yt-grid");
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));

  function renderVideos(key) {
    grid.innerHTML = VIDEOS[key].map(([id, title, ep]) => `
      <article class="yt-item">
        <button class="yt-thumb" data-id="${id}" aria-label="Play: ${esc(title)}">
          <img src="https://i.ytimg.com/vi/${id}/hqdefault.jpg" alt="" loading="lazy" width="480" height="360">
          ${ep ? `<span class="ep">${ep}</span>` : ""}
          <span class="play"><i data-lucide="play"></i></span>
        </button>
        <h3>${esc(title)}</h3>
      </article>`).join("");
    if (window.lucide) lucide.createIcons();
  }

  // Click-to-load: swap the thumbnail for a real YouTube iframe
  grid.addEventListener("click", (e) => {
    const btn = e.target.closest(".yt-thumb");
    if (!btn || btn.querySelector("iframe")) return;
    const id = btn.dataset.id;
    const iframe = document.createElement("iframe");
    iframe.src = `https://www.youtube-nocookie.com/embed/${id}?autoplay=1&rel=0`;
    iframe.title = btn.getAttribute("aria-label");
    iframe.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share";
    iframe.allowFullscreen = true;
    iframe.referrerPolicy = "strict-origin-when-cross-origin";
    btn.innerHTML = "";
    btn.appendChild(iframe);
  });

  document.querySelectorAll(".yt-tabs button").forEach((tab) => {
    tab.addEventListener("click", () => {
      document.querySelectorAll(".yt-tabs button").forEach((t) => t.setAttribute("aria-selected", String(t === tab)));
      renderVideos(tab.dataset.tab);
    });
  });
  renderVideos("course");

  /* ---------- Theme toggle ---------- */
  const root = document.documentElement;
  const store = {
    get() { try { return localStorage.getItem("theme"); } catch (_) { return null; } },
    set(v) { try { localStorage.setItem("theme", v); } catch (_) {} }
  };
  const saved = store.get();
  if (saved) root.setAttribute("data-theme", saved);
  document.getElementById("theme-toggle").addEventListener("click", () => {
    const current = root.getAttribute("data-theme") ||
      (matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark");
    const next = current === "dark" ? "light" : "dark";
    root.setAttribute("data-theme", next);
    store.set(next);
  });

  /* ---------- Mobile menu ---------- */
  const menuBtn = document.getElementById("menu-btn");
  const links = document.getElementById("nav-links");
  menuBtn.addEventListener("click", () => {
    const open = links.classList.toggle("open");
    menuBtn.setAttribute("aria-expanded", String(open));
  });
  links.addEventListener("click", (e) => {
    if (e.target.closest("a")) { links.classList.remove("open"); menuBtn.setAttribute("aria-expanded", "false"); }
  });

  /* ---------- Active nav link on scroll ---------- */
  const navMap = new Map([...links.querySelectorAll("a")].map((a) => [a.getAttribute("href").slice(1), a]));
  const spy = new IntersectionObserver((entries) => {
    entries.forEach((en) => {
      if (en.isIntersecting && navMap.has(en.target.id)) {
        navMap.forEach((a) => a.classList.remove("active"));
        navMap.get(en.target.id).classList.add("active");
      }
    });
  }, { rootMargin: "-45% 0px -50% 0px" });
  document.querySelectorAll("section[id]").forEach((s) => spy.observe(s));

  /* ---------- Reveal on scroll ---------- */
  const reveal = new IntersectionObserver((entries) => {
    entries.forEach((en) => { if (en.isIntersecting) { en.target.classList.add("in"); reveal.unobserve(en.target); } });
  }, { threshold: 0.12 });
  document.querySelectorAll(".card, .stack-group, .timeline > li, .kota, .section-head").forEach((el) => {
    el.classList.add("reveal");
    reveal.observe(el);
  });

  /* ---------- Lighting: cursor spotlight on cards ---------- */
  document.addEventListener("pointermove", (e) => {
    const el = e.target.closest && e.target.closest(".spot");
    if (!el) return;
    const r = el.getBoundingClientRect();
    el.style.setProperty("--mx", (e.clientX - r.left) + "px");
    el.style.setProperty("--my", (e.clientY - r.top) + "px");
  }, { passive: true });

  /* ---------- Nav glass on scroll ---------- */
  const nav = document.querySelector(".nav");
  const onScroll = () => nav.classList.toggle("scrolled", window.scrollY > 12);
  onScroll();
  window.addEventListener("scroll", onScroll, { passive: true });

  document.getElementById("year").textContent = new Date().getFullYear();
  if (window.lucide) lucide.createIcons();
})();
