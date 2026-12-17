package com.food.Servlet;

import java.io.IOException;
import java.util.List;

import com.food.DAOImp.RestaurantDAOImp;
import com.food.Model.Restaurant;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/RestaurantServlet")
public class RestaurantServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {

            RestaurantDAOImp dao = new RestaurantDAOImp();

            List<Restaurant> allRestaurants =
                    dao.getAllRestaurants();

            request.setAttribute("allRestaurants",
                    allRestaurants);

            RequestDispatcher rd =
                    request.getRequestDispatcher("Restaurant.jsp");

            rd.forward(request, response);

        }
        catch (Exception e) {

            e.printStackTrace();

            response.getWriter().println(
                    "<h2>Error Loading Restaurants</h2>");
        }
    }
}