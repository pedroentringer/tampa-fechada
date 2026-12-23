# Tampa Fechada

Botão nativo na Central de Controle do macOS para escolher se o Mac dorme ou continua acordado com a tampa fechada, sem precisar do terminal.

Faz o mesmo que `sudo pmset -a disablesleep 1` (fica acordado) e `sudo pmset -a disablesleep 0` (dorme).

> **Atenção:** ligado, o Mac não dorme em nenhuma situação, nem na bateria. Desligue antes de guardá-lo na mochila: ele pode esquentar e descarregar.

## Requisitos

- macOS 26 ou mais novo
- Xcode 26 ou mais novo
- Usuário administrador, para instalar o helper

Não precisa de conta de desenvolvedor da Apple: o app é assinado localmente.

## Instalar

```bash
git clone https://github.com/pedroentringer/tampa-fechada.git
cd tampa-fechada
./install.sh
```

Depois, abra a **Central de Controle**, clique em **Editar Controles**, procure por **Tampa fechada** e arraste para onde quiser.

## Desinstalar

```bash
./uninstall.sh
```

Também volta o Mac para o padrão, que é dormir com a tampa fechada.

## Como funciona

| Pasta | O que é |
| --- | --- |
| `Controle` | O botão da Central de Controle, feito com WidgetKit (`ControlWidget`) |
| `App` | Janela com o mesmo botão; é o app que carrega o controle |
| `Helper` | Serviço do `launchd` que roda como root e chama o `pmset` |
| `Shared` | Leitura do estado e comunicação com o helper |

Mudar essa configuração exige root, e um controle roda em sandbox. Por isso ele pede a mudança por XPC ao helper, que o `launchd` só inicia quando é chamado.

O helper só liga ou desliga o `disablesleep` e só atende o usuário que está na sessão gráfica. Qualquer programa rodando nesse usuário consegue pedir essa mudança, mas nenhuma outra.

O estado mostrado é lido do próprio macOS, então uma mudança feita pelo terminal também conta.
