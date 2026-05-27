package com.chatbot.informatika.engine;

import java.util.Collection;
import java.util.List;

public class FuzzyMatcher {

    public static int getLevenshteinDistance(String s1, String s2) {
        if (s1 == null || s2 == null) {
            return Integer.MAX_VALUE;
        }

        s1 = s1.trim().toLowerCase();
        s2 = s2.trim().toLowerCase();

        if (s1.equals(s2)) {
            return 0;
        }

        int len1 = s1.length();
        int len2 = s2.length();

        if (len1 == 0) return len2;
        if (len2 == 0) return len1;

        int[] dp = new int[len2 + 1];

        for (int j = 0; j <= len2; j++) {
            dp[j] = j;
        }

        for (int i = 1; i <= len1; i++) {
            int prev = dp[0];
            dp[0] = i;
            for (int j = 1; j <= len2; j++) {
                int temp = dp[j];
                if (s1.charAt(i - 1) == s2.charAt(j - 1)) {
                    dp[j] = prev;
                } else {
                    int min = Math.min(dp[j - 1], dp[j]);
                    dp[j] = Math.min(min, prev) + 1;
                }
                prev = temp;
            }
        }

        return dp[len2];
    }

    public static boolean isFuzzyMatch(String input, String target, int threshold) {
        if (input == null || target == null) return false;

        input = input.trim().toLowerCase();
        target = target.trim().toLowerCase();

        if (input.equals(target) || input.contains(target) || target.contains(input)) {
            return true;
        }

        int dist = getLevenshteinDistance(input, target);
        return dist <= threshold;
    }

    public static boolean containsFuzzy(String inputSentence, List<String> keywords, int threshold) {
        if (inputSentence == null || keywords == null || keywords.isEmpty()) {
            return false;
        }

        String lowerSentence = inputSentence.toLowerCase();

        for (String keyword : keywords) {
            if (lowerSentence.contains(keyword.toLowerCase())) {
                return true;
            }
        }

        String[] words = lowerSentence.split("[\\s,\\.\\?\\!\\:\\;]+");
        for (String word : words) {
            if (word.length() < 3) continue; 

            for (String keyword : keywords) {

                if (keyword.contains(" ")) {

                    if (isFuzzyMatch(lowerSentence, keyword, threshold)) {
                        return true;
                    }
                } else {
                    if (isFuzzyMatch(word, keyword, threshold)) {
                        return true;
                    }
                }
            }
        }

        return false;
    }

    public static String findBestMatch(String word, Collection<String> targets, int threshold) {
        if (word == null || targets == null || word.length() < 3) return null;

        String bestMatch = null;
        int minDistance = Integer.MAX_VALUE;

        for (String target : targets) {
            int dist = getLevenshteinDistance(word, target);
            if (dist <= threshold && dist < minDistance) {
                minDistance = dist;
                bestMatch = target;
            }
        }

        return bestMatch;
    }
}
