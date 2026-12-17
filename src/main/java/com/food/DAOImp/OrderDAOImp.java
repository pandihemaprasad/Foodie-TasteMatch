package com.food.DAOImp;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.food.DAO.OrderDAO;
import com.food.Model.Order;
import com.food.Model.OrderItem;
import com.tap.utility.DBConnection;

public class OrderDAOImp implements OrderDAO {

    private Connection connection;

    public OrderDAOImp() {
        connection = DBConnection.getConnection();
    }

    @Override
    public int placeOrder(Order order) {

        int orderId = 0;

        String query = "INSERT INTO orders(userId,restaurantId,totalAmount,paymentMode,status,customerName,mobile,address) VALUES(?,?,?,?,?,?,?,?)";

        try {

            PreparedStatement pstmt = connection.prepareStatement(query, Statement.RETURN_GENERATED_KEYS);

            pstmt.setInt(1, order.getUserId());
            pstmt.setInt(2, order.getRestaurantId());
            pstmt.setDouble(3, order.getTotalAmount());
            pstmt.setString(4, order.getPaymentMode());
            pstmt.setString(5, order.getStatus());
            pstmt.setString(6, order.getCustomerName());
            pstmt.setString(7, order.getMobile());
            pstmt.setString(8, order.getAddress());

            int result = pstmt.executeUpdate();

            if (result > 0) {

                ResultSet rs = pstmt.getGeneratedKeys();

                if (rs.next()) {
                    orderId = rs.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orderId;
    }

    @Override
    public boolean addOrderItem(OrderItem item) {

        String query = "INSERT INTO order_items(orderId,menuId,quantity,price) VALUES(?,?,?,?)";

        try {

            PreparedStatement pstmt = connection.prepareStatement(query);

            pstmt.setInt(1, item.getOrderId());
            pstmt.setInt(2, item.getMenuId());
            pstmt.setInt(3, item.getQuantity());
            pstmt.setDouble(4, item.getPrice());

            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    @Override
    public Order getOrderById(int orderId) {

        Order order = null;

        String query = "SELECT * FROM orders WHERE orderId=?";

        try {

            PreparedStatement pstmt = connection.prepareStatement(query);

            pstmt.setInt(1, orderId);

            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {

                order = new Order();

                order.setOrderId(rs.getInt("orderId"));
                order.setUserId(rs.getInt("userId"));
                order.setRestaurantId(rs.getInt("restaurantId"));
                order.setOrderDate(rs.getTimestamp("orderDate"));
                order.setTotalAmount(rs.getDouble("totalAmount"));
                order.setPaymentMode(rs.getString("paymentMode"));
                order.setStatus(rs.getString("status"));
                order.setCustomerName(rs.getString("customerName"));
                order.setMobile(rs.getString("mobile"));
                order.setAddress(rs.getString("address"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return order;
    }

    @Override
    public List<Order> getAllOrders() {

        List<Order> orders = new ArrayList<>();

        String query = "SELECT * FROM orders ORDER BY orderId DESC";

        try {

            PreparedStatement pstmt = connection.prepareStatement(query);

            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {

                Order order = new Order();

                order.setOrderId(rs.getInt("orderId"));
                order.setUserId(rs.getInt("userId"));
                order.setRestaurantId(rs.getInt("restaurantId"));
                order.setOrderDate(rs.getTimestamp("orderDate"));
                order.setTotalAmount(rs.getDouble("totalAmount"));
                order.setPaymentMode(rs.getString("paymentMode"));
                order.setStatus(rs.getString("status"));
                order.setCustomerName(rs.getString("customerName"));
                order.setMobile(rs.getString("mobile"));
                order.setAddress(rs.getString("address"));

                orders.add(order);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return orders;
    }

    @Override
    public List<OrderItem> getOrderItems(int orderId) {

        List<OrderItem> items = new ArrayList<>();

        String query = "SELECT * FROM order_items WHERE orderId=?";

        try {

            PreparedStatement pstmt = connection.prepareStatement(query);

            pstmt.setInt(1, orderId);

            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {

                OrderItem item = new OrderItem();

                item.setOrderItemId(rs.getInt("orderItemId"));
                item.setOrderId(rs.getInt("orderId"));
                item.setMenuId(rs.getInt("menuId"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));

                items.add(item);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return items;
    }
}