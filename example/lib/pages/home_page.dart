// ignore_for_file: public_member_api_docs, lines_longer_than_80_chars

import 'package:flutter/material.dart';
import 'package:velocity_x/velocity_x.dart';

import 'package:example/data/data.dart';
import 'package:example/data/user.dart';
import 'package:example/mutations/mutations.dart';
import 'package:example/pages/pages.dart';
import 'package:example/stores/stores.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyStore store = VxState.store as MyStore;
    return Scaffold(
      appBar: AppBar(
        title: const Text('VelocityX'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            VxBuilder(
              mutations: const {UpdateName},
              builder: (context, store, status) {
                return Text(
                  'Name: ${store.user.name}',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            const SizedBox(
              height: 20,
            ),
            VxConsumer(
              mutations: const {GetUser},
              builder: (context, store, status) {
                if (status == VxStatus.loading) {
                  return const CircularProgressIndicator().centered();
                }
                return 'Get User'
                    .text
                    .white
                    .make()
                    .box
                    .p16
                    .rounded
                    .alignCenter
                    .blue500
                    .make()
                    .onInkTap(() {
                  GetUser(context);
                  // HERE IS THE CHANGE: Added .throttle() to the function.
                }.throttle());
              },
            ),
            const SizedBox(
              height: 20,
            ),
            VxBuilder<MyStore>(
              mutations: const {SetCurrentIndex},
              builder: (context, store, status) {
                return Text(
                  'Current Index is ${store.currentIndex}',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            const SizedBox(
              height: 20,
            ),
            VxBuilder(
              mutations: const {UpdateName, GetUser},
              builder: (context, store, status) {
                return Text(
                  'Status of UpdateName is $status',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => const AboutPage()));
        },
        tooltip: 'Next',
        child: const Icon(Icons.navigate_next),
      ),
    );
  }
}

class CoolPage extends StatelessWidget {
  const CoolPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyStore store = VxState.store as MyStore;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cool Page'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            VxConsumer(
                mutations: const {UpdateName},
                builder: (context, store, status) {
                  return Text(
                    'Name: ${store.user.name}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  );
                }),
            const SizedBox(
              height: 20,
            ),
            StreamBuilder(
              stream: store.getUsers(),
              builder: (BuildContext context, AsyncSnapshot<List<User>> snapshot) {
                if (snapshot.hasData) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: snapshot.data!.length,
                    itemBuilder: (BuildContext context, int index) {
                      final User user = snapshot.data![index];
                      return ListTile(
                        leading: Text(user.id.toString()),
                        title: Text(user.name!),
                        subtitle: Text(user.email!),
                      );
                    },
                  );
                } else if (snapshot.hasError) {
                  return const Text('Error');
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
            const SizedBox(
              height: 20,
            ),
            RaisedButton(
              onPressed: () {
                final User user = Data.users[random.nextInt(Data.users.length)];
                UpdateName(user);
              },
              child: const Text('Update Name'),
            )
          ],
        ),
      ),
    );
  }
}