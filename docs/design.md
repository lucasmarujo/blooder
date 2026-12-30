# Design do Blooder

A experiência de uso é a segunda prioridade do projeto. A primeira é o desempenho. Quando as duas brigarem, a tela muda até caber na meta.

![Tela de containers no tema escuro](assets/tela-escura.png)

## Regras

1. **O nome do container vem primeiro.** Imagem, portas e números ficam em segundo plano.
2. **Vermelho é da marca.** Aparece na logo, no item ativo do menu e na ação principal. Erro usa coral, para não parecer marca.
3. **Cor nunca fala sozinha.** Todo estado tem um texto ao lado, e "Parado" também muda a forma do ponto.
4. **Ações visíveis.** Parar, iniciar e reiniciar ficam na linha, sem esconder até passar o mouse.
5. **Apagar pergunta antes.** `Esc` cancela a pergunta.
6. **Movimento só quando algo muda.** Nada anima com a janela parada.
7. **Só o visível é desenhado.** Listas usam `v.list`.
8. **Falta espaço, some o menos importante:** primeiro CPU e memória, depois portas.

## Medidas

| Item | Valor |
|---|---|
| Menu lateral | 212 pt |
| Painel de detalhes | 340 pt |
| Linha de container | 52 pt |
| Linha de projeto | 40 pt |
| Botões e busca | 32 pt de altura |
| Cantos | 8 pt; cartões, 10 pt |
| Título, nome, texto | 24, 13,5 e 12,5 pt |

As cores dos dois temas ficam em `pkg/app/theme.blood`.

## Teclado

| Tecla | Ação |
|---|---|
| `Tab` e `Shift+Tab` | Andar pelos botões |
| `Enter` ou espaço | Apertar o botão |
| `Ctrl+F` ou `Cmd+F` | Buscar |
| Setas para cima e para baixo | Trocar de item |
| `Page Up`, `Page Down`, `Home`, `End` | Rolar a lista |
| `Esc` | Cancelar a pergunta ou fechar os detalhes |

Tudo que dá para apertar tem nome para o leitor de tela. Um teste automático falha se aparecer um botão sem nome.

## Referências

As bibliotecas abaixo são para React e CSS. O Blooder é nativo, então nenhum código delas entrou no projeto. Só os desenhos dos ícones do Lucide foram convertidos.

| Referência | O que aproveitamos |
|---|---|
| [Ant Design](https://ant.design/components/table) | Tabela com densidade própria para trabalho e textos em três níveis |
| [BoardUI](https://boardui.com) | Menu lateral com busca, contadores e coluna de estado |
| [Evil Charts](https://evilcharts.com) | Gráfico de área com degradê |
| [Transitions.dev](https://transitions.dev) | Entrada suave do painel e nada de animação sem motivo |
| [Lucide](https://lucide.dev) | Ícones |

As opções para agentes de IA (AffectUI e Arc UI) ficaram de fora porque o Blooder não tem essa função. beUI foi lida, mas não trazia medidas para reaproveitar. As outras da lista original ainda não foram consultadas.

## Ícones

`pkg/app/icons.blood` é gerado. Para incluir um ícone, acrescente o nome em `tools/lucide.py` e rode, com os SVGs do pacote `lucide-static` 1.96.0:

```sh
python tools/lucide.py PASTA_DOS_SVGS pkg/app/icons.blood
```

A licença do Lucide está em `pkg/app/licenses/LUCIDE.txt` e precisa ir junto com o app.

## Medições

Em [medicoes.md](medicoes.md).

## Dados

- A lista vem inteira uma vez. Depois, só quando o Docker avisa que algo mudou, no máximo uma vez por segundo.
- CPU e memória são lidas a cada 2 segundos, dos containers rodando que aparecem na tela e do que está aberto ao lado.
- O total embaixo de "CPU" e "Memória" soma todos os containers rodando. Os que estão fora da tela são lidos em rodízio, até 32 por vez, para não pesar. Até todos terem sido lidos, aparece "…".
- Um botão apertado vira "Aguarde…" até o Docker confirmar. Se ele recusar, o motivo aparece num aviso.
- Remover só aparece com o container parado, pede confirmação, não força e não apaga volumes.
- Sem Docker, o app tenta de novo sozinho, com espera de 1 a 15 segundos.
- O app só aceita Docker local. Endereços `tcp://` e `ssh://` são recusados.
- Com a janela minimizada, as medições param.
- O tema escolhido fica guardado.
- `app demo 1000` abre com dados de exemplo e mais 1.000 containers inventados.

## Falta

- Ouvir o app inteiro com um leitor de tela de verdade. Hoje só os nomes são conferidos.
- Interface em inglês, se for decidido.
