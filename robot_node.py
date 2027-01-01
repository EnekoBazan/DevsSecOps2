"""Nodo ROS 2 mínimo para la práctica de cadena de suministro."""

import rclpy
from jinja2 import Template
from rclpy.node import Node


def main():
    """Arranca el nodo, escribe un mensaje y termina."""
    rclpy.init()
    node = Node("supply_chain_demo")
    mensaje = Template("Supply chain demo: {{ estado }}").render(estado="ok")
    node.get_logger().info(mensaje)
    node.destroy_node()
    rclpy.shutdown()


if __name__ == "__main__":
    main()
