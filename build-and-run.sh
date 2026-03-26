#!/bin/bash

# ============================================================================
# Script de Compilación y Ejecución - Ecommerce Microservices
# ============================================================================
# Este script facilita la compilación y ejecución del proyecto.
# Uso: ./build-and-run.sh [opción]
# 
# Opciones:
#   clean      - Limpia todos los artefactos
#   build      - Compila el proyecto
#   docker     - Construye y ejecuta con Docker Compose
#   dev        - Ejecuta en modo desarrollo (requiere servicios locales)
#   stop       - Detiene los contenedores Docker
#   logs       - Muestra los logs de todos los servicios
# ============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funciones
print_header() {
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}========================================${NC}"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Verificar Maven
check_maven() {
    if ! command -v mvn &> /dev/null; then
        print_error "Maven no está instalado. Por favor instala Maven 3.9+"
        exit 1
    fi
    print_success "Maven encontrado: $(mvn --version | head -n1)"
}

# Verificar Java
check_java() {
    if ! command -v java &> /dev/null; then
        print_error "Java no está instalado. Por favor instala Java 21"
        exit 1
    fi
    local java_version=$(java -version 2>&1 | grep -oP '(?<=version ").*?(?=")' | head -c 2)
    if [ "$java_version" -lt 21 ]; then
        print_error "Java 21 o superior es requerido. Versión actual: $java_version"
        exit 1
    fi
    print_success "Java encontrado: $(java -version 2>&1 | head -n1)"
}

# Verificar Docker
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker no está instalado"
        exit 1
    fi
    print_success "Docker encontrado: $(docker --version)"
}

# Limpiar artefactos
clean() {
    print_header "Limpiando artefactos Maven"
    mvn clean
    print_success "Limpieza completada"
}

# Compilar proyecto
build() {
    print_header "Compilando proyecto Maven"
    check_maven
    check_java
    
    mvn clean install -DskipTests
    
    print_success "Compilación completada"
}

# Ejecutar con Docker Compose
run_docker() {
    print_header "Iniciando servicios con Docker Compose"
    check_docker
    
    print_warning "Asegúrate de tener Docker Desktop ejecutándose"
    
    echo "Construyendo imágenes Docker..."
    docker-compose build
    
    echo "Iniciando contenedores..."
    docker-compose up -d
    
    echo ""
    print_success "Servicios iniciados"
    echo ""
    echo "Endpoints:"
    echo "  - API Gateway:    http://localhost:8080"
    echo "  - User Service:   http://localhost:8081/swagger-ui.html"
    echo "  - Product Service: http://localhost:8082/swagger-ui.html"
    echo "  - Order Service:  http://localhost:8083/swagger-ui.html"
    echo "  - Payment Service: http://localhost:8084/swagger-ui.html"
    echo "  - RabbitMQ:       http://localhost:15672 (guest/guest)"
    echo ""
    echo "Comando para ver logs: docker-compose logs -f"
    echo "Comando para detener: docker-compose down"
}

# Ejecutar en desarrollo
run_dev() {
    print_header "Verificando servicios de infraestructura"
    
    echo "Asegúrate de que los siguientes servicios estén corriendo:"
    echo "  - PostgreSQL en puerto 5432"
    echo "  - MongoDB en puerto 27017"
    echo "  - RabbitMQ en puerto 5672"
    echo ""
    read -p "¿Están todos los servicios corriendo? (s/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        print_error "Inicia los servicios primero"
        exit 1
    fi
    
    print_header "Compilando proyecto"
    build
    
    echo ""
    echo "Para ejecutar cada servicio, abre terminales separadas y ejecuta:"
    echo ""
    echo "Terminal 1 - API Gateway:"
    echo "  cd api-gateway && mvn spring-boot:run"
    echo ""
    echo "Terminal 2 - User Service:"
    echo "  cd user-service && mvn spring-boot:run"
    echo ""
    echo "Terminal 3 - Product Service:"
    echo "  cd product-service && mvn spring-boot:run"
    echo ""
    echo "Terminal 4 - Order Service:"
    echo "  cd order-service && mvn spring-boot:run"
    echo ""
    echo "Terminal 5 - Payment Service:"
    echo "  cd payment-service && mvn spring-boot:run"
    echo ""
}

# Detener Docker
stop_docker() {
    print_header "Deteniendo servicios Docker"
    check_docker
    docker-compose down
    print_success "Servicios detenidos"
}

# Ver logs
show_logs() {
    print_header "Mostrando logs de Docker Compose"
    check_docker
    docker-compose logs -f
}

# Main
main() {
    if [ $# -eq 0 ]; then
        echo "Uso: $0 [opción]"
        echo ""
        echo "Opciones disponibles:"
        echo "  clean      - Limpia todos los artefactos Maven"
        echo "  build      - Compila el proyecto"
        echo "  docker     - Construye y ejecuta con Docker Compose"
        echo "  dev        - Ejecuta en modo desarrollo"
        echo "  stop       - Detiene los contenedores Docker"
        echo "  logs       - Muestra los logs de los servicios"
        echo ""
        echo "Ejemplo: $0 docker"
        exit 1
    fi

    case "$1" in
        clean)
            clean
            ;;
        build)
            build
            ;;
        docker)
            run_docker
            ;;
        dev)
            run_dev
            ;;
        stop)
            stop_docker
            ;;
        logs)
            show_logs
            ;;
        *)
            print_error "Opción no reconocida: $1"
            exit 1
            ;;
    esac
}

# Ejecutar
main "$@"
