enum FilterOption { terbaru, terlama, alfabetis }

class ContentFilterHelper {
  // <T> artinya fungsi ini Generic, bisa terima ArticleModel, VideoModel, dll.
  static List<T> apply<T>({
    required List<T> listData,
    required String query,
    required FilterOption filterOption,
    // Kita butuh fungsi untuk mengambil Judul dari model T
    required String Function(T) onGetTitle, 
    // Kita butuh fungsi untuk mengambil properti pengurut (ID atau Tanggal)
    required Comparable Function(T) onGetSortProperty, 
  }) {
    // FILTER SEARCH (Case Insensitive)
    List<T> temp = listData.where((item) {
      final title = onGetTitle(item).toLowerCase();
      final searchLower = query.toLowerCase();
      return title.contains(searchLower);
    }).toList();

    // SORTING
    switch (filterOption) {
      case FilterOption.alfabetis:
        temp.sort((a, b) => 
          onGetTitle(a).toLowerCase().compareTo(onGetTitle(b).toLowerCase())
        );
        break;
      case FilterOption.terlama:
        // Ascending (Kecil ke Besar)
        temp.sort((a, b) => 
          onGetSortProperty(a).compareTo(onGetSortProperty(b))
        );
        break;
      case FilterOption.terbaru:
      default:
        // Descending (Besar ke Kecil)
        temp.sort((a, b) => 
          onGetSortProperty(b).compareTo(onGetSortProperty(a))
        );
        break;
    }

    return temp;
  }
}