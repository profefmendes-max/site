# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Visão geral

Site pessoal de uma página (landing page) de Eduardo Fernando Mendes — consultor e educador em IA aplicada aos negócios (Instituto EDUSIA). Todo o site é **um único arquivo**: `index.html`, com CSS em `<style>` e JavaScript puro em `<script>`, sem dependências, sem build, sem testes e sem gerenciador de pacotes. O único recurso externo é o Google Fonts (Fraunces + Inter).

Funciona abrindo `index.html` direto no navegador (`file://`). Para testar com servidor local, se preferir:

```powershell
python -m http.server 8000
```

## Publicação (deploy automático)

O site fica em https://efmendes.com.br (e `www`), servido por uma VPS da Hostinger (srv882518, IP 78.142.242.164) com Easypanel — projeto `site`, serviço `sitepessoal`. O Easypanel puxa este repositório (público, branch `main`) pela fonte **Git** e monta a imagem com o `Dockerfile` (nginx servindo o `index.html` na porta 80).

Todo `git push` na `main` dispara um webhook do GitHub para a URL de deploy do Easypanel, e o site atualiza sozinho em poucos segundos. Ou seja: **publicar = commit + push**. Não há outro passo. O DNS do domínio é gerenciado na Hostinger; os domínios do serviço no Easypanel apontam para a porta 80 — se trocar o servidor web do `Dockerfile`, mantenha a porta 80 ou ajuste os domínios no Easypanel.

## Cuidado: o arquivo tem ~6 MB

Todas as fotos (retratos e galerias dos eventos — ~40 JPEGs) estão embutidas como `data:image/jpeg;base64,...`. **Não leia o `index.html` inteiro**: estoura o contexto. Para ver a estrutura, gere uma cópia com os data URIs substituídos e leia essa cópia:

```bash
sed -E 's/data:[^"'"'"')]{200,}/DATAURI/g' index.html > /tmp/idx.txt
```

Para editar, use `Edit` com trechos únicos de texto (nunca reescreva o arquivo com `Write`, que perderia as imagens). O arquivo tem ~1000 linhas; as linhas com base64 são enormes, então leia por intervalo (`offset`/`limit`) evitando-as.

## Estrutura do `index.html`

1. `<head>`: metatags SEO/Open Graph (o `og:image` está pendente — um comentário indica onde adicionar a URL absoluta ao publicar).
2. `<style>`: tokens em `:root` (paleta grafite `#1E2329`, off-white `#F5F3EF`, concreto `#C9C6C1`, acento `#1F6F8B`; `--accent-on-dark` só para texto sobre fundo grafite, por contraste AA). Seções do CSS numeradas na mesma ordem das seções do HTML. Breakpoints: 1024px, 767px, 400px. A textura do hero é SVG inline (`feTurbulence`).
3. `<body>`: seções numeradas em comentários — 1 Cabeçalho, 2 Hero, 3 Números, 4 Sobre (`#sobre`), 5 Atuação (`#atuacao`), 6 Eventos (`#eventos`), 7 Trajetória, 8 Formação (`#formacao`), 9 Contato (`#contato`), 10 Rodapé, e o Lightbox.
4. `<script>` (IIFE em ES5 — `var`, sem arrow functions):
   - **`EVENTOS`**: array que gera os cartões da seção Eventos (o `<ul id="events-grid">` vem vazio no HTML). Cada item: `{ nome, cidade, tipo, capa: {src, w, h}, fotos: [{src, w, h, alt}] }`. Para adicionar um evento, inclua um objeto aqui; `src` pode ser base64 ou caminho de arquivo. O `alt` da primeira foto é reutilizado na capa.
   - Menu hambúrguer, link ativo via `IntersectionObserver`, animação `.reveal` (só ativa com a classe `js` no `<html>`), contadores animados (`.count` com `data-target`/`data-decimals`, decimal com vírgula).
   - Lightbox acessível: foco preso (Tab), Esc/setas, swipe no toque, pré-carrega a próxima foto e devolve o foco ao fechar.

## Convenções

- Texto em pt-BR. Conteúdo ainda não confirmado usa o marcador `[A PREENCHER: ...]`; o JS aplica a classe `.pending` (destaque amarelo proposital) a valores dinâmicos nesse formato. Não invente dados biográficos — use o marcador.
- Acessibilidade é requisito: `alt` descritivo em toda foto, `aria-label`/`aria-labelledby` nas seções, `:focus-visible`, skip link e suporte a `prefers-reduced-motion` (desliga animações e contadores). Mantenha ao adicionar elementos.
- Novas cores entram como variável em `:root`, não como valor solto.
- Links de WhatsApp usam `wa.me` com mensagem pré-preenchida URL-encoded.
