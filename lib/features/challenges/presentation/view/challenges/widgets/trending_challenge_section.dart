import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class TrendingChallengesSection extends StatelessWidget {
  const TrendingChallengesSection({
    super.key,
    required this.onTap,
  });

  final ValueChanged<TrendingChallengeModel> onTap;

  static final List<TrendingChallengeModel> _items = [

    TrendingChallengeModel(
      title: "Do you like burger ?",
      users: "223k users",
      image: "assets/images/social/challenge/burger.png",
    ),

    TrendingChallengeModel(
      title: "Pizza vs Burger",
      users: "223k users",
      image: "assets/images/social/challenge/pizza.png",
    ),
  ];

  @override
  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(
          "Trending Challenges",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
          ),
        ),

        SizedBox(height: 14.h),

        SizedBox(

          height: 150.h,

          child: ListView.separated(

            scrollDirection: Axis.horizontal,

            physics: const BouncingScrollPhysics(),

            itemCount: _items.length,

            separatorBuilder: (_, __) => SizedBox(width: 12.w),

            itemBuilder: (_, index) {

              final item = _items[index];

              return TrendingChallengeCard(

                item: item,

                onTap: () {

                  onTap(item);

                },

              );
            },
          ),
        ),
      ],
    );
  }
}

class TrendingChallengeModel {

  final String title;

  final String users;

  final String image;

  TrendingChallengeModel({

    required this.title,

    required this.users,

    required this.image,
  });
}

class TrendingChallengeCard extends StatelessWidget {

  final TrendingChallengeModel item;

  final VoidCallback onTap;

  const TrendingChallengeCard({

    super.key,

    required this.item,

    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: onTap,

      child: Container(

        width: 175.w,

        decoration: BoxDecoration(

          borderRadius: BorderRadius.circular(14.r),
        ),

        clipBehavior: Clip.antiAlias,

        child: Stack(

          children: [

            Positioned.fill(

              child: Image.asset(

                item.image,

                fit: BoxFit.cover,
              ),
            ),

            Positioned.fill(

              child: DecoratedBox(

                decoration: BoxDecoration(

                  gradient: LinearGradient(

                    begin: Alignment.topCenter,

                    end: Alignment.bottomCenter,

                    colors: [

                      Colors.transparent,

                      Colors.black.withOpacity(.82),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(

              left: 12.w,

              right: 12.w,

              bottom: 12.h,

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(

                    item.title,

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                    style: GoogleFonts.poppins(

                      color: Colors.white,

                      fontSize: 15.sp,

                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 3.h),

                  Row(

                    children: [

                      Icon(
                        Icons.person_outline,
                        color: Colors.white70,
                        size: 14.sp,
                      ),

                      SizedBox(width: 4.w),

                      Text(

                        item.users,

                        style: GoogleFonts.poppins(

                          color: Colors.white70,

                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}