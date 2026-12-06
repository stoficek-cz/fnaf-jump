\# Pravidla projektu (Godot 4.7 / GDScript)



\## Struktura souborů

\- Všechny soubory projektu (`.gd`, `.tscn`) leží přímo v kořenové složce `./` (vedle `project.godot`).

\- NIKDY nevytvářej podsložku `res/`. Cesta `res://` v kódu znamená kořenový adresář projektu.



\## Pravidla pro GDScript 4

\- Používej výhradně syntaxi GDScript 4. Nikdy nepoužívej Python funkce (`hasattr`, `len`, `append`, list comprehensions).

\- U funkce `lerp()` vždy uveď explicitní typ proměnné (`var x: float = lerp(...)`), nebo použij `lerpf()`. Nikdy nepoužívej `:= lerp(...)`.

\- Pro ukládání dat přes `ConfigFile` používej metody `load()`, `get\_value()`, `set\_value()` a `save()`.

\- Nepřepisuj zbytečně celé `.tscn` scény, pokud to není nutné, a nikdy nemaž uzel `Player` z `main.tscn`.

