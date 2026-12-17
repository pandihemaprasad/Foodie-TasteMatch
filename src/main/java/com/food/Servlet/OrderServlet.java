package com.food.Servlet;

import java.io.IOException;

import com.food.DAOImp.OrderDAOImp;
import com.food.Model.Cart;
import com.food.Model.CartItem;
import com.food.Model.Order;
import com.food.Model.OrderItem;
import com.food.Model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/OrderServlet")
public class OrderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

    	HttpSession session = req.getSession();

    	System.out.println("Session User = " + session.getAttribute("user"));

    	User user = (User) session.getAttribute("user");

    	if(user == null){
    	    resp.getWriter().println("User is NULL in session");
    	    return;
    	}

    	System.out.println("User ID = " + user.getUserId());

    	Cart cart = (Cart) session.getAttribute("cart");

    	if(cart == null || cart.getItems().isEmpty()){
    	    resp.sendRedirect("Cart.jsp");
    	    return;
    	}

    	// Customer Details
    	String customerName = req.getParameter("fullname");
    	String mobile = req.getParameter("mobile");
    	String address = req.getParameter("address");
    	String paymentMode = req.getParameter("payment");

        double totalAmount = 0;

        for (CartItem item : cart.getItems().values()) {

            totalAmount += item.getPrice() * item.getQuantity();

        }

        int restaurantId = (Integer) session.getAttribute("restaurantId");

        Order order = new Order();

        order.setUserId(user.getUserId());
        order.setRestaurantId(restaurantId);
        order.setTotalAmount(totalAmount);
        order.setPaymentMode(paymentMode);
        order.setStatus("PLACED");
        order.setCustomerName(customerName);
        order.setMobile(mobile);
        order.setAddress(address);

        OrderDAOImp dao = new OrderDAOImp();

        int orderId = dao.placeOrder(order);

        if (orderId > 0) {

            for (CartItem item : cart.getItems().values()) {

                OrderItem orderItem = new OrderItem();

                orderItem.setOrderId(orderId);
                orderItem.setMenuId(item.getMenuId());
                orderItem.setItemName(item.getName());
                orderItem.setQuantity(item.getQuantity());
                orderItem.setPrice(item.getPrice());

                dao.addOrderItem(orderItem);

            }

            // Clear Cart
            session.removeAttribute("cart");

            resp.sendRedirect("OrderSuccess.jsp");

        } else {

            resp.getWriter().println("Order Failed!");

        }

    }

}