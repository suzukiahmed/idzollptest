// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';

import 'package:url_launcher/url_launcher.dart';

class AlertScreen extends StatelessWidget {
  const AlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: WillPopScope(
          onWillPop: () async => false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                        child: IconButton(
                            onPressed: () {
                              Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => MainScreen()),
                                  (route) => false);
                              // Navigator.of(context)
                              //     .pushReplacement(MaterialPageRoute(
                              //         builder: (context) => ScreenMain(
                              //               homeSelectedIndex: 0,
                              //             )));
                              // GoRouter.of(context).pushReplacementNamed(
                              //   RouteNameConstants.homeBottomNavRouteName[0],
                              // );
                            },
                            icon: const Icon(
                              Icons.close_sharp,
                              color: AppColors.light100,
                            )))
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(50),
                  child: Image.asset('lib/assets/images/idzo_icon.png'),
                ),
                const SizedBox(
                  width: 380,
                  child: Text(
                    'Join IDZO WhatsApp broadcast group to get latest updates and announcements',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.light100,
                        fontSize: 25,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: ElevatedButton(
                    onPressed: () async {
                      var url =
                          Uri.parse("whatsapp://chat/GVpnfBFOYyQItM5GlQzD4Q");
                      if (!await launchUrl(url)) {
                        throw 'Could not redirect to whatsapp';
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      backgroundColor: AppColors.green,
                    ),
                    child: const Text(
                      'Join Now',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
