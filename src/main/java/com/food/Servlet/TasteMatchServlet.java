package com.food.Servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.food.DAO.TasteFeedbackDAO;
import com.food.DAO.TastePreferenceDAO;
import com.food.DAOImp.MenuDAOImp;
import com.food.DAOImp.RestaurantDAOImp;
import com.food.DAOImp.TasteFeedbackDAOImp;
import com.food.DAOImp.TastePreferenceDAOImp;
import com.food.Model.Menu;
import com.food.Model.Restaurant;
import com.food.Model.TasteMatchResult;
import com.food.Model.TastePreference;
import com.food.Model.User;
import com.tap.utility.TasteMatch;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/TasteMatchServlet")
public class TasteMatchServlet extends HttpServlet {

    private static final Set<String> VALID_FOOD_PREFS = new HashSet<>(
            Arrays.asList("VEG", "NON_VEG", "BOTH"));
    private static final Set<String> VALID_SPICE_PREFS = new HashSet<>(
            Arrays.asList("MILD", "MEDIUM", "SPICY"));
    private static final Set<String> VALID_BUDGETS = new HashSet<>(
            Arrays.asList("UNDER_100", "100_200", "200_300", "ABOVE_300"));
    private static final Set<String> VALID_CATEGORIES = new HashSet<>(
            Arrays.asList("BIRYANI", "PIZZA", "BURGER", "CHINESE", "SOUTH_INDIAN", "DESSERTS", "ANY"));
    private static final Set<String> VALID_TEXTURES = new HashSet<>(
            Arrays.asList("CRISPY", "JUICY", "GRAVY", "DRY", "NONE"));
    private static final Set<String> VALID_PORTIONS = new HashSet<>(
            Arrays.asList("SMALL", "MEDIUM", "LARGE"));

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User loggedInUser = (User) session.getAttribute("user");
        TastePreference pref = (TastePreference) session.getAttribute("tastePreference");

        if (pref == null && loggedInUser != null) {
            TastePreferenceDAO prefDao = new TastePreferenceDAOImp();
            pref = prefDao.getPreferenceByUserId(loggedInUser.getUserId());
        }
        if (pref == null) {
            resp.sendRedirect("TasteMatch.jsp");
            return;
        }

        runRecommendations(req, resp, session, loggedInUser, pref);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User loggedInUser = (User) session.getAttribute("user");

        TastePreference pref = new TastePreference();
        pref.setFoodPreference(sanitize(req.getParameter("foodPreference"), VALID_FOOD_PREFS, "BOTH"));
        pref.setSpicePreference(sanitize(req.getParameter("spicePreference"), VALID_SPICE_PREFS, "MEDIUM"));
        pref.setBudgetRange(sanitize(req.getParameter("budgetRange"), VALID_BUDGETS, "200_300"));
        pref.setFoodCategory(sanitize(req.getParameter("foodCategory"), VALID_CATEGORIES, "ANY"));
        pref.setTexturePreference(sanitize(req.getParameter("texturePreference"), VALID_TEXTURES, "NONE"));
        pref.setPortionPreference(sanitize(req.getParameter("portionPreference"), VALID_PORTIONS, "MEDIUM"));

        if (loggedInUser != null) {
            TastePreferenceDAO prefDao = new TastePreferenceDAOImp();
            TastePreference existing = prefDao.getPreferenceByUserId(loggedInUser.getUserId());
            if (existing != null) {
                pref.setSpiceBias(existing.getSpiceBias());
                pref.setOilPenalty(existing.getOilPenalty());
                pref.setPortionBias(existing.getPortionBias());
            }
            pref.setUserId(loggedInUser.getUserId());
            prefDao.saveOrUpdatePreference(pref);
        }

        session.setAttribute("tastePreference", pref);
        runRecommendations(req, resp, session, loggedInUser, pref);
    }

    private void runRecommendations(HttpServletRequest req, HttpServletResponse resp,
                                    HttpSession session, User loggedInUser, TastePreference pref)
            throws ServletException, IOException {

        List<TasteMatchResult> recommendations = new ArrayList<>();
        Map<Integer, String> userFeedback = new HashMap<>();

        try {
            if (loggedInUser != null) {
                TastePreferenceDAO prefDao = new TastePreferenceDAOImp();
                TastePreference dbPref = prefDao.getPreferenceByUserId(loggedInUser.getUserId());
                if (dbPref != null) {
                    pref.setSpiceBias(dbPref.getSpiceBias());
                    pref.setOilPenalty(dbPref.getOilPenalty());
                    pref.setPortionBias(dbPref.getPortionBias());
                }
                TasteFeedbackDAO feedbackDao = new TasteFeedbackDAOImp();
                userFeedback = feedbackDao.getLatestFeedbackByUser(loggedInUser.getUserId());
            }

            RestaurantDAOImp restaurantDao = new RestaurantDAOImp();
            MenuDAOImp menuDao = new MenuDAOImp();

            List<Restaurant> allRestaurants = restaurantDao.getAllRestaurants();
            List<Menu> allMenus = new ArrayList<>();

            if (allRestaurants != null) {
                for (Restaurant r : allRestaurants) {
                    if (r.isActive()) {
                        List<Menu> rMenus = menuDao.getAllMenuByRestaurant(r.getRestaurantId());
                        if (rMenus != null) {
                            allMenus.addAll(rMenus);
                        }
                    }
                }
            }

            TasteMatch engine = new TasteMatch();
            recommendations = engine.recommend(pref, allMenus, allRestaurants, userFeedback);

        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("errorMessage", "Unable to load recommendations right now. Please try again.");
        }

        req.setAttribute("tastePreference", pref);
        req.setAttribute("recommendations", recommendations);

        RequestDispatcher rd = req.getRequestDispatcher("TasteMatchResults.jsp");
        rd.forward(req, resp);
    }

    private String sanitize(String raw, Set<String> allowed, String fallback) {
        if (raw == null) {
            return fallback;
        }
        String normalized = raw.trim().toUpperCase();
        return allowed.contains(normalized) ? normalized : fallback;
    }
}
