package com.food.Servlet;

import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

import com.food.DAO.TasteFeedbackDAO;
import com.food.DAO.TastePreferenceDAO;
import com.food.DAOImp.TasteFeedbackDAOImp;
import com.food.DAOImp.TastePreferenceDAOImp;
import com.food.Model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/TasteFeedbackServlet")
public class TasteFeedbackServlet extends HttpServlet {

    private static final Set<String> VALID_FEEDBACK = new HashSet<>(Arrays.asList(
            "PERFECT_TASTE",
            "TOO_SPICY",
            "LESS_SPICY",
            "TOO_OILY",
            "PORTION_TOO_SMALL",
            "PORTION_TOO_LARGE",
            "LOVED_THIS_DISH"
    ));

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        boolean isAjax = "XMLHttpRequest".equals(req.getHeader("X-Requested-With"))
                || "true".equals(req.getParameter("ajax"));

        HttpSession session = req.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (loggedInUser == null || loggedInUser.getUserId() <= 0) {
            if (isAjax) {
                writeJson(resp, HttpServletResponse.SC_UNAUTHORIZED, false,
                        "Please login to submit taste feedback.");
            } else {
                resp.sendRedirect("login.html");
            }
            return;
        }

        int menuId = 0;
        try {
            menuId = Integer.parseInt(req.getParameter("menuId"));
        } catch (NumberFormatException ignored) {}

        String rawFeedback = req.getParameter("feedbackType");
        String feedbackType = (rawFeedback != null) ? rawFeedback.trim().toUpperCase() : "";

        if (menuId <= 0 || !VALID_FEEDBACK.contains(feedbackType)) {
            if (isAjax) {
                writeJson(resp, HttpServletResponse.SC_BAD_REQUEST, false,
                        "Invalid dish or feedback selection.");
            } else {
                resp.sendRedirect("TasteMatchServlet?feedbackError=invalid");
            }
            return;
        }

        TasteFeedbackDAO feedbackDao = new TasteFeedbackDAOImp();
        if (!feedbackDao.isValidCustomerAndMenu(loggedInUser.getUserId(), menuId)) {
            if (isAjax) {
                writeJson(resp, HttpServletResponse.SC_FORBIDDEN, false,
                        "You are not authorized to submit feedback for this item.");
            } else {
                resp.sendRedirect("TasteMatchServlet?feedbackError=unauthorized");
            }
            return;
        }

        boolean saved = feedbackDao.saveFeedback(loggedInUser.getUserId(), menuId, feedbackType);

        int spiceDelta = 0;
        int oilDelta = 0;
        int portionDelta = 0;

        if ("TOO_SPICY".equals(feedbackType) || "LESS_SPICY".equals(feedbackType)) {
            spiceDelta = -1;
        } else if ("TOO_OILY".equals(feedbackType)) {
            oilDelta = 1;
        } else if ("PORTION_TOO_SMALL".equals(feedbackType)) {
            portionDelta = 1;
        } else if ("PORTION_TOO_LARGE".equals(feedbackType)) {
            portionDelta = -1;
        }

        if (saved && (spiceDelta != 0 || oilDelta != 0 || portionDelta != 0)) {
            TastePreferenceDAO prefDao = new TastePreferenceDAOImp();
            prefDao.updateLearnedBiases(loggedInUser.getUserId(), spiceDelta, oilDelta, portionDelta);
        }

        if (isAjax) {
            if (saved) {
                writeJson(resp, HttpServletResponse.SC_OK, true,
                        "Feedback saved! Your future TasteMatch recommendations will adapt.");
            } else {
                writeJson(resp, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, false,
                        "Could not save feedback. Ensure TasteMatch database tables are created.");
            }
        } else {
            resp.sendRedirect("TasteMatchServlet?" + (saved ? "feedbackSaved=1" : "feedbackError=db"));
        }
    }

    private void writeJson(HttpServletResponse resp, int status, boolean ok, String message)
            throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        String safeMsg = message.replace("\\", "\\\\").replace("\"", "\\\"");
        resp.getWriter().write("{\"ok\":" + ok + ",\"message\":\"" + safeMsg + "\"}");
    }
}