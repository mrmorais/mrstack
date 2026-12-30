# mrstack

Marketplace pessoal de plugins para [Claude Code](https://claude.com/claude-code).

```
/plugin marketplace add mrmorais/mrstack
/plugin install pstack@mrstack
/plugin install mattpocock-skills@mrstack
/plugin install spec-kitty@mrstack
```

## Plugins

| Plugin | Origem | Como é distribuído |
| --- | --- | --- |
| `pstack` | [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack), de Lauren Tan | Aponta para o upstream |
| `mattpocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills), de Matt Pocock | Aponta para o upstream |
| `spec-kitty` | [open-kitty/spec-kitty](https://github.com/open-kitty/spec-kitty) | Cópia da versão 3.2.7 em `plugins/spec-kitty` |

O `spec-kitty` precisa do CLI: `pipx install spec-kitty-cli==3.2.7`.

Instalados como plugin, os comandos ganham prefixo e trocam o ponto por hífen: `/spec-kitty.specify` vira `/spec-kitty:spec-kitty-specify`.

## Atualizar o spec-kitty

O upstream não publica o plugin pronto, então ele é gerado a partir do pacote no PyPI (requer `uv`):

```
scripts/build-spec-kitty.sh 3.2.7
```

O script junta os comandos `spec-kitty.*` do bundle oficial com as demais skills do pacote. Ao mudar de versão, confira a licença: a 3.2.7 é MIT, mas a branch principal do upstream já está em EUPL-1.2.

## Licenças

Cada plugin mantém a licença do seu autor. A do Spec Kitty está em `plugins/spec-kitty/LICENSE`.
