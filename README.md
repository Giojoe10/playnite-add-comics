# Add Comics

Extensão para o Playnite que adiciona quadrinhos à biblioteca a partir de arquivos `.cbr`, `.cbz` e `.pdf`.

Ela foi pensada para facilitar a importação de coleções organizadas em pastas, criando os itens no Playnite com nome, série, ação para abrir o arquivo e, quando disponível, capa.

## Instalação

Coloque esta extensão na pasta:

`%APPDATA%\Playnite\Extensions`

O resultado esperado é algo neste formato:

```text
%APPDATA%\Playnite\Extensions\AddComics
```

Depois disso, reinicie as extensões do Playnite (F12 por padrão).

## Configuração

A extensão usa um arquivo `config.psd1` para definir qual programa será usado para abrir os quadrinhos.

Se necessário, você pode usar o arquivo `config.example.psd1` como base e criar o seu `config.psd1` na pasta da extensão.

Exemplo:

```powershell
@{
	readerPath = "C:\PATH\TO\YOUR\COMIC\READER.exe"
}
```

No campo `readerPath`, informe o caminho completo do leitor que você usa, como CDisplayEx, YACReader ou outro compatível.

## Como usar

No menu principal do Playnite, a extensão adiciona a seção `Add Comics` com duas opções:

- `Single`: importa um arquivo de quadrinho manualmente.
- `Scan Folder`: varre uma pasta e importa todos os quadrinhos encontrados.

Formatos aceitos:

- `.cbr`
- `.cbz`
- `.pdf`

## Organização recomendada

Para que a importação funcione melhor, cada série deve ficar em sua própria pasta, com os arquivos das edições dentro dela. Se houver uma subpasta chamada `covers`, a extensão tenta usar as imagens como capa.

Exemplo:

```text
Batman (2016)
├─ 001.cbz
├─ 002.cbz
└─ covers
	├─ 001.jpg
	└─ 002.jpg
```

O nome da pasta vira o nome da série, e o nome do arquivo vira o número da edição.

## Observações

- A extensão evita importar o mesmo arquivo duas vezes.
- Se um quadrinho já tiver sido importado sem capa, a capa pode ser atualizada depois em uma nova varredura.
- A abertura dos arquivos depende do leitor definido no `config.psd1`.

## Créditos

O arquivo `book-open.png` foi baseado no ícone `book-open` do Lucide.
Copyright (c) 2026 Lucide Icons and Contributors