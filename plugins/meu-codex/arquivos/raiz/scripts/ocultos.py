"""O que fica OCULTO na área de trabalho: uma lista só, na raiz, e a ferramenta que a aplica.

Por que existe (15/10/2026): ele quer limpar a área de trabalho, ocultando o que só serve ao Claude.
`scripts/testa_ocultos.py` mediu o que isso quebra:
  - PASTA oculta não quebra nada: leitura, busca, gravação, execução, git e graphify funcionam,
    e o que se cria lá dentro nasce visível.
  - ARQUIVO oculto quebra a gravação por cima (Python open('w'), pandas, openpyxl, Out-File, Node,
    shutil.copy2): PermissionError. E o Edit/Write do Claude grava, mas TIRA o atributo.
Pastas E arquivos da lista ficam ocultos o tempo todo (decisão dele, 15/10/2026). Os ganchos GLOBAIS
(`~/.claude/settings.json`, valem em qualquer sessão) rodam `aplicar` depois de cada Edit/Write (que
desoculta o arquivo ao gravar), no fim de cada turno e na abertura da sessão (turno interrompido não
roda o fim de turno). Script que precisa gravar num ARQUIVO da lista usa `open(..., "r+")` com
truncate (funciona em arquivo oculto e mantém o atributo) ou chama `mostrar --so-arquivos` antes; o
único caso vivo, o gerador do `.graphifyignore` em `exclusoes_comuns.py`, já faz isso.

A lista é `ocultos.txt` na raiz: um caminho relativo à raiz por linha, `#` comenta. Ela própria só fica
oculta quando se lista (decisão dele, 15/10/2026); ler, Edit/Write e "r+" funcionam com ela oculta. Caminho absoluto ou que sai da raiz é ignorado COM aviso.

Uso:
  .\\.venv\\Scripts\\python.exe scripts\\ocultos.py listar
  .\\.venv\\Scripts\\python.exe scripts\\ocultos.py aplicar
  .\\.venv\\Scripts\\python.exe scripts\\ocultos.py mostrar [--so-arquivos]   (sem flag: desfaz TUDO)
  .\\.venv\\Scripts\\python.exe scripts\\ocultos.py conferir                  (saída 1 se divergir)
  --gancho  modo dos ganchos: silencioso e SEMPRE sai 0 (um gancho quebrado não pode travar o Claude);
            falha ao ocultar, aviso da lista ou erro vão para _sistema/_log/ocultos_gancho.log
  --raiz X  outra raiz (para teste)
Caminho com 248 caracteres ou mais vai ao Windows com o prefixo \\\\?\\ (nesta máquina
LongPathsEnabled = 0, medido em 15/10/2026: sem o prefixo o item era pulado em silêncio).
"""
from __future__ import annotations

import argparse
import ctypes
import os
import sys
from datetime import datetime
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
NOME_DA_LISTA = "ocultos.txt"
TETO_DO_LOG = 256 * 1024  # o gancho roda a cada Edit/Write: o log não pode crescer sem limite

_HIDDEN = 0x2
_SYSTEM = 0x4
_DIRETORIO = 0x10
_INVALIDO = 0xFFFFFFFF
_LIMITE_SEM_PREFIXO = 248  # o menor limite do Win32 (pasta); arquivo vai até 259
_k32 = ctypes.WinDLL("kernel32", use_last_error=True)
_k32.GetFileAttributesW.restype = ctypes.c_uint32
_k32.GetFileAttributesW.argtypes = [ctypes.c_wchar_p]
_k32.SetFileAttributesW.restype = ctypes.c_int
_k32.SetFileAttributesW.argtypes = [ctypes.c_wchar_p, ctypes.c_uint32]

# Itens que o próprio Windows, o OneDrive ou o git ocultam: não são nossos e não entram na conferência.
_IGNORAR_NA_CONFERENCIA = {"desktop.ini", "thumbs.db", ".git"}


def _nativo(p: Path) -> str:
    """O caminho como o Win32 o aceita: longo ganha \\\\?\\ (ou \\\\?\\UNC\\ quando é de rede)."""
    s = str(p)
    if s.startswith("\\\\?\\"):
        return s
    if s.startswith("\\\\.\\"):  # caminho de dispositivo: mesmo alvo, com o prefixo que alcança caminho longo
        return "\\\\?\\" + s[4:]
    # o limite vale para o caminho que o Win32 vai resolver: o ABSOLUTO (relativo curto pode virar longo)
    s = os.path.abspath(s)  # \\?\ desliga a normalização do Windows: "..", "." e relativo saem antes
    if len(s) < _LIMITE_SEM_PREFIXO:
        return str(p)
    if s.startswith("\\\\"):
        return "\\\\?\\UNC\\" + s[2:]
    return "\\\\?\\" + s


def _atributos_e_erro(p: Path) -> tuple[int | None, int]:
    """(atributos, código do GetLastError quando não leu). 2 e 3 = não existe; o resto é outro problema."""
    a = _k32.GetFileAttributesW(_nativo(p))
    return (None, ctypes.get_last_error()) if a == _INVALIDO else (a, 0)


_NAO_EXISTE = {2, 3}  # ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND


def _atributos(p: Path) -> int | None:
    return _atributos_e_erro(p)[0]


def _grava_atributos(p: Path, a: int) -> tuple[bool, int]:
    """(deu certo, código do GetLastError quando não deu)."""
    if _k32.SetFileAttributesW(_nativo(p), a):
        return True, 0
    return False, ctypes.get_last_error()


def _e_pasta(p: Path) -> bool:
    """Path.is_dir/is_file/exists não alcançam caminho longo aqui: o atributo alcança."""
    a = _atributos(p)
    return a is not None and bool(a & _DIRETORIO)


def oculto(p: Path) -> bool:
    a = _atributos(p)
    return a is not None and bool(a & _HIDDEN)


def ocultar(p: Path) -> bool:
    a = _atributos(p)
    if a is None or a & _HIDDEN:
        return False
    return _grava_atributos(p, a | _HIDDEN)[0]


def desocultar(p: Path) -> bool:
    a = _atributos(p)
    if a is None or not a & _HIDDEN:
        return False
    return _grava_atributos(p, a & ~_HIDDEN)[0]


def ler_lista(raiz: Path) -> tuple[list[Path], list[str]]:
    """Devolve (caminhos absolutos da lista, avisos). Lista ausente = nada a fazer, sem erro."""
    arq = raiz / NOME_DA_LISTA
    if not arq.exists():
        return [], []
    itens: list[Path] = []
    avisos: list[str] = []
    raiz_res = raiz.resolve()
    for n, linha in enumerate(arq.read_text(encoding="utf-8-sig").splitlines(), 1):
        texto = linha.strip()
        if not texto or texto.startswith("#"):
            continue
        rel = Path(texto.replace("/", "\\"))
        if rel.is_absolute() or rel.drive:
            avisos.append(f"linha {n}: caminho absoluto ignorado ({texto})")
            continue
        alvo = (raiz / rel)
        try:
            alvo.resolve().relative_to(raiz_res)
        except ValueError:
            avisos.append(f"linha {n}: caminho fora da raiz ignorado ({texto})")
            continue
        itens.append(alvo)
    return itens, avisos


def aplicar(raiz: Path = RAIZ) -> list[Path]:
    """Oculta tudo da lista que existe, pastas e arquivos. Devolve o que mudou.

    A própria lista (`ocultos.txt`) só se oculta quando está listada nela mesma (decisão dele,
    15/10/2026). Lista sem nenhum item valendo (ausente, vazia ou toda comentada) não oculta nada.
    """
    return aplicar_detalhado(raiz)[0]


def aplicar_detalhado(raiz: Path = RAIZ) -> tuple[list[Path], list[str]]:
    """(o que mudou, falhas). Falha = o Windows recusou o atributo, ou aviso da lista. Item que não
    existe não é falha: a lista pode citar o que ainda vai nascer."""
    itens, avisos = ler_lista(raiz)
    mudou: list[Path] = []
    falhas = [f"lista: {av}" for av in avisos]
    for p in itens:
        a, erro_leitura = _atributos_e_erro(p)
        if a is None:
            # item que não existe não é falha; acesso negado (ou outro erro) é, e vai ao log
            if erro_leitura not in _NAO_EXISTE:
                falhas.append(f"sem acesso a {_rel(p, raiz)} (erro {erro_leitura} do Windows ao ler o atributo)")
            continue
        if a & _HIDDEN:
            continue
        ok, erro = _grava_atributos(p, a | _HIDDEN)
        if ok:
            mudou.append(p)
        else:
            falhas.append(f"não ocultou {_rel(p, raiz)} (erro {erro} do Windows)")
    return mudou, falhas


def arquivo_de_log(raiz: Path = RAIZ) -> Path:
    return raiz / "_sistema" / "_log" / "ocultos_gancho.log"


def _registra(raiz: Path, linhas: list[str]) -> None:
    """Acrescenta ao log do gancho, com data e hora; acima do teto, fica a metade final.
    Grava com "a"/"r+" porque o log pode estar oculto (open("w") falharia)."""
    log = arquivo_de_log(raiz)
    log.parent.mkdir(parents=True, exist_ok=True)
    # Dois ganchos ao mesmo tempo perdiam linha (o corte pelo teto reescreve o arquivo): uma trava de
    # arquivo serializa os dois. Sem a trava em 10 s, grava assim mesmo (o gancho não pode travar).
    import msvcrt
    import time
    with open(log.with_name(log.name + ".trava"), "a+b") as trava:
        for _ in range(1000):
            try:
                trava.seek(0)
                msvcrt.locking(trava.fileno(), msvcrt.LK_NBLCK, 1)
                travado = True
                break
            except OSError:
                time.sleep(0.01)
        else:
            travado = False
        try:
            _registra_sem_trava(log, linhas)
        finally:
            if travado:
                trava.seek(0)
                msvcrt.locking(trava.fileno(), msvcrt.LK_UNLCK, 1)


def _registra_sem_trava(log: Path, linhas: list[str]) -> None:
    agora = datetime.now().strftime("%d/%m/%Y %H:%M:%S")
    with open(log, "a", encoding="utf-8") as fh:
        for linha in linhas:
            fh.write(f"{agora} | {linha}\n")
    if log.stat().st_size > TETO_DO_LOG:
        dados = log.read_bytes()[-(TETO_DO_LOG // 2):]
        # o corte cai no início de uma linha; sem quebra (linha gigante, ou fim sem \n) fica só o que
        # acabou de entrar, nunca nada
        corte = dados.find(b"\n")
        resto = dados[corte + 1:] if 0 <= corte < len(dados) - 1 else b""
        if not resto:
            resto = "".join(f"{agora} | {linha}\n" for linha in linhas).encode("utf-8")[-(TETO_DO_LOG // 2):]
        with open(log, "r+b") as fh:
            fh.write(resto)
            fh.truncate()


def mostrar(raiz: Path = RAIZ, so_arquivos: bool = False) -> list[Path]:
    """Tira o atributo de tudo da lista (ou só dos arquivos, para liberar um script que grava neles).
    Devolve o que mudou."""
    itens, _ = ler_lista(raiz)
    alvos = itens + [raiz / NOME_DA_LISTA]  # a lista entra para desfazer ocultação feita por versão antiga
    if so_arquivos:
        alvos = [p for p in alvos if _atributos(p) is not None and not _e_pasta(p)]
    return [p for p in alvos if desocultar(p)]


def _candidatos_a_conferir(raiz: Path) -> list[Path]:
    """Onde se oculta coisa: o topo da raiz, o topo de Projetos e o topo de cada projeto."""
    niveis = [raiz]
    projetos = raiz / "Projetos"
    if projetos.is_dir():
        niveis.append(projetos)
        niveis += [p for p in sorted(projetos.iterdir()) if p.is_dir()]
    vistos: list[Path] = []
    for nivel in niveis:
        try:
            vistos += sorted(nivel.iterdir())
        except OSError:
            continue
    return vistos


def conferir(raiz: Path = RAIZ) -> tuple[list[Path], list[Path]]:
    """(itens da lista que estão VISÍVEIS, itens OCULTOS que não estão na lista)."""
    itens, _ = ler_lista(raiz)
    na_lista = {p.resolve() for p in itens} | {(raiz / NOME_DA_LISTA).resolve()}
    visiveis = [p for p in itens if _atributos(p) is not None and not oculto(p)]
    intrusos = []
    for p in _candidatos_a_conferir(raiz):
        if p.name.lower() in _IGNORAR_NA_CONFERENCIA or p.resolve() in na_lista:
            continue
        a = _atributos(p)
        if a is not None and a & _HIDDEN and not a & _SYSTEM:
            intrusos.append(p)
    return visiveis, intrusos


def _rel(p: Path, raiz: Path) -> str:
    try:
        return str(p.relative_to(raiz))
    except ValueError:
        return str(p)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("comando", choices=["listar", "aplicar", "mostrar", "conferir"])
    ap.add_argument("--so-arquivos", action="store_true")
    ap.add_argument("--gancho", action="store_true")
    ap.add_argument("--raiz", type=Path, default=RAIZ)
    a = ap.parse_args(argv)
    raiz = a.raiz
    try:
        if a.comando == "aplicar":
            mudou, falhas = aplicar_detalhado(raiz)
            if a.gancho:
                if falhas:
                    _registra(raiz, falhas)
                return 0
            print(f"ocultados agora: {len(mudou)}")
            for p in mudou:
                print(f"  {_rel(p, raiz)}")
            # aviso da lista (linha ignorada) é AVISO e sai 0; só falha do Windows sai 1
            avisos = [f for f in falhas if f.startswith("lista: ")]
            erros = [f for f in falhas if not f.startswith("lista: ")]
            for f in avisos:
                print(f"AVISO {f[len('lista: '):]}")
            for f in erros:
                print(f"FALHA {f}", file=sys.stderr)
            return 1 if erros else 0
        if a.comando == "mostrar":
            mudou = mostrar(raiz, so_arquivos=a.so_arquivos)
            if not a.gancho:
                print(f"mostrados agora: {len(mudou)}")
                for p in mudou:
                    print(f"  {_rel(p, raiz)}")
            return 0
        itens, avisos = ler_lista(raiz)
        for av in avisos:
            print(f"AVISO {av}")
        if a.comando == "listar":
            for p in itens:
                estado = "NAO EXISTE" if _atributos(p) is None else ("oculto" if oculto(p) else "VISIVEL")
                tipo = "pasta" if _e_pasta(p) else "arquivo"
                print(f"{estado:10s} | {tipo:7s} | {_rel(p, raiz)}")
            print(f"{len(itens)} itens na lista ({raiz / NOME_DA_LISTA})")
            return 0
        visiveis, intrusos = conferir(raiz)
        for p in visiveis:
            print(f"NA LISTA E VISIVEL     | {_rel(p, raiz)}")
        for p in intrusos:
            print(f"OCULTO FORA DA LISTA   | {_rel(p, raiz)}")
        print(f"conferência: {len(visiveis)} visíveis da lista, {len(intrusos)} ocultos fora da lista")
        return 1 if (visiveis or intrusos) and not a.gancho else 0
    except Exception as e:  # noqa: BLE001
        if a.gancho:
            try:
                _registra(raiz, [f"ERRO {a.comando}: {type(e).__name__}: {e}"])
            except Exception:  # noqa: BLE001  (log que falha não pode travar o gancho)
                pass
            return 0
        print(f"ERRO: {type(e).__name__}: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
