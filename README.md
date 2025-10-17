# SimuliX Platform

[![Python Version](https://img.shields.io/badge/python-3.8%2B-blue)](https://www.python.org/downloads/)
[![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=flat&logo=docker&logoColor=white)](https://www.docker.com/)
[![Flask](https://img.shields.io/badge/flask-%23000.svg?style=flat&logo=flask&logoColor=white)](https://palletsprojects.com/p/flask/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

A complete platform for SimuliX language development featuring a browser-based code editor, compiler, and execution environment for numerical simulations and scientific computing.

<div align="center">
  <a href="https://youtu.be/ybbhrT4jlmg"><img src="https://img.youtube.com/vi/ybbhrT4jlmg/0.jpg" alt="Demo Video" width="600"></a>
  <br>
  <em>Watch the demonstration video to see SimuliX in action</em>
</div>

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Quick Start](#quick-start)
- [Usage](#usage)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [API Endpoints](#api-endpoints)
- [SimuliX Language Reference](#simulix-language-reference)
- [Deployment](#deployment)
- [Development](#development)
- [Contributing](#contributing)
- [License](#license)
- [Acknowledgments](#acknowledgments)

## Overview

SimuliX Platform is a complete development environment for the SimuliX domain-specific language, designed for mathematical modeling, numerical simulations, and scientific computing. The platform combines a modern web-based code editor with a powerful compiler that translates SimuliX code into optimized C++ for high-performance execution.

The system is containerized using Docker for easy deployment and includes:
- A browser-based IDE with syntax highlighting and multi-file support
- A RESTful API service for code compilation and execution
- A compiler that processes differential equations and generates numerical solvers
- An Nginx reverse proxy for optimal performance and security

## Features

### Web Editor
- **Multi-File Editor**: Tab-based interface for managing multiple SimuliX files
- **Syntax Highlighting**: Custom syntax highlighting for SimuliX language constructs
- **Auto-Completion**: Intelligent code completion for keywords and functions
- **Integrated Execution**: Compile and run SimuliX code directly in the browser
- **Responsive Design**: Works on desktop and mobile devices
- **File Management**: Create, rename, and delete files within the editor

### Compiler
- **Differential Equation Processing**: Specialized handling of differential equations with automatic coefficient extraction
- **Symbolic Mathematics**: Integration with SymPy for symbolic differentiation and manipulation
- **Dynamic Memory Management**: Automatic generation of C++ dynamic array allocation code
- **Macro System**: Support for parameterized macros with recursion protection
- **Model Definitions**: Object-oriented approach with model-to-class translation
- **Web API**: RESTful interface for integration with other tools and services
- **Cross-Platform**: Runs on Windows, macOS, and Linux

## Architecture

```mermaid
graph TB
    A[Browser] --> B[Nginx Proxy]
    B --> C[Static Files]
    B --> D[Flask App]
    D --> E[SimuliX Compiler]
    
    subgraph Docker Containers
        B
        C
        D
        E
    end
    
    subgraph Services
        B[Nginx<br/>Reverse Proxy]
        C[Static File<br/>Serving]
        D[Flask<br/>Application]
        E[SimuliX<br/>Compiler]
    end
```

The application follows a microservices architecture where:
1. Nginx serves as a reverse proxy and static file server
2. Static assets (HTML, CSS, JS) are served directly by Nginx for performance
3. Dynamic requests are proxied to the Flask backend
4. The Flask application handles code compilation and execution using the SimuliX compiler

## Getting Started

### Prerequisites

- Docker and Docker Compose
- Modern web browser
- Git (for cloning the repository)

### Quick Start

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/SimuliX-Deploy.git
   cd SimuliX-Deploy
   ```

2. Make the start script executable (Linux/macOS):
   ```bash
   chmod +x start.sh
   ```

3. Start the application:
   ```bash
   ./start.sh
   ```
   
   On Windows, run:
   ```cmd
   start.bat
   ```

4. Access the application at `http://localhost`

## Usage

### Using the Web Editor

1. Write SimuliX code in the editor
2. Use the tab interface to manage multiple files
3. Click "RUN" or press `Ctrl+Enter` to compile and execute
4. View output in the right panel

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+N` | Create new file |
| `Ctrl+Enter` | Run code |
| `F2` | Rename current file |
| `Escape` | Close modals and menus |

### Example SimuliX Code

```smlx
var i,n: Integer
var S0, Snew: real
var H: heston(S, t, V, a, b, c, d, rho)

read(S0)
for i = 1, 100
  S0 = Snew
end for
write(S0)
```

## Technology Stack

### Frontend
- **Monaco Editor**: Core editing component providing VS Code-like editing experience
- **JavaScript**: Client-side logic for editor functionality
- **HTML/CSS**: User interface and styling
- **Responsive Design**: Mobile-first approach with media queries

### Backend
- **Flask**: Python web framework for backend services
- **Nginx**: Reverse proxy and static file serving
- **Docker**: Containerization for consistent deployment
- **Gunicorn**: WSGI server for production deployment

### Compiler
- **Python**: Core language for compiler implementation
- **SymPy**: Symbolic mathematics library
- **Flask-CORS**: Cross-origin resource sharing support

### Infrastructure
- **Docker Compose**: Multi-container application orchestration
- **REST API**: Communication between frontend and backend

## Project Structure

```
SimuliX-Deploy/
├── compiler/               # SimuliX compiler source code
│   ├── parser.py           # Lexical and syntactic analysis
│   ├── generator.py        # Code generation engine
│   ├── main.py             # Flask web service
│   ├── utils.py            # Helper functions
│   ├── globals.py          # Shared state management
│   └── requirements.txt    # Python dependencies
├── web/                    # Web interface components
│   ├── nginx/              # Nginx configuration
│   │   └── nginx.conf
│   └── static/             # Frontend assets
│       ├── index.html      # Main HTML file
│       ├── script.js       # Editor logic
│       └── style.css       # Styling
├── Dockerfile              # Application container definition
├── docker-compose.yml      # Multi-container orchestration
├── start.sh                # Startup script
└── README.md               # This file
```

## API Endpoints

### `POST /run-code`

Compiles SimuliX code to C++.

**Request Body:**
```json
{
  "files": {
    "filename.smlx": "file content..."
  }
}
```

**Response:**
- `200`: Generated C++ code and execution output
- `400`: Invalid request data
- `500`: Compilation error

### `GET /health`

Health check endpoint.

**Response:**
```json
{"status": "healthy"}
```

### `GET /`

Main application endpoint serving the web editor.

## SimuliX Language Reference

### Variable Declarations

```simulix
var variable_name: Type
var x: Real
var y, z: Integer
```

Supported types:
- `Integer` → `long int`
- `Real` → `long double`
- Custom C++ types

### Arrays and Vectors

```simulix
var vector_name[size]: Type
var matrix[rows][cols]: Real
```

### Control Structures

```simulix
// For loops
for i = 1 to 10 [, step]
for j = 1 to n, 2

// While loops
while condition
```

### Input/Output

```simulix
// Output
write(expression, expression, ...)
write("Value of x:", x)

// Input
read(variable, variable, ...)
read(x, y)
```

### Models

```simulix
def model ModelName(param1, param2, ...)
    var variables: Type
    equation diff(x) = expression
end model
```

### Macros

```simulix
macro macro_name(param1, param2, ...)
    // macro body
end macro
```

## Deployment

The application is designed for containerized deployment using Docker. The included Docker Compose file sets up:

1. **Nginx Service**: Serves static files and proxies dynamic requests
2. **Flask Service**: Handles code execution and API requests
3. **Network Configuration**: Internal networking between services
4. **Volume Mounts**: Persistent storage for outputs and logs

### Production Deployment

For production deployment, ensure you:
1. Update the Nginx configuration for SSL termination
2. Configure appropriate resource limits in docker-compose.yml
3. Set up proper monitoring and logging
4. Implement backup strategies for persistent volumes

## Development

### Backend Development

The Flask backend handles:
- Code compilation requests
- File management
- Execution environment

To develop locally:
```bash
cd compiler
pip install -r requirements.txt
python main.py
```

### Frontend Development

To modify the frontend:
1. Edit files in the `web/static/` directory
2. Changes are immediately visible (no build step required)
3. The editor supports hot reloading

### Compiler Development

Core modules:
1. **Parser** ([parser.py](compiler/parser.py)): Handles lexical analysis and syntactic parsing of SimuliX code
2. **Generator** ([generator.py](compiler/generator.py)): Processes differential equations and generates coefficient functions
3. **Utilities** ([utils.py](compiler/utils.py)): Provides helper functions for file I/O and code formatting
4. **Globals** ([globals.py](compiler/globals.py)): Maintains shared state across compilation phases
5. **Web Service** ([main.py](compiler/main.py)): Flask application providing RESTful API

Data flow:
1. Source code is received via the web API
2. Parser processes the code and builds an abstract syntax tree
3. Generator extracts coefficients from differential equations
4. C++ code is generated and returned to the client

## Contributing

We welcome contributions to the SimuliX Platform! Here's how you can help:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a pull request

### Development Setup

```bash
# Install development dependencies
pip install -r requirements-dev.txt

# Run tests
python -m pytest tests/

# Check code style
flake8 .
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Author

Popa Andrian

## Acknowledgments

- [Monaco Editor](https://microsoft.github.io/monaco-editor/) for the excellent code editing component
- [SymPy](https://www.sympy.org/) for symbolic mathematics capabilities
- [Flask](https://palletsprojects.com/p/flask/) for the web framework
- Financial modeling community for the SimuliX language specification