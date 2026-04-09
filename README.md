# 💰 Contador

Aplicación de finanzas personales desarrollada con Flutter. Permite gestionar cuentas, registrar ingresos y gastos, y llevar control de deudas con sistema de parcialidades.

## Funcionalidades

- **Cuentas** — Crea cuentas (efectivo, tarjeta de débito/crédito, ahorro) con saldo inicial e icono personalizado. El saldo se actualiza automáticamente con cada ingreso o gasto.
- **Ingresos** — Registra ingresos asociados a una cuenta.
- **Gastos** — Registra gastos por categoría y cuenta.
- **Deudas** — Controla deudas a favor y en contra, con soporte para parcialidades (número de pagos, días entre cuotas, fecha de inicio) o abonos libres.

## Tech Stack

- **Flutter** 3.x
- **Provider** para manejo de estado
- **intl** para formato de moneda y fechas

## Empezar

```bash
# Clonar el repositorio
git clone https://github.com/TU_USUARIO/contador.git
cd contador

# Instalar dependencias
flutter pub get

# Ejecutar
flutter run
```
