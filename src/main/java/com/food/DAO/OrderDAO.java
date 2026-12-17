package com.food.DAO;

import java.util.List;

import com.food.Model.Order;
import com.food.Model.OrderItem;

public interface OrderDAO {

    // Save Order
    int placeOrder(Order order);

    // Save each ordered item
    boolean addOrderItem(OrderItem orderItem);

    // Get Order by ID
    Order getOrderById(int orderId);

    // Get all Orders
    List<Order> getAllOrders();

    // Get all Items of a particular Order
    List<OrderItem> getOrderItems(int orderId);

}