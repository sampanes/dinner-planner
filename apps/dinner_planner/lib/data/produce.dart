// Pictures of fresh ingredients, for the shopping list.
//
// They ship inside the app, so they are there in a store with no signal.
// Each one is cut from a sheet by tool/cut_produce.py, which also writes the
// list of what there is a picture of (pictures.dart).

import 'pictures.dart';

/// Ingredients drawn with another's picture: what a recipe calls an onion is
/// a yellow one.
const Map<String, String> sameAs = {
  'onion': 'yellow-onion',
  'bell-pepper': 'green-bell-pepper',
  'cheese-tortelloni': 'tortelloni',
  'diced-chicken-thighs': 'chicken-thighs',
  'parmesan-cheese-block': 'parmesan-cheese',
};

/// The picture beside a section's heading on the list; there is one for
/// every key of `sections` (a test holds the two together).
String sectionAsset(String section) => 'assets/sections/$section.webp';

/// The picture for an ingredient, or null when there is none.
String? pictureOf(String id) {
  final p = sameAs[id] ?? id;
  return pictured.contains(p) ? p : null;
}

/// The small picture on the list. Leaves are cropped to the leaves, which is
/// what tells parsley from cilantro at this size.
String thumbAsset(String picture) => 'assets/produce/$picture.thumb.webp';

/// The whole thing, opened by a tap.
String wholeAsset(String picture) => 'assets/produce/$picture.webp';
