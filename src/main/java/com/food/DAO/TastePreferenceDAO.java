package com.food.DAO;

import com.food.Model.TastePreference;

public interface TastePreferenceDAO {

    TastePreference getPreferenceByUserId(int userId);

    boolean saveOrUpdatePreference(TastePreference preference);

    boolean updateLearnedBiases(int userId, int spiceDelta, int oilDelta, int portionDelta);
}