package com.food.Servlet;

import java.io.IOException;

import com.food.DAO.UserDAO;
import com.food.DAOImp.UserDAOImp;
import com.food.Model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

    	String username = request.getParameter("username");
    	String email = request.getParameter("email");
    	String password = request.getParameter("password");
    	String role = request.getParameter("role");

    	User user = new User();

    	user.setUsername(username);
    	user.setEmail(email);
    	user.setPassword(password);
    	user.setRole(role);

    	UserDAO dao = new UserDAOImp();

    	int result = dao.addUser(user);

        if (result > 0) {

            response.sendRedirect("login.html");

        } else {

            response.getWriter().println("Registration Failed");

        }
    }
}