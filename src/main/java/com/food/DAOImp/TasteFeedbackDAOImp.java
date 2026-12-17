package com.food.DAOImp;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

import com.food.DAO.TasteFeedbackDAO;
import com.tap.utility.DBConnection;

public class TasteFeedbackDAOImp implements TasteFeedbackDAO {

    private static final String INSERT_FEEDBACK =
            "INSERT INTO taste_feedback (user_id, menu_id, feedback_type) VALUES (?, ?, ?)";

    private static final String SELECT_BY_USER =
            "SELECT menu_id, feedback_type FROM taste_feedback WHERE user_id = ? ORDER BY feedback_id ASC";

    private static final String VALIDATE_USER_AND_MENU =
            "SELECT u.UserId, m.menuId FROM user u, menu m WHERE u.UserId = ? AND m.menuId = ?";

    private static final String CHECK_USER_ORDERED_MENU =
            "SELECT 1 FROM orders o "
            + "INNER JOIN order_items oi ON o.orderId = oi.orderId "
            + "WHERE o.userId = ? AND oi.menuId = ? LIMIT 1";

    @Override
    public boolean saveFeedback(int userId, int menuId, String feedbackType) {
        if (userId <= 0 || menuId <= 0 || feedbackType == null || feedbackType.trim().isEmpty()) {
            return false;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return false;
        }
        try (PreparedStatement pstmt = con.prepareStatement(INSERT_FEEDBACK)) {
            pstmt.setInt(1, userId);
            pstmt.setInt(2, menuId);
            pstmt.setString(3, feedbackType.trim().toUpperCase());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public Map<Integer, String> getLatestFeedbackByUser(int userId) {
        Map<Integer, String> map = new HashMap<>();
        if (userId <= 0) {
            return map;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return map;
        }
        try (PreparedStatement pstmt = con.prepareStatement(SELECT_BY_USER)) {
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getInt("menu_id"), rs.getString("feedback_type"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    @Override
    public boolean isValidCustomerAndMenu(int userId, int menuId) {
        if (userId <= 0 || menuId <= 0) {
            return false;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return false;
        }
        try (PreparedStatement pstmt = con.prepareStatement(VALIDATE_USER_AND_MENU)) {
            pstmt.setInt(1, userId);
            pstmt.setInt(2, menuId);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean hasUserOrderedMenu(int userId, int menuId) {
        if (userId <= 0 || menuId <= 0) {
            return false;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return false;
        }
        try (PreparedStatement pstmt = con.prepareStatement(CHECK_USER_ORDERED_MENU)) {
            pstmt.setInt(1, userId);
            pstmt.setInt(2, menuId);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}