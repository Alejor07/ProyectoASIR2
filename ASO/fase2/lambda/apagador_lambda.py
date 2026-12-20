"""
ASO 4.1 · Encendido y apagado del entorno de pruebas de ryenyt

La lógica del apagador de la fase 1 pasa a una función Lambda
en Python que localiza las instancias del equipo POR ETIQUETAS
y las detiene o las arranca. EventBridge Scheduler la lanza a
las horas decididas:

  - Apagado: lunes a viernes a las 22:00, tras la copia.
  - Encendido: lunes a viernes a las 07:30.

La función trabaja con un rol IAM con permisos mínimos
(ec2:DescribeInstances y ec2:Start/StopInstances solo sobre
instancias con las etiquetas del equipo). Sin claves.

Qué gana frente al cron de la fase 1: no depende de ninguna
máquina encendida, así que también puede ENCENDER el entorno
por la mañana, cosa que el apagador de cron no podía hacer
porque se apagaba a sí mismo.
"""

import boto3

ETIQUETAS = {"Equipo": "ryenyt", "Entorno": "lab"}


def instancias_del_equipo(ec2, estado):
    """Localiza las instancias del equipo en el estado indicado."""
    filtros = [
        {"Name": f"tag:{clave}", "Values": [valor]}
        for clave, valor in ETIQUETAS.items()
    ]
    filtros.append({"Name": "instance-state-name", "Values": [estado]})
    respuesta = ec2.describe_instances(Filters=filtros)
    return [
        instancia["InstanceId"]
        for reserva in respuesta["Reservations"]
        for instancia in reserva["Instances"]
    ]


def lambda_handler(event, context):
    """event debe traer {"accion": "apagar"} o {"accion": "encender"}."""
    accion = event.get("accion")
    ec2 = boto3.client("ec2")

    if accion == "apagar":
        ids = instancias_del_equipo(ec2, "running")
        if ids:
            ec2.stop_instances(InstanceIds=ids)
        print(f"Instancias detenidas: {ids}")
        return {"accion": accion, "instancias": ids}

    if accion == "encender":
        ids = instancias_del_equipo(ec2, "stopped")
        if ids:
            ec2.start_instances(InstanceIds=ids)
        print(f"Instancias arrancadas: {ids}")
        return {"accion": accion, "instancias": ids}

    raise ValueError(f"Acción no válida: {accion!r}. Usa 'apagar' o 'encender'.")
