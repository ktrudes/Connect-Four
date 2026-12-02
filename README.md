# Ligue 4 (Connect Four) em Flutter

Jogo de Connect Four com as regras do jogo original: grade de 7 colunas por 6 linhas, a peça cai até a casa livre mais baixa, vence quem alinhar quatro peças na horizontal, vertical ou diagonal, tabuleiro cheio sem vencedor é empate. Modos: dois jogadores no mesmo aparelho, ou contra o computador (fácil e difícil).

## Primeira execução (VSCode)

Instale o Flutter e a extensão Flutter/Dart no VSCode. Na pasta do projeto:

```
(o projeto já foi criado; pule este passo)
flutter pub get
flutter test
flutter run -d chrome
```

O primeiro comando só gera as pastas de plataforma e os ícones padrão; ele não sobrescreve `lib/` nem `web/index.html`.

## Build de produção

```
flutter build web --release --no-web-resources-cdn
```

## Publicar o staging

```
git init -b main
git add . && git commit -m "Ligue 4"
gh repo create SEU-REPO --private --source=. --push
```

Depois, em Settings > Pages do repositório, escolha "GitHub Actions" como fonte. O workflow `.github/workflows/deploy.yml` roda análise, testes, build e publica.

## Acessibilidade

- Cada coluna é um botão com nome falado ("Coluna 3, 4 casas livres, última peça vermelha").
- Teclado: Tab ou setas escolhem a coluna, Enter ou Espaço soltam, teclas 1 a 7 soltam direto. Anel de foco visível.
- As peças se distinguem por forma (anel x ponto) e não só por cor.
- O status da partida é uma região "live" lida por leitores de tela.
- Respeita "reduzir movimento" e tema claro/escuro do sistema.

## TODOs (preciso de você)

- TODO(autor): nome ou crédito a exibir na página (não inventei nenhum).
- TODO(repo): usuário do GitHub e nome do repositório.
- TODO(hospedagem): GitHub Pages em repositório privado exige plano pago (Pro/Team). Confirmar esse plano ou escolher Cloudflare Pages, Netlify ou Firebase Hosting.
- TODO(fonte): escolher e fornecer uma fonte com licença para empacotar (evita troca de fonte e deslocamento de layout no carregamento). Hoje usa a fonte padrão do Flutter.
- TODO(ícone): ícone e favicon próprios (o `flutter create` gera os padrões do Flutter).
- TODO(domínio): URL final, se houver, para canonical e Open Graph.
- TODO(medição): rodar Lighthouse (mobile) no staging e conferir os 90+.
