enum Endpoint {
  images('/images/search'),
  breeds('/breeds'),
  breedSearch('/breeds/search'),
  favorites('/favourites');

  final String path;

  const Endpoint(this.path);
}
