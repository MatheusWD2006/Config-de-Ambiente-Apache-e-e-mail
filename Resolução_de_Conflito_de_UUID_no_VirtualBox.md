# Como Resolver Conflito de UUID no VirtualBox

Quando duas máquinas virtuais são criadas a partir de uma cópia da mesma imagem base (`.vdi`), ambas compartilham o mesmo identificador único universal (**UUID**). O VirtualBox bloqueia ou sobrescreve máquinas que possuem discos com o mesmo UUID, impedindo que rodem simultaneamente.

Este guia mostra como gerar um novo UUID para um dos discos virtuais e registrar a máquina corretamente sem perder os dados instalados. No final (**Passo 4**), há também a correção do `apt-get` para VMs com Debian 11, que deixou de funcionar por falta de suporte.

---

## Passo 1: Preparar as Pastas e Limpar Registros Conflitantes

1. Feche completamente o **VirtualBox**.
2. Certifique-se de que as duas máquinas virtuais estejam em pastas separadas no seu computador (por exemplo: `C:\VMs\Servidor_01\` e `C:\VMs\Servidor_02\`).
3. Abra o VirtualBox. Se alguma das máquinas duplicadas já estiver listada no painel esquerdo e causando erro, clique com o botão direito sobre ela e selecione **Remover > Apenas remover** *(cuidado para não escolher "Apagar todos os arquivos")*.

---

## Passo 2: Gerar um Novo UUID para o Disco Virtual (`.vdi`)

Você deve alterar o UUID de **apenas um** dos discos virtuais (mantendo o outro intacto).

1. Abra o **Prompt de Comando (CMD)** ou **PowerShell** no Windows.
2. Execute o comando `VBoxManage.exe` apontando para o caminho do arquivo `.vdi` (o arquivo maior da pasta, que representa o disco rígido virtual):

```cmd
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" internalcommands sethduuid "C:\Caminho\Para\Sua_VM\disco_virtual.vdi"
```

> **Dica para evitar erros de digitação:** Digite ou cole o comando até `sethduuid ` (deixando um espaço no final), arraste o arquivo `.vdi` direto da pasta para dentro da janela preta do terminal e pressione **Enter**.

3. Confirme se o terminal exibiu a mensagem de sucesso com o novo identificador gerado:
   ```text
   UUID changed to: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
   ```

*(Opcional: como você criará uma nova máquina apontando para esse disco, os arquivos antigos `.vbox`, `.vbox-prev` e a pasta `Logs` que estavam junto com esse `.vdi` podem ser descartados, mantendo apenas o arquivo `.vdi` na pasta — desde que não haja subpastas de Snapshots).*

---

## Passo 3: Criar a Nova VM Escolhendo o Disco Virtual Existente

Como todo o sistema operacional e os programas já estão instalados dentro do arquivo `.vdi`, basta criar uma nova máquina virtual e conectá-la a esse disco atualizado:

1. No VirtualBox, clique no botão **Novo** (*New*) no menu superior.
2. Preencha as informações básicas da máquina:
   - **Nome (VM Name):** Digite um nome identificador (ex: `Servidor_Secundario`).
   - **Pasta da Máquina (VM Folder):** Pode manter o diretório padrão sugerido pelo VirtualBox (onde ficarão salvos os novos arquivos de configuração `.vbox` e logs).
   - **Imagem ISO (ISO Image):** Deixe em branco (**`<não selecionado>`**), pois o sistema já está instalado no disco `.vdi`.
   - **Tipo / Distribuição / Versão:** Selecione o sistema operacional correspondente ao disco (ex: **Linux** / **Debian (64-bit)**).
3. Na seção **Hardware Virtual** (*Specify Virtual Hardware*):
   - Defina a **Memória Base (RAM)** e a quantidade de **Processadores (CPUs)** adequadas para a máquina.
4. Na seção **Disco Rígido Virtual** (*Specify Virtual Hard Disk*):
   - Marque a opção **Utilizar um arquivo de disco rígido virtual existente** (*Use an Existing Virtual Hard Disk File*).
   - Clique no ícone de pasta ao lado do campo para abrir o **Seletor de Mídia Virtual**.
   - Clique em **Acrescentar** (*Add*), navegue até a pasta onde está o arquivo `.vdi` cujo UUID foi alterado, selecione-o e clique em **Abrir** e depois em **Escolher** (*Choose*).
5. Clique em **Finalizar** (*Finish*).

A nova máquina virtual aparecerá na lista do VirtualBox pronta para ser iniciada lado a lado com a máquina original, sem conflitos de disco.

---

## Passo 4: Corrigir o `apt-get` no Debian 11 (erro `404 Not Found`)

Depois que a VM inicia, o `apt-get update` ou o `apt-get install` pode mostrar erros como `404 Not Found` nos endereços `deb.debian.org` ou `security.debian.org`. O motivo é que o **Debian 11 (bullseye) saiu do suporte em 31/08/2026** e os pacotes foram movidos para o `archive.debian.org`. A correção é trocar o endereço do repositório no arquivo `/etc/apt/sources.list`.

> **Antes de começar:**
> - A VM precisa ter acesso à internet (placa em **NAT** ou, na rede interna, a infra com o NAT funcionando).
> - Faça tudo logado como **root** (o prompt termina em `#`, por exemplo `root@mail:~#`).
> - O `--fix-missing` não resolve esse erro, porque o problema é o endereço do repositório, e não os pacotes.

**Como o arquivo deve ficar no final** (só **uma** linha ativa, as demais comentadas com `#`):

```text
# deb cdrom:[Debian GNU/Linux 11.3.0 _Bullseye_ - Official Multi-architecture amd64/i386 NETINST #1 20220326-11:22]/ bullseye main

#deb cdrom:[Debian GNU/Linux 11.3.0 _Bullseye_ - Official Multi-architecture amd64/i386 NETINST #1 20220326-11:22]/ bullseye main

#deb http://deb.debian.org/debian/ bullseye main
deb [check-valid-until=no] http://archive.debian.org/debian/ bullseye main
#deb-src http://deb.debian.org/debian/ bullseye main

#deb http://security.debian.org/debian-security bullseye-security main
#deb-src http://security.debian.org/debian-security bullseye-security main
```

> O `[check-valid-until=no]` evita o erro de "Release file expired", comum nos arquivos antigos. Os pacotes usados no trabalho estão todos no `main`, então não é preciso acrescentar mais nada.

Escolha **uma** das duas abordagens abaixo: a **A** (pelo VI) se o `vi` estiver instalado, e a **B** (por terminal) se ele não estiver.

---

### Abordagem A: Pelo VI (modo de inserção)

1. Abra o arquivo no VI:

   ```text
   vi /etc/apt/sources.list
   ```

   > Se aparecer `vi: comando não encontrado`, o VI não está instalado: use a **Abordagem B**.

2. O VI abre em **modo normal**: nesse modo o teclado **não digita texto**, cada tecla é um comando. Para escrever, é preciso entrar no **modo de inserção** apertando **`i`**. Quando isso acontece, aparece `-- INSERÇÃO --` no canto inferior esquerdo da tela. Para voltar ao modo normal, aperte **`Esc`**.

3. **Desative as quatro linhas antigas** colocando `#` no começo de cada uma:
   - `deb http://deb.debian.org/debian/ bullseye main`
   - `deb-src http://deb.debian.org/debian/ bullseye main`
   - `deb http://security.debian.org/debian-security bullseye-security main`
   - `deb-src http://security.debian.org/debian-security bullseye-security main`

   Para cada linha:
   1. Use as setas **↑ ↓** até chegar na linha.
   2. Aperte **`Home`** (leva o cursor ao começo da linha).
   3. Aperte **`i`** (entra no modo de inserção).
   4. Digite **`#`**.
   5. Aperte **`Esc`**.

4. **Acrescente a linha nova.** Leve o cursor até a linha que ficou como `#deb http://deb.debian.org/debian/ bullseye main` e faça:
   1. Aperte **`Esc`** (garante o modo normal).
   2. Aperte **`o`** (letra "o" minúscula): o VI abre uma linha em branco logo abaixo e já entra em modo de inserção.
   3. Digite exatamente:

      ```text
      deb [check-valid-until=no] http://archive.debian.org/debian/ bullseye main
      ```

   4. Aperte **`Esc`**.

5. **Confira** se o arquivo ficou igual ao modelo do começo deste passo (só uma linha ativa, a do `archive.debian.org`).

6. **Salve e saia:** aperte **`Esc`**, digite **`:wq`** (os dois pontos aparecem no canto inferior) e aperte **`Enter`**.

> **Dicas do VI**
> - Se você digita e nada aparece, está no modo normal: aperte **`i`**.
> - Se errou alguma coisa: **`Esc`** e depois **`u`** (desfaz a última alteração).
> - Para sair **sem salvar** e recomeçar: **`Esc`**, depois **`:q!`** e **`Enter`**.
> - Em modo normal, as letras maiúsculas fazem outras ações (por exemplo, `Shift + S` apaga a linha inteira). Se usar atalhos do Windows com a VM em foco, o VI pode receber a tecla e alterar o arquivo.

---

### Abordagem B: Por terminal (quando o `vi` não está instalado)

Os comandos a seguir fazem a mesma alteração, sem abrir editor nenhum.

1. Faça uma cópia de segurança do arquivo original:

   ```bash
   cp /etc/apt/sources.list /etc/apt/sources.list.bkp
   ```

2. Troque o endereço da linha principal pelo do `archive.debian.org`:

   ```bash
   sed -i 's|^deb http://deb.debian.org/debian/|deb [check-valid-until=no] http://archive.debian.org/debian/|' /etc/apt/sources.list
   ```

3. Comente as linhas `deb-src` e a do `security`:

   ```bash
   sed -i 's|^deb-src|#deb-src|; s|^deb http://security|#deb http://security|' /etc/apt/sources.list
   ```

4. Confira o resultado:

   ```bash
   cat /etc/apt/sources.list
   ```

   Deve haver **uma** linha ativa, a que começa com `deb [check-valid-until=no] http://archive.debian.org/debian/ ...`. Nessa abordagem a linha antiga do `deb.debian.org` não aparece comentada, porque foi substituída no lugar.

> **Alternativa mais curta:** se preferir, em vez dos passos 2 e 3, sobrescreva o arquivo inteiro com uma única linha (o backup do passo 1 continua valendo):
>
> ```bash
> echo "deb [check-valid-until=no] http://archive.debian.org/debian/ bullseye main" > /etc/apt/sources.list
> ```

Para desfazer e voltar ao original: `cp /etc/apt/sources.list.bkp /etc/apt/sources.list`.

---

### Testar a correção (nas duas abordagens)

Atualize a lista de pacotes e instale o que precisar:

```bash
apt-get update
apt-get install vim
```

O `apt-get update` deve terminar **sem erros `404`**. Com o `apt-get` funcionando, instale o `vim` e os demais pacotes do trabalho normalmente.

> Se o `apt-get update` ainda reclamar, confira se a linha nova está digitada **exatamente** como no modelo (com os colchetes e sem espaços a mais) e se a VM tem internet (`ping 8.8.8.8`).

> O Debian 11 não recebe mais correções de segurança. Para um laboratório isolado, como o deste trabalho, isso não é problema.
