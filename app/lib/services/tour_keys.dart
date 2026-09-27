import 'package:flutter/material.dart';

class TourKeys {
  // Helper Keys
  static final GlobalKey helperMarketSection = GlobalKey();
  static final GlobalKey helperJobCard = GlobalKey();
  static final GlobalKey helperAvailableToggle = GlobalKey();
  static final GlobalKey helperPayPopup = GlobalKey();
  static final GlobalKey helperHomeIcon = GlobalKey();
  static final GlobalKey helperNotificationIcon = GlobalKey();
  static final GlobalKey helperProjectsInvited = GlobalKey();
  static final GlobalKey helperProjectsActive = GlobalKey();
  static final GlobalKey helperProfileArea = GlobalKey();
  static final GlobalKey helperSwitchHost = GlobalKey();
  static final GlobalKey helperJobComplete = GlobalKey();
  static final GlobalKey helperShareOption = GlobalKey();

  // Host Keys
  static final GlobalKey hostMarketSection = GlobalKey();
  static final GlobalKey hostFilter = GlobalKey();
  static final GlobalKey hostHelperCard = GlobalKey();
  static final GlobalKey hostHomeIcon = GlobalKey();
  static final GlobalKey hostNotificationIcon = GlobalKey();
  static final GlobalKey hostCreateJob = GlobalKey();
  static final GlobalKey hostProjectsTabs = GlobalKey();
  static final GlobalKey hostOpenPosts = GlobalKey();
  static final GlobalKey hostJobComplete = GlobalKey();
  static final GlobalKey hostJobActions = GlobalKey();
  static final GlobalKey hostProfileArea = GlobalKey();
  static final GlobalKey hostSwitchHelper = GlobalKey();
  
  static BuildContext? Function() getDashboardContext = () => null; 
}
