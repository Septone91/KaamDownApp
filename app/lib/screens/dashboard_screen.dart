import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:app/screens/dashboard/notifications_screen.dart';

import 'package:app/main.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/dashboard/contractor_market_tab.dart';
import 'package:app/screens/dashboard/contractor_projects_tab.dart';
import 'package:app/screens/dashboard/contractor_profile_tab.dart';
import 'package:app/screens/dashboard/client_market_tab.dart';
import 'package:app/screens/dashboard/client_projects_tab.dart';
import 'package:app/screens/dashboard/client_profile_tab.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/screens/mock_active_job_screen.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/utils/share_utils.dart';
import 'package:app/widgets/share_qr_dialog.dart';
import 'package:app/widgets/digital_id_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _tourChecked = false;
  String? _lastActiveMode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_tourChecked) {
      _tourChecked = true;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final bool isClient = (authProvider.activeMode ?? 'client') == 'client';
      final String userId = authProvider.user?.uid ?? 'unknown';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndStartTabTour(_currentIndex, isClient, userId);
      });
    }
  }

  void _checkAndStartTabTour(int tabIndex, bool isClient, String userId) async {
    if (tabIndex == 0) {
      if (isClient) {
        bool seen = await TourService.hasSeenHostMarketTour(userId);
        if (!seen && mounted) {
          await TourService.markHostMarketTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.hostMarketSection,
                TourKeys.hostFilter,
                TourKeys.hostHelperCard,
                TourKeys.hostHomeIcon,
                TourKeys.hostNotificationIcon,
              ]);
            }
          });
        }
      } else {
        bool seen = await TourService.hasSeenHelperMarketTour(userId);
        if (!seen && mounted) {
          await TourService.markHelperMarketTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.helperMarketSection,
                TourKeys.helperJobCard,
                TourKeys.helperShareOption,
                TourKeys.helperAvailableToggle,
              ]);
            }
          });
        }
      }
    } else if (tabIndex == 1) {
      if (isClient) {
        bool seen = await TourService.hasSeenHostProjectsTour(userId);
        if (!seen && mounted) {
          await TourService.markHostProjectsTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.hostCreateJob,
                TourKeys.hostProjectsTabs,
                TourKeys.hostOpenPosts,
              ]);
            }
          });
        }
      } else {
        bool seen = await TourService.hasSeenHelperProjectsTour(userId);
        if (!seen && mounted) {
          await TourService.markHelperProjectsTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.helperProjectsInvited,
                TourKeys.helperProjectsActive,
              ]);
            }
          });
        }
      }
    } else if (tabIndex == 2) {
      if (isClient) {
        bool seen = await TourService.hasSeenHostProfileTour(userId);
        if (!seen && mounted) {
          await TourService.markHostProfileTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.hostProfileArea,
              ]);
            }
          });
        }
      } else {
        bool seen = await TourService.hasSeenHelperProfileTour(userId);
        if (!seen && mounted) {
          await TourService.markHelperProfileTourSeen(userId);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (TourKeys.getDashboardContext != null) {
              ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                TourKeys.helperProfileArea,
              ]);
            }
          });
        }
      }
    }
  }

  void _onShowCaseComplete(int? index, GlobalKey key) {
    if (key == TourKeys.helperAvailableToggle) {
      _showTourPayDialog();
    } else if (key == TourKeys.helperProjectsActive) {
      // Step 10 of Helper Tour: Transition to Mock Active Job Screen
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MockActiveJobScreen(isForHost: false)));
    } else if (key == TourKeys.hostOpenPosts) {
      // Transition to Mock Active Job Screen for Host (Open State first)
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MockActiveJobScreen(isForHost: true, isOpenState: true)));
    } else if (key == TourKeys.helperProfileArea) {
      if (TourKeys.helperSwitchHost.currentContext != null) {
        Scrollable.ensureVisible(TourKeys.helperSwitchHost.currentContext!, duration: const Duration(milliseconds: 400));
      }
      Future.delayed(const Duration(milliseconds: 450), () {
        if (TourKeys.getDashboardContext != null) {
          ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([TourKeys.helperSwitchHost]);
        }
      });
    } else if (key == TourKeys.hostProfileArea) {
      if (TourKeys.hostSwitchHelper.currentContext != null) {
        Scrollable.ensureVisible(TourKeys.hostSwitchHelper.currentContext!, duration: const Duration(milliseconds: 400));
      }
      Future.delayed(const Duration(milliseconds: 450), () {
        if (TourKeys.getDashboardContext != null) {
          ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([TourKeys.hostSwitchHelper]);
        }
      });
    }
  }

  void _showTourPayDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return ShowCaseWidget(
          onComplete: (i, k) {
            Navigator.pop(ctx);
            // Resume tour on Dashboard
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (TourKeys.getDashboardContext != null) {
                ShowCaseWidget.of(TourKeys.getDashboardContext!()!).startShowCase([
                  TourKeys.helperHomeIcon,
                  TourKeys.helperNotificationIcon,
                ]);
              }
            });
          },
          builder: (showcaseCtx) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ShowCaseWidget.of(showcaseCtx).startShowCase([TourKeys.helperPayPopup]);
            });
            return Dialog(
              backgroundColor: const Color(0xFFF2F6EC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Showcase(
                key: TourKeys.helperPayPopup,
                title: AppLocalizations.of(context)!.helperTour4Title,
                description: AppLocalizations.of(context)!.helperTour4Body,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Enter Pay Rate?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Set your pay details to attract clients and show your experience level. How would you like to set your rate?',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Theme.of(context).primaryColor, width: 1.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.payments_outlined, color: Theme.of(context).primaryColor, size: 32),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Set Flat Pay Rate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text('e.g., \$15/hour', style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          // Allow manual skip during tour just in case
                          ShowCaseWidget.of(showcaseCtx).dismiss();
                        },
                        child: Text('No Thanks', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String mode = authProvider.activeMode ?? 'client';
    final bool isClient = mode == 'client';

    if (_lastActiveMode != null && _lastActiveMode != mode) {
      _lastActiveMode = mode;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (mounted) {
          final userId = authProvider.user?.uid ?? 'unknown';
          bool seen = isClient 
            ? await TourService.hasSeenHostMarketTour(userId)
            : await TourService.hasSeenHelperMarketTour(userId);
          
          if (!seen) {
            setState(() {
              _currentIndex = 0;
            });
            _checkAndStartTabTour(0, isClient, userId);
          } else {
            setState(() {
              _currentIndex = 0;
            });
          }
        }
      });
    } else if (_lastActiveMode == null) {
      _lastActiveMode = mode;
    }

    // Different tabs based on role
    final List<Widget> clientScreens = const [
      ClientMarketTab(),
      ClientProjectsTab(),
      ClientProfileTab(),
    ];

    final List<Widget> contractorScreens = const [
      ContractorMarketTab(),
      ContractorProjectsTab(),
      ContractorProfileTab(),
    ];

    final currentScreens = isClient ? clientScreens : contractorScreens;

    return ShowCaseWidget(
      onComplete: _onShowCaseComplete,
      builder: (context) {
        TourKeys.getDashboardContext = () => context; // Store context for programmatic access
        return Scaffold(
          appBar: AppBar(
            leadingWidth: 100,
            leading: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Showcase(
                  key: isClient ? TourKeys.hostHomeIcon : TourKeys.helperHomeIcon,
                  description: isClient ? AppLocalizations.of(context)!.hostTour4Body : AppLocalizations.of(context)!.helperTour5Body,
                  title: isClient ? AppLocalizations.of(context)!.hostTour4Title : AppLocalizations.of(context)!.helperTour5Title,
                  child: IconButton(
                    icon: const Icon(Icons.home_outlined),
                    onPressed: () {
                      setState(() {
                        _currentIndex = 0;
                      });
                    },
                  ),
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(authProvider.user?.uid)
                      .collection('notifications')
                      .where('read', isEqualTo: false)
                      .limit(1)
                      .snapshots(),
                  builder: (context, snapshot) {
                    int unreadCount = snapshot.hasData ? snapshot.data!.docs.length : 0;
                    return Showcase(
                      key: isClient ? TourKeys.hostNotificationIcon : TourKeys.helperNotificationIcon,
                      description: isClient ? AppLocalizations.of(context)!.hostTour4Body : AppLocalizations.of(context)!.helperTour5Body,
                      title: isClient ? AppLocalizations.of(context)!.hostTour4Title : AppLocalizations.of(context)!.helperTour5Title,
                      child: Badge(
                        isLabelVisible: unreadCount > 0,
                        label: Text('$unreadCount'),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_outlined),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            title: const Text(
              'KAAM DOWN',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
            ),
            actions: [
              if (!isClient && _currentIndex == 0)
                Showcase(
                  key: TourKeys.helperShareOption,
                  title: 'Share Your Profile',
                  description: 'You can Share your Digital ID with others via URL or QR Code.',
                  child: IconButton(
                    icon: const Icon(Icons.qr_code),
                    onPressed: () {
                      final userId = authProvider.user?.uid ?? '';
                      if (userId.isEmpty) return;
                      
                    showDialog(
                      context: context,
                      builder: (ctx) => ShareQrDialog(
                        title: 'Share Your Profile',
                        description: 'Let clients scan this code to view your profile and invite you to jobs directly.',
                        url: ShareUtils.generateUserUrl(userId),
                        customCard: DigitalIdCard(
                          url: ShareUtils.generateUserUrl(userId),
                          name: authProvider.name ?? 'Helper',
                          profileImageUrl: authProvider.profileImageUrl,
                          reviewsCount: authProvider.contractorReviewCount,
                          rating: authProvider.contractorRating,
                        ),
                      ),
                    );
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await authProvider.signOut();
                  if (context.mounted) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
              ),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: currentScreens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              final bool isClient = (authProvider.activeMode ?? 'client') == 'client';
              final String userId = authProvider.user?.uid ?? 'unknown';
              _checkAndStartTabTour(index, isClient, userId);
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.search), label: 'Market'),
              NavigationDestination(
                icon: Icon(Icons.work_outline),
                label: 'Projects',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
