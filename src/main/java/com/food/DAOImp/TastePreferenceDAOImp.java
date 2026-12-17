package com.food.DAOImp;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.food.DAO.TastePreferenceDAO;
import com.food.Model.TastePreference;
import com.tap.utility.DBConnection;

public class TastePreferenceDAOImp implements TastePreferenceDAO {

    private static final String SELECT_BY_USER =
            "SELECT * FROM taste_preferences WHERE user_id = ?";

    private static final String UPSERT_PREFERENCE =
            "INSERT INTO taste_preferences "
            + "(user_id, food_preference, spice_preference, budget_range, food_category, texture_preference, portion_preference) "
            + "VALUES (?, ?, ?, ?, ?, ?, ?) "
            + "ON DUPLICATE KEY UPDATE "
            + "food_preference = VALUES(food_preference), "
            + "spice_preference = VALUES(spice_preference), "
            + "budget_range = VALUES(budget_range), "
            + "food_category = VALUES(food_category), "
            + "texture_preference = VALUES(texture_preference), "
            + "portion_preference = VALUES(portion_preference)";

    private static final String UPDATE_BIASES =
            "UPDATE taste_preferences "
            + "SET spice_bias = GREATEST(-5, LEAST(5, spice_bias + ?)), "
            + "    oil_penalty = GREATEST(0, LEAST(5, oil_penalty + ?)), "
            + "    portion_bias = GREATEST(-5, LEAST(5, portion_bias + ?)) "
            + "WHERE user_id = ?";

    @Override
    public TastePreference getPreferenceByUserId(int userId) {
        if (userId <= 0) {
            return null;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return null;
        }
        try (PreparedStatement pstmt = con.prepareStatement(SELECT_BY_USER)) {
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    TastePreference pref = new TastePreference();
                    pref.setPreferenceId(rs.getInt("preference_id"));
                    pref.setUserId(rs.getInt("user_id"));
                    pref.setFoodPreference(rs.getString("food_preference"));
                    pref.setSpicePreference(rs.getString("spice_preference"));
                    pref.setBudgetRange(rs.getString("budget_range"));
                    pref.setFoodCategory(rs.getString("food_category"));
                    pref.setTexturePreference(rs.getString("texture_preference"));
                    pref.setPortionPreference(rs.getString("portion_preference"));
                    pref.setSpiceBias(rs.getInt("spice_bias"));
                    pref.setOilPenalty(rs.getInt("oil_penalty"));
                    pref.setPortionBias(rs.getInt("portion_bias"));
                    return pref;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean saveOrUpdatePreference(TastePreference pref) {
        if (pref == null || pref.getUserId() <= 0) {
            return false;
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return false;
        }
        try (PreparedStatement pstmt = con.prepareStatement(UPSERT_PREFERENCE)) {
            pstmt.setInt(1, pref.getUserId());
            pstmt.setString(2, pref.getFoodPreference());
            pstmt.setString(3, pref.getSpicePreference());
            pstmt.setString(4, pref.getBudgetRange());
            pstmt.setString(5, pref.getFoodCategory());
            pstmt.setString(6, pref.getTexturePreference());
            pstmt.setString(7, pref.getPortionPreference());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    @Override
    public boolean updateLearnedBiases(int userId, int spiceDelta, int oilDelta, int portionDelta) {
        if (userId <= 0) {
            return false;
        }
        if (getPreferenceByUserId(userId) == null) {
            TastePreference defaults = new TastePreference();
            defaults.setUserId(userId);
            if (!saveOrUpdatePreference(defaults)) {
                return false;
            }
        }
        Connection con = DBConnection.getConnection();
        if (con == null) {
            return false;
        }
        try (PreparedStatement pstmt = con.prepareStatement(UPDATE_BIASES)) {
            pstmt.setInt(1, spiceDelta);
            pstmt.setInt(2, oilDelta);
            pstmt.setInt(3, portionDelta);
            pstmt.setInt(4, userId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}