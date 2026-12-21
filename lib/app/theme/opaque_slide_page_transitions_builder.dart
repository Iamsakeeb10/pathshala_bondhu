import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Android page transition that slides the incoming page in while it stays
/// opaque, so the previous screen is covered instead of showing through a fade.
///
/// A predictive-back gesture keeps Android's predictive-back animation.
/// The predictive-back detector stays mounted while the slide is shown so it
/// receives the start of a back gesture.
class OpaqueSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates the opaque horizontal slide transition.
  const OpaqueSlidePageTransitionsBuilder();

  @override
  Duration get transitionDuration =>
      CupertinoRouteTransitionMixin.kTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      CupertinoPageTransition.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _OpaqueSlidePageTransition<T>(
      route: route,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class _OpaqueSlidePageTransition<T> extends StatefulWidget {
  const _OpaqueSlidePageTransition({
    required this.route,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final PageRoute<T> route;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<_OpaqueSlidePageTransition<T>> createState() =>
      _OpaqueSlidePageTransitionState<T>();
}

class _OpaqueSlidePageTransitionState<T>
    extends State<_OpaqueSlidePageTransition<T>> {
  final GlobalKey _pageKey = GlobalKey();
  final GlobalKey _predictiveKey = GlobalKey();

  static const PredictiveBackPageTransitionsBuilder _predictiveBack =
      PredictiveBackPageTransitionsBuilder();

  @override
  Widget build(BuildContext context) {
    final page = KeyedSubtree(key: _pageKey, child: widget.child);
    final gestureInProgress = widget.route.popGestureInProgress;

    final predictive = KeyedSubtree(
      key: _predictiveKey,
      child: _predictiveBack.buildTransitions<T>(
        widget.route,
        context,
        widget.animation,
        widget.secondaryAnimation,
        gestureInProgress ? page : const SizedBox.shrink(),
      ),
    );

    if (gestureInProgress) {
      return predictive;
    }

    return Stack(
      fit: StackFit.passthrough,
      children: [
        // Keep the predictive-back observer alive without drawing a second
        // copy of the page.
        Offstage(child: predictive),
        CupertinoPageTransition(
          primaryRouteAnimation: widget.animation,
          secondaryRouteAnimation: widget.secondaryAnimation,
          linearTransition: false,
          child: page,
        ),
      ],
    );
  }
}
