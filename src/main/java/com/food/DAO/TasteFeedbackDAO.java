package com.food.DAO;

import java.util.Map;

public interface TasteFeedbackDAO {

    boolean saveFeedback(int userId, int menuId, String feedbackType);

    Map<Integer, String> getLatestFeedbackByUser(int userId);

    boolean isValidCustomerAndMenu(int userId, int menuId);

    boolean hasUserOrderedMenu(int userId, int menuId);
}