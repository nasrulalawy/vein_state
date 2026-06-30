/// A reactive source that can be read and subscribed to.
abstract class Feed {
  void attach(void Function() onFlow);
  void detach(void Function() onFlow);
}
