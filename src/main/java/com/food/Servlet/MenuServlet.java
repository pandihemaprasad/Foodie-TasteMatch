package com.food.Servlet;

import java.io.IOException;
import java.util.List;

import com.food.DAOImp.MenuDAOImp;
import com.food.Model.Menu;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/menu")
public class MenuServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {

            // Get Restaurant ID from URL
            int restaurantId =
                    Integer.parseInt(req.getParameter("restaurantID"));

            System.out.println("Restaurant ID = " + restaurantId);

            // DAO Object
            MenuDAOImp menuDaoImp = new MenuDAOImp();

            // Get Menus
            List<Menu> allMenus =
                    menuDaoImp.getAllMenuByRestaurant(restaurantId);

            System.out.println("Menu Size = " + allMenus.size());

            // Print menus in console
            for (Menu menu : allMenus) {
                System.out.println(menu);
            }

            // Send data to JSP
            req.setAttribute("allMenus", allMenus);

            // Forward to Menu.jsp
            RequestDispatcher rd =
                    req.getRequestDispatcher("Menu.jsp");

            rd.forward(req, resp);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}