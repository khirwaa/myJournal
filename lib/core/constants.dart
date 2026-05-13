import 'package:flutter/material.dart';

class LifeAreaConfig {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<String> openingPrompts;
  final List<String> followUpPrompts;

  const LifeAreaConfig({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.openingPrompts,
    required this.followUpPrompts,
  });
}

const List<LifeAreaConfig> kLifeAreas = [
  LifeAreaConfig(
    id: 'health',
    name: 'Health',
    icon: Icons.favorite_rounded,
    color: Color(0xFF66BB6A),
    openingPrompts: [
      'How did your body feel today? Any tension or ease worth noting?',
      'What did you do for your physical wellbeing today?',
      'How is your energy and sleep been lately?',
      'Did you nourish yourself well today — food, water, rest?',
    ],
    followUpPrompts: [
      'What does your body need most right now?',
      'Is there a health habit you want to build or break?',
      'How connected do you feel to your physical self today?',
    ],
  ),
  LifeAreaConfig(
    id: 'career',
    name: 'Career & Finances',
    icon: Icons.work_rounded,
    color: Color(0xFF42A5F5),
    openingPrompts: [
      'What felt meaningful in your work today?',
      'Any progress on goals that matter to you professionally?',
      'How do you feel about your financial situation this week?',
      'Is your work aligned with your deeper values right now?',
    ],
    followUpPrompts: [
      'What skills are you developing right now?',
      'What would make your work feel more fulfilling?',
      'Are you moving toward the financial life you want?',
    ],
  ),
  LifeAreaConfig(
    id: 'relationships',
    name: 'Relationships',
    icon: Icons.people_rounded,
    color: Color(0xFFEC407A),
    openingPrompts: [
      'Who did you connect with today? How did it feel?',
      'Is there someone you\'re especially grateful for right now?',
      'Any relationship that needs attention or nurturing?',
      'How are you showing up for the people who matter to you?',
    ],
    followUpPrompts: [
      'What kind of connection are you craving most?',
      'Is there an unresolved tension in any relationship?',
      'How well are you communicating your needs to others?',
    ],
  ),
  LifeAreaConfig(
    id: 'growth',
    name: 'Personal Growth',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFAB47BC),
    openingPrompts: [
      'What did you learn about yourself today?',
      'Are you challenging yourself enough right now?',
      'What habit or practice is helping you grow?',
      'What belief or thought pattern are you working to shift?',
    ],
    followUpPrompts: [
      'What does your best self look like today?',
      'What are you most proud of about yourself lately?',
      'Where do you want to be in six months?',
    ],
  ),
  LifeAreaConfig(
    id: 'fun',
    name: 'Fun & Leisure',
    icon: Icons.celebration_rounded,
    color: Color(0xFFFFA726),
    openingPrompts: [
      'Did you do anything purely for joy today?',
      'What activity makes you completely lose track of time?',
      'Are you making enough space for play and lightness?',
      'What\'s something fun you\'re looking forward to?',
    ],
    followUpPrompts: [
      'How are you nurturing your creative side?',
      'When did you last laugh deeply? What was it about?',
      'What would you do if you had a completely free day tomorrow?',
    ],
  ),
  LifeAreaConfig(
    id: 'environment',
    name: 'Environment',
    icon: Icons.eco_rounded,
    color: Color(0xFF26A69A),
    openingPrompts: [
      'How does your living space feel right now?',
      'Have you spent time in nature lately? How did it affect you?',
      'What in your environment gives you energy vs drains you?',
      'Is your environment supporting the life you want to live?',
    ],
    followUpPrompts: [
      'What small change to your surroundings would help you thrive?',
      'How organized and peaceful does your space feel?',
      'Are you in a location that aligns with your values and goals?',
    ],
  ),
];
