package com.food.DAO;

import com.food.Model.User;

public interface UserDAO {

    int addUser(User user);

    User validateUser(String username, String password);
}