package com.food.Servlet;

import java.io.IOException;

import com.food.DAOImp.UserDAOImp;
import com.food.Model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req,
                          HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        
        HttpSession session=req.getSession();

        UserDAOImp dao = new UserDAOImp();

        User user = dao.validateUser(username, password);
        System.out.println("Login User = " + user);
        System.out.println("User ID = " + (user != null ? user.getUserId() : "NULL"));

        if(user != null) {

        	session.setAttribute("user", user);
        	System.out.println("LOGIN SUCCESS");
        	System.out.println("User ID = " + user.getUserId());
        	System.out.println("Session User = " + session.getAttribute("user"));
            resp.sendRedirect(req.getContextPath() + "/");
        }
        else {
            resp.sendRedirect("login.html");
        }
    }
}