import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';

// 1. State
class AppState {
  final int counter;
  AppState({required this.counter});
}

// 2. Action
enum Actions { increment }

// 3. Reducer
AppState counterReducer(AppState state, dynamic action) {
  if (action == Actions.increment) {
    return AppState(counter: state.counter + 1);
  }
  return state;
}

class ReduxScreen extends StatelessWidget {
  final Store<AppState> store = Store<AppState>(
    counterReducer,
    initialState: AppState(counter: 0),
  );

  ReduxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreProvider<AppState>(
      store: store,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Redux Counter'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('You have pushed the button this many times:'),
              StoreConnector<AppState, String>(
                converter: (store) => store.state.counter.toString(),
                builder: (context, counter) {
                  return Text(
                    counter,
                    style: Theme.of(context).textTheme.headlineMedium,
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: StoreConnector<AppState, VoidCallback>(
          converter: (store) {
            return () => store.dispatch(Actions.increment);
          },
          builder: (context, callback) {
            return FloatingActionButton(
              onPressed: callback,
              tooltip: 'Increment',
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}
