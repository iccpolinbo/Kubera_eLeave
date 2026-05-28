import 'package:flutter/material.dart';
import 'package:kubera_eleave/ui/features/leave/leave_request/leave_review/views/leave_review.dart';
import '../ui/features/splash/views/splash_screen.dart';
import '../ui/features/login/views/login_screen.dart';
import '../ui/features/home/views/home_screen.dart';
import '../ui/features/profile/views/profile_screen.dart';
import '../ui/features/notifications/views/notifications_screen.dart';
import '../ui/features/leave_calendar/views/leave_calendar_screen.dart';
import '../ui/features/e_request/onside_request/views/onside_request_screen.dart';
import '../ui/features/e_request/onside_report/views/onside_report_screen.dart';
import '../ui/features/e_request/expense_claim/views/expense_claim_screen.dart';
import '../ui/features/e_request/expense_claim_report/views/expense_claim_report_screen.dart';
import '../ui/features/leave/leave_request/views/leave_request_screen.dart';
import '../ui/features/leave/leave_status/views/leave_status_screen.dart';
import '../ui/features/leave/leave_decision/views/leave_decision_screen.dart';
import '../ui/features/reports/forecast_activities/views/forecast_activities_screen.dart';
import '../ui/features/reports/leave_balance/views/leave_balance_screen.dart';
import '../ui/features/reports/leave_history/views/leave_history_screen.dart';
import '../ui/features/administrator/define_leave_type/views/define_leave_type_screen.dart';
import '../ui/features/administrator/user_information/views/user_information_screen.dart';
import '../ui/features/administrator/leave_policy/views/leave_policy_screen.dart';
import '../ui/features/help_desk/about_us/views/about_us_screen.dart';
import '../ui/features/help_desk/faq/views/faq_screen.dart';
import '../ui/features/help_desk/knowledge/views/knowledge_screen.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsPage());
      case AppRoutes.leaveCalendar:
        return MaterialPageRoute(builder: (_) => const LeaveCalendarPage());
      case AppRoutes.onsideRequest:
        return MaterialPageRoute(builder: (_) => const OnsideRequestPage());
      case AppRoutes.onsideReport:
        return MaterialPageRoute(builder: (_) => const OnsideReportPage());
      case AppRoutes.expenseClaim:
        return MaterialPageRoute(builder: (_) => const ExpenseClaimPage());
      case AppRoutes.expenseClaimReport:
        return MaterialPageRoute(builder: (_) => const ExpenseClaimReportPage());
      case AppRoutes.leaveRequest:
        return MaterialPageRoute(builder: (_) => const LeaveRequestPage());
      case AppRoutes.leaveStatus:
        return MaterialPageRoute(builder: (_) => const LeaveStatusPage());
      case AppRoutes.leaveDecision:
        return MaterialPageRoute(builder: (_) => const LeaveDecisionPage());
      case AppRoutes.forecastActivities:
        return MaterialPageRoute(builder: (_) => const ForecastActivitiesPage());
      case AppRoutes.leaveBalance:
        return MaterialPageRoute(builder: (_) => const LeaveBalancePage());
      case AppRoutes.leaveHistory:
        return MaterialPageRoute(builder: (_) => const LeaveHistoryPage());
      case AppRoutes.leaveReview:
        final item = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(builder: (_) =>  LeaveReviewPage(item: item));
      case AppRoutes.defineLeaveType:
        return MaterialPageRoute(builder: (_) => const DefineLeaveTypePage());
      case AppRoutes.userInformation:
        return MaterialPageRoute(builder: (_) => const UserInformationPage());
      case AppRoutes.leavePolicy:
        return MaterialPageRoute(builder: (_) => const LeavePolicyPage());
      case AppRoutes.aboutUs:
        return MaterialPageRoute(builder: (_) => const AboutUsPage());
      case AppRoutes.faq:
        return MaterialPageRoute(builder: (_) => const FaqPage());
      case AppRoutes.knowledge:
        return MaterialPageRoute(builder: (_) => const KnowledgePage());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }
}