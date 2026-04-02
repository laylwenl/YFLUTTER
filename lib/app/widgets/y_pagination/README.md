# YPagination 分页

分页导航组件。

## 组件说明

YPagination 是 Y-Design 的分页组件。用于数据分页展示，提供上一页、下一页按钮和当前页码显示。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| current | int | - | 是 | 当前页码（从 1 开始） |
| total | int | - | 是 | 数据总数 |
| pageSize | int | 10 | 否 | 每页条数 |
| onChanged | ValueChanged\<int\>? | null | 否 | 页码改变时的回调 |

## 代码示例

### 基础用法
```dart
int currentPage = 1;

YPagination(
  current: currentPage,
  total: 100,
  onChanged: (page) {
    setState(() => currentPage = page);
  },
)
```

### 自定义每页条数
```dart
YPagination(
  current: 1,
  total: 200,
  pageSize: 20,
  onChanged: (page) {},
)
```

### 完整分页示例
```dart
class PaginatedList extends StatefulWidget {
  @override
  State<PaginatedList> createState() => _PaginatedListState();
}

class _PaginatedListState extends State<PaginatedList> {
  int currentPage = 1;
  int pageSize = 10;
  List<String> items = [];
  int total = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // 模拟 API 请求
    final response = await api.getList(
      page: currentPage,
      pageSize: pageSize,
    );
    setState(() {
      items = response.items;
      total = response.total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(items[index]),
            ),
          ),
        ),
        YPagination(
          current: currentPage,
          total: total,
          pageSize: pageSize,
          onChanged: (page) {
            setState(() => currentPage = page);
            _loadData();
          },
        ),
      ],
    );
  }
}
```

## 使用场景

- 列表数据分页
- 表格分页
- 搜索结果分页
- 任何需要分页展示的数据

## 注意事项

- 总页数少于等于 1 时组件不显示
- 第一页时上一页按钮禁用
- 最后一页时下一页按钮禁用
- 页码从 1 开始计数
- 支持深色模式自动适配
