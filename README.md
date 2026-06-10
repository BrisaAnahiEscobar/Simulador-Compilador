# 🖥️ Simulador de Compilador

Proyecto académico desarrollado utilizando **Flex (Lex)** y **Bison (Yacc)** para implementar un compilador/interprete simplificado capaz de realizar análisis léxico, sintáctico y semántico sobre un lenguaje propio.

El sistema procesa programas escritos en una gramática diseñada específicamente para el proyecto, validando declaraciones, asignaciones, expresiones y estructuras condicionales.

---

## 🎯 Objetivo del Proyecto

Comprender el funcionamiento interno de un compilador mediante la construcción de:

- Analizador Léxico
- Analizador Sintáctico
- Analizador Semántico
- Tabla de Símbolos
- Ejecución de sentencias

---

## 🚀 Características

### 🔎 Análisis Léxico

Reconocimiento de:

- Identificadores
- Constantes numéricas
- Constantes de texto
- Palabras reservadas
- Operadores
- Delimitadores

Implementado con **Flex**.

---

### 📖 Análisis Sintáctico

Validación de estructuras como:

```txt
BEGIN
...
END
```

Declaraciones:

```txt
NRO #variable;
TEX #texto;
```

Asignaciones:

```txt
#edad := 25;
#mensaje := "Hola";
```

Expresiones:

```txt
#resultado := 10 + 5 * 2;
```

Condicionales:

```txt
WHEN (#edad > 18) {
    ...
}
```

Implementado mediante **Bison**.

---

### 🧠 Análisis Semántico

- Control de variables declaradas.
- Verificación de tipos.
- Inicialización de variables.
- Gestión de errores semánticos.
- Tabla de símbolos dinámica.

---

### ⚡ Ejecución

Además de analizar el programa, el proyecto ejecuta las instrucciones válidas:

- Declaraciones
- Asignaciones
- Operaciones matemáticas
- Comparaciones
- Bloques condicionales

---

## 🛠️ Tecnologías Utilizadas

- **C**
- **Flex (Lex)**
- **Bison (Yacc)**
- **Compiladores**
- **Git**
- **GitHub**

---

## 📂 Estructura del Proyecto

```text
Simulador-Compilador
│
├── archivos comando
│   ├── scanner.l
│   ├── parser.y
│   ├── parser.tab.c
│   ├── parser.tab.h
│   ├── lex.yy.c
│   ├── parser.exe
│   └── programa.txt
│
├── archivos prueba
│   ├── eventoCasual.txt
│   ├── eventoTecnico.txt
│   ├── eventoTecnico2.txt
│   └── probarConcatenar.txt
│
└── README.md
```

---

## 📜 Gramática Soportada

### Declaración de Variables

```txt
NRO #edad;
TEX #nombre;
```

### Asignación

```txt
#edad := 22;
#nombre := "Brisa";
```

### Operaciones

```txt
#resultado := 10 + 5;
#resultado := 10 - 5;
#resultado := 10 * 5;
```

### Comparaciones

```txt
#edad EQ 18
#edad > 18
#edad < 18
```

### Condicionales

```txt
WHEN (#edad > 18) {
    #mensaje := "Mayor de edad";
}
```

---

## ⚙️ Generación del Compilador

### Generar Analizador Léxico

```bash
flex scanner.l
```

### Generar Analizador Sintáctico

```bash
bison -d parser.y
```

### Compilar

```bash
gcc lex.yy.c parser.tab.c -o parser
```

### Ejecutar

```bash
parser < programa.txt
```

---

## 📚 Conceptos Aplicados

- Teoría de compiladores.
- Lenguajes formales.
- Expresiones regulares.
- Gramáticas libres de contexto.
- Árboles de derivación.
- Tabla de símbolos.
- Análisis léxico.
- Análisis sintáctico.
- Análisis semántico.

---

## 👩‍💻 Autor

**Brisa Anahi Escobar**

🔗 GitHub: https://github.com/BrisaAnahiEscobar
