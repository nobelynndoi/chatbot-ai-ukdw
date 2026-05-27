package com.chatbot.informatika.util;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

public class CacheManager {
    private static final ConcurrentMap<String, Object> CACHE = new ConcurrentHashMap<>();

    public static void put(String key, Object value) {
        CACHE.put(key, value);
    }

    public static Object get(String key) {
        return CACHE.get(key);
    }

    public static void invalidate(String key) {
        CACHE.remove(key);
    }

    public static void clear() {
        CACHE.clear();
    }
}
